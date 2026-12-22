/// Lecture de `data/encouragements/banque.yaml` (LUM-081).
///
/// Chaque entrée a les clés `id`, `trigger`, `conditions`, `text`,
/// `reviewed_by`, `reviewed_on` et `active` (format décrit dans
/// `packages/domain/lib/encouragements/bank.dart`). Une clé inconnue, un
/// déclencheur inconnu, une variable hors de la liste fermée ou un message
/// actif non relu sont des erreurs.
library;

import 'dart:io';

import 'package:domain/domain.dart';
import 'package:yaml/yaml.dart';

/// Clés permises d'une entrée.
const Set<String> bankEntryKeys = {
  'id',
  'trigger',
  'conditions',
  'text',
  'reviewed_by',
  'reviewed_on',
  'active',
};

/// Clés permises des conditions.
const Set<String> bankConditionKeys = {
  'score_min',
  'score_max',
  'category',
  'level_min',
  'level_max',
  'milestone',
  'revisions_min',
};

/// Le contenu de la banque et ses problèmes.
typedef EncouragementBank = ({
  List<EncouragementMessage> messages,
  List<String> problems,
});

/// Lit et contrôle la banque [file].
EncouragementBank readEncouragementBank(File file) =>
    parseEncouragementBank(file.readAsStringSync(), source: file.path);

/// Lit et contrôle le texte YAML d'une banque.
EncouragementBank parseEncouragementBank(String yaml, {String source = ''}) {
  final problems = <String>[];
  final messages = <EncouragementMessage>[];
  final Object? racine;
  try {
    racine = loadYaml(yaml);
  } on YamlException catch (e) {
    return (messages: messages, problems: ['$source : YAML invalide : $e']);
  }
  if (racine == null) return (messages: messages, problems: problems);
  if (racine is! YamlList) {
    return (messages: messages, problems: ['$source : une liste est attendue']);
  }
  final triggers = {
    for (final t in EncouragementTrigger.values) _snake(t.name): t,
  };
  for (final (i, entree) in racine.indexed) {
    final ou = entree is YamlMap && entree['id'] != null
        ? '${entree['id']}'
        : 'entrée ${i + 1}';
    void problem(String message) => problems.add('$ou : $message');
    if (entree is! YamlMap) {
      problem('un dictionnaire est attendu');
      continue;
    }
    for (final k in entree.keys) {
      if (!bankEntryKeys.contains(k)) problem('clé inconnue « $k »');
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
    final trigger = triggers[entree['trigger']];
    if (trigger == null) {
      problem(
        'trigger inconnu « ${entree['trigger']} » '
        '(attendu : ${triggers.keys.join(', ')})',
      );
      continue;
    }
    try {
      messages.add(
        EncouragementMessage(
          id: '${entree['id'] ?? ''}',
          trigger: trigger,
          conditions: EncouragementConditions(
            scoreMin: (conditions['score_min'] as num?)?.toDouble(),
            scoreMax: (conditions['score_max'] as num?)?.toDouble(),
            category: conditions['category'] as String?,
            levelMin: conditions['level_min'] as int?,
            levelMax: conditions['level_max'] as int?,
            milestone: conditions['milestone'] as int?,
            revisionsMin: conditions['revisions_min'] as int?,
          ),
          text: '${entree['text'] ?? ''}',
          reviewedBy: '${entree['reviewed_by'] ?? ''}',
          reviewedOn: '${entree['reviewed_on'] ?? ''}',
          active: entree['active'] == true,
        ),
      );
    } on TypeError {
      problem('une condition a un type inattendu');
    }
  }
  problems.addAll(bankProblems(messages));
  return (messages: messages, problems: problems);
}

/// Volumes de la banque, par déclencheur, puis par palier (LUM-084).
String encouragementVolumeReport(List<EncouragementMessage> messages) {
  final lignes = StringBuffer('Volumes par événement :\n');
  for (final trigger in EncouragementTrigger.values) {
    final duDeclencheur = [
      for (final m in messages)
        if (m.trigger == trigger) m,
    ];
    lignes.writeln('  ${_snake(trigger.name)} : ${duDeclencheur.length}');
    if (trigger == EncouragementTrigger.coverageMilestone) {
      for (final palier in const [10, 25, 50, 75, 100]) {
        final n = duDeclencheur
            .where((m) => m.conditions.milestone == palier)
            .length;
        lignes.writeln('    palier $palier : $n');
      }
    }
  }
  return lignes.toString();
}

/// `coverageMilestone` → `coverage_milestone`.
String _snake(String camel) =>
    camel.replaceAllMapped(RegExp('[A-Z]'), (m) => '_${m[0]!.toLowerCase()}');
