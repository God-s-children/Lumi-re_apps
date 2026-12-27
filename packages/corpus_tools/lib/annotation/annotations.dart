/// Contrôle des fichiers d'annotation du palier B (LUM-030, ANN-B6).
///
/// Format décrit dans `docs/annotation/format.md`. Un dossier par livre
/// (code OSIS) dans `data/annotations/`, avec `livre.yaml`, `entites.yaml`,
/// `mentions.yaml`, `locuteurs.yaml`, `evenements.yaml`, `pericopes.yaml`
/// `sensibles.yaml` et `hors_episode.yaml`. Un fichier absent vaut une liste vide.
library;

import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:yaml/yaml.dart';

import '../books/osis_codes.dart';

/// Une erreur trouvée dans un fichier d'annotation.
class ErreurAnnotation {
  /// Crée une erreur. [entree] est le rang de l'entrée fautive (à partir
  /// de 1), ou `null` si l'erreur porte sur le fichier entier.
  const ErreurAnnotation(this.fichier, this.entree, this.message);

  /// Chemin du fichier, relatif au dossier du livre (`Mark/mentions.yaml`).
  final String fichier;

  /// Rang de l'entrée, à partir de 1.
  final int? entree;

  /// Explication lisible.
  final String message;

  @override
  String toString() => entree == null
      ? '$fichier : $message'
      : '$fichier, entrée $entree : $message';
}

/// Statuts d'une mention ou d'un locuteur.
const Set<String> statutsAnnotation = {'propose', 'valide', 'corrige'};

/// Statuts d'un livre dans `livre.yaml`.
const Set<String> statutsLivre = {'en_cours', 'termine'};

/// Les relectures à consigner dans `livre.yaml` avant de terminer un livre.
const List<String> relecturesLivre = [
  'relecture_mentions',
  'relecture_locuteurs',
  'relecture_evenements',
  'relecture_pericopes',
];

/// Type attendu pour chaque préfixe d'identifiant d'entité.
const Map<String, String> typeParPrefixe = {
  'PERS': 'personne',
  'LIEU': 'lieu',
  'PEUPLE': 'peuple',
  'AUTRE': 'autre',
};

final RegExp _idEntite = RegExp(
  r'^(PERS|LIEU|PEUPLE|AUTRE):[a-z0-9]+(-[a-z0-9]+)*$',
);
final RegExp _idEvenement = RegExp(r'^EVT:[a-z0-9]+(-[a-z0-9]+)*$');
final RegExp _idPericope = RegExp(r'^PER:[a-z0-9]+(-[a-z0-9]+)*$');

/// Vérifie les annotations d'un livre.
///
/// [versets] : identifiant et texte de chaque verset du livre, dans l'ordre.
/// Avec [termine], le livre est jugé comme s'il était marqué « termine ».
List<ErreurAnnotation> verifierAnnotationsLivre(
  Directory dossier,
  List<(String, String)> versets, {
  bool termine = false,
}) => _Controle(dossier, versets, exigerTermine: termine).verifier();

/// Vérifie tous les livres de [dossierAnnotations]. [versetsParLivre] donne,
/// pour chaque code OSIS, les versets du livre dans l'ordre.
///
/// Avec [livre], seul ce livre est contrôlé ; ne pas le trouver est une
/// erreur, pour qu'un contrôle qui n'a rien lu ne passe jamais au vert.
/// [termine] : voir [verifierAnnotationsLivre].
List<ErreurAnnotation> verifierAnnotations(
  Directory dossierAnnotations,
  Map<String, List<(String, String)>> versetsParLivre, {
  String? livre,
  bool termine = false,
}) {
  if (livre != null && !livresAnnotes(dossierAnnotations).contains(livre)) {
    return [ErreurAnnotation(livre, null, 'aucune annotation pour ce livre')];
  }
  if (!dossierAnnotations.existsSync()) return const [];
  final erreurs = <ErreurAnnotation>[];
  final livres = dossierAnnotations.listSync().whereType<Directory>().toList()
    ..sort((a, b) => a.path.compareTo(b.path));
  for (final dossier in livres) {
    final osis = p.basename(dossier.path);
    if (livre != null && osis != livre) continue;
    final versets = versetsParLivre[osis];
    if (versets == null) {
      erreurs.add(
        ErreurAnnotation(osis, null, 'code OSIS inconnu : « $osis »'),
      );
      continue;
    }
    erreurs.addAll(
      verifierAnnotationsLivre(dossier, versets, termine: termine),
    );
  }
  return erreurs;
}

/// Livres présents (sous-dossiers) dans [dossierAnnotations].
List<String> livresAnnotes(Directory dossierAnnotations) {
  if (!dossierAnnotations.existsSync()) return const [];
  return [
    for (final d in dossierAnnotations.listSync().whereType<Directory>())
      p.basename(d.path),
  ]..sort();
}

class _Controle {
  _Controle(
    this.dossier,
    List<(String, String)> versets, {
    required this.exigerTermine,
  }) : livre = p.basename(dossier.path),
       textes = {for (final (id, texte) in versets) id: texte},
       rangs = {for (var i = 0; i < versets.length; i++) versets[i].$1: i},
       ordre = [for (final (id, _) in versets) id];

  final Directory dossier;
  final bool exigerTermine;
  final String livre;
  final Map<String, String> textes;
  final Map<String, int> rangs;
  final List<String> ordre;
  final List<ErreurAnnotation> erreurs = [];
  final Set<String> entites = {};
  final Map<String, Set<String>> formesEntites = {};
  bool termine = false;

  List<ErreurAnnotation> verifier() {
    _livre();
    _entites();
    _mentions();
    _locuteurs();
    _evenements();
    _pericopes();
    _versetsAvecRaison('sensibles.yaml');
    _versetsAvecRaison('hors_episode.yaml');
    return erreurs;
  }

  // ---------- lecture ----------

  String _nom(String fichier) => '$livre/$fichier';

  Object? _yaml(String fichier) {
    final f = File(p.join(dossier.path, fichier));
    if (!f.existsSync()) return null;
    try {
      return loadYaml(f.readAsStringSync());
    } on YamlException catch (e) {
      erreurs.add(
        ErreurAnnotation(_nom(fichier), null, 'YAML illisible : ${e.message}'),
      );
      return null;
    }
  }

  /// Entrées d'un fichier-liste, avec leur rang (à partir de 1).
  List<(int, YamlMap)> _entrees(String fichier) {
    final contenu = _yaml(fichier);
    if (contenu == null) return const [];
    if (contenu is! YamlList) {
      erreurs.add(
        ErreurAnnotation(_nom(fichier), null, 'une liste est attendue'),
      );
      return const [];
    }
    final resultat = <(int, YamlMap)>[];
    for (var i = 0; i < contenu.length; i++) {
      final e = contenu[i];
      if (e is YamlMap) {
        resultat.add((i + 1, e));
      } else {
        erreurs.add(
          ErreurAnnotation(_nom(fichier), i + 1, 'une table est attendue'),
        );
      }
    }
    return resultat;
  }

  void _erreur(String fichier, int entree, String message) =>
      erreurs.add(ErreurAnnotation(_nom(fichier), entree, message));

  String? _texte(String f, int n, YamlMap e, String cle) {
    final v = e[cle];
    if (v is String && v.trim().isNotEmpty) return v;
    _erreur(f, n, 'champ « $cle » manquant ou vide');
    return null;
  }

  int? _entier(String f, int n, YamlMap e, String cle, {int min = 0}) {
    final v = e[cle];
    if (v is int && v >= min) return v;
    _erreur(f, n, 'champ « $cle » : entier ≥ $min attendu, trouvé « $v »');
    return null;
  }

  String? _verset(String f, int n, YamlMap e, String cle) {
    final v = _texte(f, n, e, cle);
    if (v == null) return null;
    if (!textes.containsKey(v)) {
      _erreur(f, n, '« $cle » : le verset $v n’existe pas dans $livre');
      return null;
    }
    return v;
  }

  String? _entite(String f, int n, YamlMap e) {
    final v = _texte(f, n, e, 'entite');
    if (v == null) return null;
    if (!entites.contains(v)) {
      _erreur(f, n, 'entité non définie dans entites.yaml : $v');
      return null;
    }
    return v;
  }

  String? _statut(String f, int n, YamlMap e) {
    final v = _texte(f, n, e, 'statut');
    if (v == null) return null;
    if (!statutsAnnotation.contains(v)) {
      _erreur(f, n, 'statut inconnu « $v » (propose, valide ou corrige)');
      return null;
    }
    if (termine && v == 'propose') {
      _erreur(
        f,
        n,
        'statut « propose » interdit : le livre est marqué « termine »',
      );
    }
    return v;
  }

  // ---------- fichiers ----------

  void _livre() {
    const f = 'livre.yaml';
    final contenu = _yaml(f);
    if (contenu == null) {
      if (!File(p.join(dossier.path, f)).existsSync()) {
        erreurs.add(ErreurAnnotation(_nom(f), null, 'fichier absent'));
      }
      return;
    }
    if (contenu is! YamlMap) {
      erreurs.add(ErreurAnnotation(_nom(f), null, 'une table est attendue'));
      return;
    }
    if (contenu['livre'] != livre) {
      erreurs.add(
        ErreurAnnotation(
          _nom(f),
          null,
          '« livre » doit valoir $livre (nom du dossier)',
        ),
      );
    }
    if (!codesLivres.any((l) => l.osis == livre)) {
      erreurs.add(
        ErreurAnnotation(_nom(f), null, 'code OSIS inconnu : $livre'),
      );
    }
    final statut = contenu['statut'];
    if (statut is! String || !statutsLivre.contains(statut)) {
      erreurs.add(
        ErreurAnnotation(
          _nom(f),
          null,
          '« statut » doit valoir en_cours ou termine',
        ),
      );
    }
    final dansLeCorpus = contenu['dans_le_corpus'];
    if (dansLeCorpus != null && dansLeCorpus is! bool) {
      erreurs.add(
        ErreurAnnotation(
          _nom(f),
          null,
          '« dans_le_corpus » doit valoir true ou false',
        ),
      );
    }
    termine = exigerTermine || statut == 'termine';
    if (termine) _relectures(contenu);
  }

  /// Un livre terminé a été relu par deux personnes, et leurs noms sont
  /// consignés (LUM-033 à LUM-036).
  void _relectures(YamlMap contenu) {
    for (final cle in relecturesLivre) {
      final relecture = contenu[cle];
      final table = relecture is YamlMap
          ? relecture
          : const <Object?, Object?>{};
      final premiere = table['premiere'] ?? table['redacteur'];
      final seconde = table['seconde'];
      final probleme = premiere == null
          ? 'la première relecture n’est pas consignée'
          : seconde == null
          ? 'la seconde relecture n’est pas consignée'
          : premiere == seconde
          ? 'les deux relectures sont de la même personne ($premiere)'
          : null;
      if (probleme != null) {
        erreurs.add(
          ErreurAnnotation(_nom('livre.yaml'), null, '« $cle » : $probleme'),
        );
      }
    }
  }

  void _entites() {
    const f = 'entites.yaml';
    final entrees = _entrees(f);
    final homonymes = <(int, String)>[];
    for (final (n, e) in entrees) {
      final id = _texte(f, n, e, 'id');
      final type = _texte(f, n, e, 'type');
      _texte(f, n, e, 'nom_affiche');
      _texte(f, n, e, 'description');
      if (id == null) continue;
      final m = _idEntite.firstMatch(id);
      if (m == null) {
        _erreur(f, n, 'identifiant mal formé « $id » (ex. PERS:jean-baptiste)');
      } else if (type != null && typeParPrefixe[m.group(1)] != type) {
        _erreur(f, n, 'type « $type » incohérent avec le préfixe de $id');
      }
      if (!entites.add(id)) _erreur(f, n, 'identifiant en double : $id');
      final formes = e['formes'];
      if (formes != null) {
        if (formes is! YamlList ||
            formes.isEmpty ||
            formes.any((x) => x is! String || x.isEmpty)) {
          _erreur(f, n, '« formes » doit être une liste de textes non vides');
        } else {
          formesEntites[id] = {for (final x in formes) x as String};
        }
      }
      final h = e['homonymes'];
      if (h == null) continue;
      if (h is! YamlList) {
        _erreur(f, n, '« homonymes » doit être une liste');
        continue;
      }
      for (final x in h) {
        homonymes.add((n, '$x'));
      }
    }
    for (final (n, id) in homonymes) {
      if (!entites.contains(id)) _erreur(f, n, 'homonyme non défini : $id');
    }
  }

  void _mentions() {
    const f = 'mentions.yaml';
    final vues = <String>{};
    for (final (n, e) in _entrees(f)) {
      final verset = _verset(f, n, e, 'verset');
      final forme = _texte(f, n, e, 'forme');
      final occurrence = _entier(f, n, e, 'occurrence', min: 1);
      final entite = _entite(f, n, e);
      _statut(f, n, e);
      final formesAdmises = formesEntites[entite];
      if (forme != null &&
          formesAdmises != null &&
          !formesAdmises.contains(forme)) {
        _erreur(f, n, '« $forme » n’est pas une des formes de $entite');
      }
      final confiance = e['confiance'];
      if (confiance != null &&
          (confiance is! num || confiance < 0 || confiance > 1)) {
        _erreur(f, n, '« confiance » doit être un nombre entre 0 et 1');
      }
      if (verset == null || forme == null || occurrence == null) continue;
      final trouvees = _occurrences(textes[verset]!, forme);
      if (trouvees == 0) {
        _erreur(f, n, 'la forme « $forme » est absente du texte de $verset');
      } else if (occurrence > trouvees) {
        _erreur(
          f,
          n,
          'occurrence $occurrence demandée, mais « $forme » n’apparaît que '
          '$trouvees fois dans $verset',
        );
      }
      if (!vues.add('$verset|$forme|$occurrence')) {
        _erreur(f, n, 'mention en double : $verset, « $forme », $occurrence');
      }
    }
  }

  void _locuteurs() {
    const f = 'locuteurs.yaml';
    for (final (n, e) in _entrees(f)) {
      final verset = _verset(f, n, e, 'verset');
      final debut = _entier(f, n, e, 'debut');
      final fin = _entier(f, n, e, 'fin', min: 1);
      _entite(f, n, e);
      _statut(f, n, e);
      final exclu = e['exclu_qui'];
      if (exclu != null && exclu is! bool) {
        _erreur(f, n, '« exclu_qui » doit valoir true ou false');
      }
      if (verset == null || debut == null || fin == null) continue;
      final longueur = textes[verset]!.length;
      if (debut >= fin || fin > longueur) {
        _erreur(
          f,
          n,
          'positions $debut-$fin invalides : il faut debut < fin ≤ $longueur '
          '(longueur de $verset)',
        );
      }
    }
  }

  void _evenements() {
    const f = 'evenements.yaml';
    final ids = <String>{};
    final rangsParSequence = <String, List<(int, int)>>{};
    for (final (n, e) in _entrees(f)) {
      final id = _texte(f, n, e, 'id');
      _texte(f, n, e, 'libelle');
      final sequence = _texte(f, n, e, 'sequence');
      final rang = _entier(f, n, e, 'rang', min: 1);
      final cle = _verset(f, n, e, 'verset_cle');
      if (id != null) {
        if (!_idEvenement.hasMatch(id)) {
          _erreur(
            f,
            n,
            'identifiant mal formé « $id » (ex. EVT:bapteme-de-jesus)',
          );
        }
        if (!ids.add(id)) _erreur(f, n, 'identifiant en double : $id');
      }
      final versets = e['versets'];
      if (versets is! YamlList || versets.isEmpty) {
        _erreur(f, n, '« versets » doit être une liste non vide');
      } else {
        for (final v in versets) {
          if (!textes.containsKey('$v')) {
            _erreur(
              f,
              n,
              '« versets » : le verset $v n’existe pas dans $livre',
            );
          }
        }
        if (cle != null && !versets.contains(cle)) {
          _erreur(f, n, '« verset_cle » ($cle) doit figurer dans « versets »');
        }
      }
      if (sequence != null && rang != null) {
        rangsParSequence.putIfAbsent(sequence, () => []).add((n, rang));
      }
    }
    for (final MapEntry(key: sequence, value: liste)
        in rangsParSequence.entries) {
      final vus = <int>{};
      for (final (n, rang) in liste) {
        if (!vus.add(rang)) {
          _erreur(f, n, 'rang $rang en double dans la séquence « $sequence »');
        }
      }
      final attendus = {for (var r = 1; r <= vus.length; r++) r};
      if (!vus.containsAll(attendus) || vus.length != attendus.length) {
        final tries = vus.toList()..sort();
        erreurs.add(
          ErreurAnnotation(
            _nom(f),
            null,
            'séquence « $sequence » : rangs $tries, attendus 1 à ${vus.length} '
            'sans trou',
          ),
        );
      }
    }
  }

  void _pericopes() {
    const f = 'pericopes.yaml';
    final ids = <String>{};
    final plages = <(int, String, int, int)>[];
    for (final (n, e) in _entrees(f)) {
      final id = _texte(f, n, e, 'id');
      _texte(f, n, e, 'titre');
      final debut = _verset(f, n, e, 'debut');
      final fin = _verset(f, n, e, 'fin');
      // Statut facultatif (LUM-032) ; s'il est présent, mêmes règles que
      // mentions / locuteurs (interdit « propose » si le livre est terminé).
      if (e.containsKey('statut')) {
        _statut(f, n, e);
      }
      if (id != null) {
        if (!_idPericope.hasMatch(id)) {
          _erreur(f, n, 'identifiant mal formé « $id » (ex. PER:mark-bapteme)');
        }
        if (!ids.add(id)) _erreur(f, n, 'identifiant en double : $id');
      }
      if (debut == null || fin == null) continue;
      if (rangs[debut]! > rangs[fin]!) {
        _erreur(f, n, 'début ($debut) après la fin ($fin)');
        continue;
      }
      plages.add((n, id ?? '?', rangs[debut]!, rangs[fin]!));
    }
    plages.sort((a, b) => a.$3.compareTo(b.$3));
    for (var i = 1; i < plages.length; i++) {
      final (_, idAvant, _, finAvant) = plages[i - 1];
      final (n, id, debut, _) = plages[i];
      if (debut <= finAvant) {
        _erreur(f, n, '$id chevauche $idAvant');
      } else if (termine && debut != finAvant + 1) {
        _erreur(
          f,
          n,
          'trou entre $idAvant et $id : ${ordre[finAvant + 1]} n’est dans '
          'aucune péricope',
        );
      }
    }
    if (termine && ordre.isNotEmpty) {
      if (plages.isEmpty) {
        erreurs.add(
          ErreurAnnotation(_nom(f), null, 'livre « termine » sans péricope'),
        );
      } else {
        if (plages.first.$3 != 0) {
          erreurs.add(
            ErreurAnnotation(
              _nom(f),
              null,
              'les péricopes ne couvrent pas le début du livre '
              '(${ordre.first})',
            ),
          );
        }
        if (plages.map((x) => x.$4).reduce((a, b) => a > b ? a : b) !=
            ordre.length - 1) {
          erreurs.add(
            ErreurAnnotation(
              _nom(f),
              null,
              'les péricopes ne couvrent pas la fin du livre (${ordre.last})',
            ),
          );
        }
      }
    }
  }

  void _versetsAvecRaison(String f) {
    final vus = <String>{};
    for (final (n, e) in _entrees(f)) {
      final verset = _verset(f, n, e, 'verset');
      _texte(f, n, e, 'raison');
      if (verset != null && !vus.add(verset)) {
        _erreur(f, n, 'verset en double : $verset');
      }
    }
  }
}

/// Nombre d'occurrences de [forme] comme mot entier dans [texte]. Un trait
/// d'union fait partie du mot : « Jean » ne compte pas dans
/// « Jean-Baptiste ».
int _occurrences(String texte, String forme) => RegExp(
  '(?<![\\p{L}-])${RegExp.escape(forme)}(?![\\p{L}-])',
  unicode: true,
).allMatches(texte).length;
