/// Grammaires d'encouragements (LUM-082, ENC-04).
///
/// Un message est une suite d'emplacements (`slots`). Le contrôle énumère
/// toutes les combinaisons, calcule leur empreinte et exige qu'elles
/// figurent dans `expansions_relues.txt`. Au-delà de 200 combinaisons, la
/// grammaire est refusée : la relecture ne serait plus faisable.
library;

import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:domain/domain.dart';
import 'package:yaml/yaml.dart';

import 'bank_file.dart';

/// Plafond de combinaisons par grammaire.
const int limiteCombinaisons = 200;

/// Clés permises d'une grammaire.
const Set<String> grammarEntryKeys = {'id', 'trigger', 'conditions', 'slots'};

/// Une combinaison, dans l'ordre des emplacements, fragments séparés par
/// une espace.
class CombinaisonGrammaire {
  const CombinaisonGrammaire({
    required this.grammaire,
    required this.texte,
    required this.empreinte,
  });

  final String grammaire;
  final String texte;

  /// SHA-256 hexadécimal du texte UTF-8.
  final String empreinte;
}

/// Résultat du contrôle : problèmes de forme, combinaisons absentes du
/// fichier relu, et nombre de combinaisons acceptables.
typedef ControleGrammaires = ({
  List<String> problems,
  List<CombinaisonGrammaire> manquantes,
  int total,
});

/// Empreinte d'une phrase assemblée.
String empreinteCombinaison(String texte) =>
    sha256.convert(utf8.encode(texte)).toString();

/// Contrôle [yaml] (`grammaires.yaml`) contre [relues]
/// (`expansions_relues.txt` : une ligne `id<TAB>empreinte<TAB>texte`).
ControleGrammaires controlerGrammaires({
  required String yaml,
  required String relues,
  String source = '',
}) {
  final problems = <String>[];
  final combinaisons = <CombinaisonGrammaire>[];
  final Object? racine;
  try {
    racine = loadYaml(yaml);
  } on YamlException catch (e) {
    return (
      problems: ['$source : YAML invalide : $e'],
      manquantes: const [],
      total: 0,
    );
  }
  if (racine == null) {
    return (problems: problems, manquantes: const [], total: 0);
  }
  if (racine is! YamlList) {
    return (
      problems: ['$source : une liste est attendue'],
      manquantes: const [],
      total: 0,
    );
  }
  final triggers = {
    for (final t in EncouragementTrigger.values) _snake(t.name): t,
  };
  final vus = <String>{};
  for (final (i, entree) in racine.indexed) {
    final ou = entree is YamlMap && entree['id'] != null
        ? '${entree['id']}'
        : 'grammaire ${i + 1}';
    void problem(String message) => problems.add('$ou : $message');
    if (entree is! YamlMap) {
      problem('un dictionnaire est attendu');
      continue;
    }
    for (final k in entree.keys) {
      if (!grammarEntryKeys.contains(k)) problem('clé inconnue « $k »');
    }
    if (!vus.add(ou)) problem('identifiant déjà utilisé');
    final trigger = triggers[entree['trigger']];
    if (trigger == null) {
      problem('trigger inconnu « ${entree['trigger']} »');
      continue;
    }
    final conditions = entree['conditions'] ?? YamlMap();
    if (conditions is! YamlMap) {
      problem('conditions : un dictionnaire est attendu');
      continue;
    }
    for (final k in conditions.keys) {
      if (!bankConditionKeys.contains(k)) {
        problem('condition inconnue « $k »');
      }
    }
    final slots = entree['slots'];
    if (slots is! YamlMap || slots.isEmpty) {
      problem('slots : au moins un emplacement est attendu');
      continue;
    }
    final listes = <List<String>>[];
    var emplacementInvalide = false;
    for (final cle in slots.keys) {
      final fragments = slots[cle];
      if (fragments is! YamlList || fragments.isEmpty) {
        problem('emplacement « $cle » : une liste non vide est attendue');
        emplacementInvalide = true;
        continue;
      }
      final textes = <String>[];
      for (final fragment in fragments) {
        if (fragment is! String || fragment.trim().isEmpty) {
          problem('emplacement « $cle » : fragment vide');
          emplacementInvalide = true;
          continue;
        }
        final soucis = templateProblems(fragment);
        for (final souci in soucis) {
          problem('emplacement « $cle » : $souci');
        }
        if (soucis.isNotEmpty) {
          emplacementInvalide = true;
          continue;
        }
        textes.add(fragment);
      }
      if (textes.isNotEmpty) listes.add(textes);
    }
    if (emplacementInvalide || listes.isEmpty) continue;
    final nombre = listes.fold<int>(1, (n, liste) => n * liste.length);
    if (nombre > limiteCombinaisons) {
      problem('$nombre combinaisons, limite $limiteCombinaisons');
      continue;
    }
    combinaisons.addAll([
      for (final texte in _combiner(listes))
        CombinaisonGrammaire(
          grammaire: ou,
          texte: texte,
          empreinte: empreinteCombinaison(texte),
        ),
    ]);
    // Le déclencheur et les conditions sont relus avec la grammaire :
    // ils ne changent pas la phrase, mais une grammaire illisible ne
    // doit pas passer. La construction des conditions vérifie les types.
    try {
      final lues = EncouragementConditions(
        scoreMin: (conditions['score_min'] as num?)?.toDouble(),
        scoreMax: (conditions['score_max'] as num?)?.toDouble(),
        category: conditions['category'] as String?,
        levelMin: conditions['level_min'] as int?,
        levelMax: conditions['level_max'] as int?,
        milestone: conditions['milestone'] as int?,
        revisionsMin: conditions['revisions_min'] as int?,
      );
      const paliers = {10, 25, 50, 75, 100};
      if (lues.milestone != null && !paliers.contains(lues.milestone)) {
        problem('palier inconnu « ${lues.milestone} »');
      }
    } on TypeError {
      problem('une condition a un type inattendu');
    }
  }

  final presentes = _lignesRelues(relues, problems);
  final manquantes = [
    for (final c in combinaisons)
      if (!presentes.contains('${c.grammaire}\t${c.empreinte}\t${c.texte}')) c,
  ];
  return (
    problems: problems,
    manquantes: manquantes,
    total: combinaisons.length,
  );
}

/// Le fichier à relire : une combinaison par ligne, même format que
/// `expansions_relues.txt`.
String expansionsARelire(List<CombinaisonGrammaire> manquantes) {
  if (manquantes.isEmpty) return '';
  return '${manquantes.map((c) => '${c.grammaire}\t${c.empreinte}\t${c.texte}').join('\n')}\n';
}

Set<String> _lignesRelues(String relues, List<String> problems) {
  final lignes = <String>{};
  for (final (i, brute) in relues.split('\n').indexed) {
    final ligne = brute.trimRight();
    if (ligne.isEmpty || ligne.startsWith('#')) continue;
    final morceaux = ligne.split('\t');
    if (morceaux.length != 3 || morceaux.any((m) => m.isEmpty)) {
      problems.add('expansions_relues.txt:${i + 1} : ligne illisible');
      continue;
    }
    if (morceaux[1] != empreinteCombinaison(morceaux[2])) {
      problems.add(
        'expansions_relues.txt:${i + 1} : empreinte fausse pour « ${morceaux[2]} »',
      );
    }
    lignes.add(ligne);
  }
  return lignes;
}

/// Produit cartésien, dans l'ordre des emplacements.
List<String> _combiner(List<List<String>> emplacements) {
  var acc = <String>[''];
  for (final fragments in emplacements) {
    acc = [
      for (final prefixe in acc)
        for (final fragment in fragments)
          prefixe.isEmpty ? fragment : '$prefixe $fragment',
    ];
  }
  return acc;
}

String _snake(String camel) =>
    camel.replaceAllMapped(RegExp('[A-Z]'), (m) => '_${m[0]!.toLowerCase()}');
