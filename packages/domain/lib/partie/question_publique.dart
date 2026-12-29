/// Question envoyée aux joueurs, sans la clé de réponse (LUM-150).
library;

import '../model/question.dart';

/// Ce que les téléphones peuvent afficher avant la correction.
///
/// Les choix et les éléments à ordonner sont là, parce qu'il faut les
/// montrer. L'index juste, l'ordre juste, le booléen et les formes
/// acceptées n'y sont pas, ni ce qui permet de les retrouver :
/// - `supportVerseIds` : pour « Quel chapitre ? », `Mark.5.3` donne la
///   réponse ; pour l'ordre, les versets donnent la chronologie ;
/// - `seed` : le générateur, public, refait la question et sa clé ;
/// - `fingerprint` : l'empreinte est calculée avec la clé, il suffit
///   d'essayer chaque choix.
/// Pour « Quel chapitre ? », le verset du passage et ceux du contexte
/// manquent aussi, pour la même raison. Pour l'ordre, le contexte (versets
/// clés d'un autre niveau) donnerait la chronologie. Le serveur désigne la
/// question par son rang dans la partie et envoie les références après la
/// correction.
Map<String, Object?> questionPublique(Question question) {
  final cle = question.answerKey;
  final versetsSansReponse = question.patternId != PatternId.chapter;
  final contexteSansReponse =
      versetsSansReponse &&
      question.patternId != PatternId.order &&
      question.patternId != PatternId.bankOrder;
  return {
    'patternId': question.patternId.name,
    'gridRow': question.gridRow,
    'prompt': question.prompt,
    'passage': [for (final segment in question.passage) segment.toJson()],
    if (versetsSansReponse) 'passageVerseId': question.passageVerseId,
    if (contexteSansReponse) 'contextVerseIds': question.contextVerseIds,
    'generatorVersion': question.generatorVersion,
    'corpusVersion': question.corpusVersion,
    'mode': question.answerMode.name,
    if (question.explanation != null) 'explanation': question.explanation,
    if (cle is ChoiceAnswerKey)
      'choix': [for (final choix in cle.choices) choix.label],
    if (cle is TypingAnswerKey) 'trous': cle.blanks.length,
    if (cle is OrderingAnswerKey) 'elements': cle.items,
    if (cle is MatchingAnswerKey) ...{'gauche': cle.left, 'droite': cle.right},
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
  'correctRightIndices',
  'correct_right_indices',
  'fingerprint',
  'seed',
  'supportVerseIds',
  'support_verse_ids',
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
