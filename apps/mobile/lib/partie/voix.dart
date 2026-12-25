import 'dart:async';

import 'package:flutter/foundation.dart';

/// Une liaison directe avec un autre appareil, dans un seul sens.
abstract class LiaisonVoix {
  /// `true` quand le son peut passer, `false` quand la liaison est perdue.
  void Function(bool reliee)? onEtat;

  Future<Map<String, Object?>> offre();
  Future<Map<String, Object?>> repondre(Map<String, Object?> offre);
  Future<void> accepter(Map<String, Object?> reponse);

  /// Rebranche le micro, rouvert depuis la création de la liaison.
  Future<void> reprendre();
  Future<void> fermer();
}

/// Le micro et les liaisons de l'appareil. Rien n'y est enregistré.
abstract class MoteurVoix {
  /// Lève une erreur si le micro est refusé ou absent.
  Future<void> ouvrirMicro();
  Future<void> fermerMicro();

  /// Une liaison qui porte le micro ouvert.
  Future<LiaisonVoix> emettre();
  Future<LiaisonVoix> ecouter();
}

enum EtatVoix { repos, connexion, parle, indisponible }

class _Sortante {
  _Sortante(this.id);

  final String id;
  LiaisonVoix? liaison;
  var reliee = false;
  Timer? delai;
}

/// La voix d'une salle (LUM-154) : on appuie, on parle, on relâche.
///
/// Celui qui parle ouvre une liaison vers chacun des autres. Le micro n'est
/// ouvert que pendant l'appui ; les liaisons restent jusqu'à la question
/// suivante, pour que l'appui d'après soit immédiat.
class VoixPartie extends ChangeNotifier {
  VoixPartie({required this.moteur, required this.envoyer});

  static const dureeMax = Duration(seconds: 30);
  static const delaiLiaison = Duration(seconds: 10);

  final MoteurVoix moteur;

  /// Envoie un message de mise en relation par le canal de la salle.
  final void Function(Map<String, Object?> message) envoyer;

  final _sortantes = <String, _Sortante>{};
  final _entrantes = <String, LiaisonVoix>{};
  var _autres = <String>{};
  var _ouverte = false;
  var _appuye = false;
  var _micro = false;
  var _refuse = false;
  var _echec = false;
  var _ferme = false;
  var _numero = 0;
  Timer? _limite;
  late Future<void> _file = Future.value();

  bool get ouverte => _ouverte;
  bool get seul => _autres.isEmpty;

  EtatVoix get etat {
    if (_refuse || _echec) return EtatVoix.indisponible;
    if (!_appuye) return EtatVoix.repos;
    return _micro && _sortantes.values.any((s) => s.reliee)
        ? EtatVoix.parle
        : EtatVoix.connexion;
  }

  /// [ouverte] : ni question en cours, ni partie annulée. [autres] : les
  /// comptes à qui parler.
  void mettreAJour({required bool ouverte, required Set<String> autres}) {
    if (ouverte == _ouverte && setEquals(autres, _autres)) return;
    // Une liaison impossible se retente à la correction suivante. Un micro
    // refusé, lui, le reste.
    if (ouverte && !_ouverte) _echec = false;
    _ouverte = ouverte;
    final partis = _autres.difference(autres);
    _autres = {...autres};
    partis.forEach(_oublier);
    if (!ouverte || autres.isEmpty) couper();
    _signaler();
  }

  void appuyer() {
    if (_appuye || !_ouverte || seul || etat == EtatVoix.indisponible) return;
    _appuye = true;
    _limite = Timer(dureeMax, relacher);
    _aligner();
    _signaler();
  }

  void relacher() {
    if (!_appuye) return;
    _appuye = false;
    _limite?.cancel();
    _aligner();
    _signaler();
  }

  /// Ferme le micro et toutes les liaisons, dans les deux sens.
  void couper() {
    relacher();
    for (final compte in {..._sortantes.keys, ..._entrantes.keys}) {
      _oublier(compte);
    }
  }

  /// Un message de la salle qui concerne la voix.
  void recevoir(Map<Object?, Object?> message) {
    final de = '${message['de'] ?? message['compteId']}';
    if (message['type'] == 'voix_finie') {
      _oublier(de);
      _signaler();
      return;
    }
    final donnees = message['donnees'];
    if (donnees is! Map || !_autres.contains(de)) return;
    final lu = Map<String, Object?>.from(donnees);
    if (message['type'] == 'offre' && _ouverte) unawaited(_ecouter(de, lu));
    if (message['type'] == 'reponse') unawaited(_accepter(de, lu));
  }

  /// Ouvre ou ferme le micro, un geste après l'autre : l'autorisation peut
  /// arriver bien après que le doigt est parti.
  void _aligner() => _file = _file.then((_) async {
    if (_appuye && !_micro) {
      try {
        await moteur.ouvrirMicro();
        _micro = true;
      } on Object {
        _refuse = true;
        relacher();
      }
    }
    if (!_appuye && _micro) {
      _micro = false;
      try {
        await moteur.fermerMicro();
      } on Object {
        // Le micro est déjà fermé.
      }
    } else if (_appuye && _micro) {
      for (final compte in _autres) {
        final deja = _sortantes[compte];
        if (deja == null) {
          unawaited(_relier(compte));
        } else {
          unawaited(
            deja.liaison?.reprendre().onError((_, _) => _perdre(compte, deja)),
          );
        }
      }
    }
    _signaler();
  });

  Future<void> _relier(String compte) async {
    final sortante = _Sortante('${++_numero}');
    _sortantes[compte] = sortante;
    sortante.delai = Timer(delaiLiaison, () => _perdre(compte, sortante));
    try {
      final liaison = await moteur.emettre();
      if (_sortantes[compte] != sortante) return _fermerLiaison(liaison);
      sortante.liaison = liaison;
      liaison.onEtat = (reliee) {
        if (!reliee) return _perdre(compte, sortante);
        sortante
          ..reliee = true
          ..delai?.cancel();
        _signaler();
      };
      final offre = await liaison.offre();
      if (_sortantes[compte] != sortante) return;
      envoyer({
        'type': 'offre',
        'a': compte,
        'donnees': {...offre, 'id': sortante.id},
      });
      // Relâché et repris pendant la préparation : le micro a pu changer.
      if (_micro) await liaison.reprendre();
    } on Object {
      // Relâché avant la fin : le micro manque, ce n'est pas une panne.
      if (!_appuye && _sortantes[compte] == sortante) return _retirer(compte);
      _perdre(compte, sortante);
    }
  }

  Future<void> _accepter(String de, Map<String, Object?> reponse) async {
    final sortante = _sortantes[de];
    // Une réponse à une liaison déjà fermée ne compte plus.
    if (sortante == null || reponse['id'] != sortante.id) return;
    try {
      await sortante.liaison?.accepter(reponse);
    } on Object {
      _perdre(de, sortante);
    }
  }

  Future<void> _ecouter(String de, Map<String, Object?> offre) async {
    LiaisonVoix? liaison;
    try {
      liaison = await moteur.ecouter();
      final ancienne = _entrantes.remove(de);
      if (ancienne != null) _fermerLiaison(ancienne);
      if (!_ouverte || _ferme || !_autres.contains(de)) {
        return _fermerLiaison(liaison);
      }
      _entrantes[de] = liaison;
      final celleCi = liaison;
      liaison.onEtat = (reliee) {
        if (!reliee) _perdreEntrante(de, celleCi);
      };
      final reponse = await liaison.repondre(offre);
      if (_entrantes[de] != liaison) return;
      envoyer({
        'type': 'reponse',
        'a': de,
        'donnees': {...reponse, 'id': offre['id']},
      });
    } on Object {
      if (liaison != null) _perdreEntrante(de, liaison);
    }
  }

  void _perdreEntrante(String de, LiaisonVoix liaison) {
    if (_entrantes[de] != liaison) return;
    _entrantes.remove(de);
    _fermerLiaison(liaison);
  }

  /// Une liaison n'aboutit pas ou casse. S'il n'en reste aucune, personne
  /// n'entend : on le dit.
  void _perdre(String compte, _Sortante sortante) {
    if (_sortantes[compte] != sortante) return;
    _retirer(compte);
    if (_sortantes.isEmpty) {
      _echec = true;
      relacher();
    }
    _signaler();
  }

  void _oublier(String compte) {
    _retirer(compte);
    final entrante = _entrantes.remove(compte);
    if (entrante != null) _fermerLiaison(entrante);
  }

  void _retirer(String compte) {
    final sortante = _sortantes.remove(compte);
    sortante?.delai?.cancel();
    final liaison = sortante?.liaison;
    if (liaison != null) _fermerLiaison(liaison);
  }

  void _fermerLiaison(LiaisonVoix liaison) {
    liaison.onEtat = null;
    liaison.fermer().ignore();
  }

  void _signaler() {
    if (!_ferme) notifyListeners();
  }

  @override
  void dispose() {
    _ferme = true;
    couper();
    super.dispose();
  }
}
