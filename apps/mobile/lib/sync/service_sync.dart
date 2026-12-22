import 'dart:math';

/// Un envoi refusé parce que le jeton d'accès n'est plus valable.
class SyncNonAutorise implements Exception {}

class ReponseEnvoi {
  const ReponseEnvoi({required this.dernierSeq, this.idsEnConflit = const []});

  final int dernierSeq;

  /// Identifiants refusés par un 409 : déjà pris par un autre compte.
  final List<String> idsEnConflit;
}

class PageRecue {
  const PageRecue({
    required this.evenements,
    required this.prochainSeq,
    required this.encore,
  });

  final List<Map<String, Object?>> evenements;
  final int prochainSeq;
  final bool encore;
}

/// Le serveur, vu par l'application. Les tests en fournissent un faux.
abstract class ClientSync {
  Future<ReponseEnvoi> envoyer(List<Map<String, Object?>> evenements);
  Future<PageRecue> recevoir(int depuis);
  Future<bool> rafraichir();
}

/// Journal local vu par la synchronisation (LUM-145).
abstract class JournalSync {
  List<Map<String, Object?>> nonSynchronises();

  /// Marque [ids] comme envoyés, sans avancer [dernierSeqRecu] : le numéro que
  /// renvoie le serveur compte aussi les événements des autres appareils, pas
  /// encore reçus. Seule la réception avance ce curseur.
  void marquerSynchronises(Iterable<String> ids);

  /// Garde [ids] dans le journal local, hors de la file d'envoi.
  /// Ils ne sont pas sur le compte : ce ne sont pas des événements synchronisés.
  void ecarterRefuses(Iterable<String> ids);
  void ajouterRecus(List<Map<String, Object?>> evenements, int prochainSeq);
  int get dernierSeqRecu;
  int get nombre;
}

class EtatSync {
  EtatSync({this.compteId});

  String? compteId;
  int echecs = 0;
  DateTime? prochainEssai;
  DateTime? dernierSucces;
  String indicateur = 'Non connecté';
}

/// Envoie le journal local et reçoit celui du compte (LUM-145).
class ServiceSync {
  ServiceSync({
    required this.client,
    required this.journal,
    required this.etat,
    DateTime Function()? maintenant,
  }) : _maintenant = maintenant ?? DateTime.now;

  final ClientSync client;
  final JournalSync journal;
  final EtatSync etat;
  final DateTime Function() _maintenant;

  static const _lot = 500;

  Future<String> synchroniser({
    required bool reseau,
    bool questionEnCours = false,
  }) async {
    if (etat.compteId == null) {
      etat.indicateur = 'Non connecté';
      return etat.indicateur;
    }
    if (questionEnCours) return etat.indicateur;
    if (!reseau) {
      etat.indicateur = 'En attente de connexion';
      return etat.indicateur;
    }
    final prevu = etat.prochainEssai;
    if (prevu != null && _maintenant().isBefore(prevu)) {
      etat.indicateur = 'En attente de connexion';
      return etat.indicateur;
    }
    try {
      await _cycle();
      _reussi();
    } on SyncNonAutorise {
      final renouvele = await client.rafraichir();
      if (!renouvele) {
        etat.indicateur = 'Non connecté';
        return etat.indicateur;
      }
      try {
        await _cycle();
        _reussi();
      } on Object {
        _echec();
      }
    } on Object {
      _echec();
    }
    return etat.indicateur;
  }

  Future<void> _cycle() async {
    final attente = journal.nonSynchronises();
    for (var debut = 0; debut < attente.length; debut += _lot) {
      final fin = min(debut + _lot, attente.length);
      final lot = attente.sublist(debut, fin);
      final reponse = await client.envoyer(lot);
      final refuses = reponse.idsEnConflit.toSet();
      journal.marquerSynchronises([
        for (final evenement in lot)
          if (!refuses.contains(evenement['event_id']))
            evenement['event_id'] as String,
      ]);
      if (refuses.isNotEmpty) journal.ecarterRefuses(refuses);
    }
    while (true) {
      final page = await client.recevoir(journal.dernierSeqRecu);
      journal.ajouterRecus(page.evenements, page.prochainSeq);
      if (!page.encore) break;
    }
  }

  void _reussi() {
    etat.echecs = 0;
    etat.prochainEssai = null;
    etat.dernierSucces = _maintenant();
    etat.indicateur = 'Synchronisé';
  }

  void _echec() {
    etat.echecs++;
    final secondes = min(30 * pow(2, etat.echecs - 1).toInt(), 30 * 60);
    etat.prochainEssai = _maintenant().add(Duration(seconds: secondes));
    etat.indicateur = 'En attente de connexion';
  }
}

/// Journal en mémoire pour les tests et pour un premier branchement.
class JournalSyncMemoire implements JournalSync {
  final List<Map<String, Object?>> evenements = [];
  final Set<String> synchronises = {};
  final Set<String> refuses = {};
  @override
  int dernierSeqRecu = 0;

  void ajouterLocal(Map<String, Object?> evenement) =>
      evenements.add(evenement);

  @override
  int get nombre => evenements.length;

  @override
  List<Map<String, Object?>> nonSynchronises() => [
    for (final evenement in evenements)
      if (!synchronises.contains(evenement['event_id']) &&
          !refuses.contains(evenement['event_id']))
        evenement,
  ];

  @override
  void marquerSynchronises(Iterable<String> ids) => synchronises.addAll(ids);

  @override
  void ecarterRefuses(Iterable<String> ids) => refuses.addAll(ids);

  @override
  void ajouterRecus(List<Map<String, Object?>> recus, int prochainSeq) {
    final connus = {for (final e in evenements) e['event_id'] as String};
    for (final recu in recus) {
      final id = recu['event_id'] as String;
      synchronises.add(id);
      if (connus.add(id)) evenements.add(recu);
    }
    dernierSeqRecu = prochainSeq;
  }
}
