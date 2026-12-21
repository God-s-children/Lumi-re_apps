/// Question envoyée aux joueurs, sans la clé de réponse (LUM-150).
library;

import '../model/question.dart';

/// Ce que les téléphones peuvent afficher avant la correction.
///
/// Les choix et les éléments à ordonner sont là, parce qu'il faut les
/// montrer. L'index juste, l'ordre juste, le booléen et les formes
/// acceptées n'y sont pas.
Map<String, Object?> questionPublique(Question question) {
  final cle = question.answerKey;
  return {
    'fingerprint': question.fingerprint,
    'patternId': question.patternId.name,
    'gridRow': question.gridRow,
    'prompt': question.prompt,
    'passage': [for (final segment in question.passage) segment.toJson()],
    'passageVerseId': question.passageVerseId,
    'contextVerseIds': question.contextVerseIds,
    'supportVerseIds': question.supportVerseIds,
    'seed': question.seed,
    'generatorVersion': question.generatorVersion,
    'corpusVersion': question.corpusVersion,
    'mode': question.answerMode.name,
    if (cle is ChoiceAnswerKey)
      'choix': [for (final choix in cle.choices) choix.label],
    if (cle is TypingAnswerKey) 'trous': cle.blanks.length,
    if (cle is OrderingAnswerKey) 'elements': cle.items,
  };
}

/// Clés qui ne doivent jamais apparaître dans [questionPublique].
const clesInterditesQuestionPublique = {
  'acceptedForms',
  'accepted_forms',
  'correctIndex',
  'correct_index',
  'correctOrder',
  'correct_order',
  'correctBool',
  'correct_bool',
  'isTrue',
  'is_true',
};

/// Les clés interdites trouvées dans [valeur], à n'importe quelle profondeur.
List<String> clesInterditesPresentes(Object? valeur) {
  final trouvees = <String>[];
  void visiter(Object? courant) {
    if (courant is Map) {
      for (final entree in courant.entries) {
        if (clesInterditesQuestionPublique.contains(entree.key)) {
          trouvees.add('${entree.key}');
        }
        visiter(entree.value);
      }
    } else if (courant is List) {
      for (final element in courant) {
        visiter(element);
      }
    }
  }

  visiter(valeur);
  return trouvees;
}
