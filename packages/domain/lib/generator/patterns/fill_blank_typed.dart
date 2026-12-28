/// Patron TROU_LIBRE (LUM-044).
library;

import '../../model/corpus.dart';
import '../../model/question.dart';
import '../../text/normaliser.dart';
import '../generator_version.dart';
import '../grid.dart';
import '../prng.dart';
import 'fill_blank_shared.dart';

/// Génère une question [PatternId.fillBlankTyped], ou `null` si le verset
/// n'a pas assez de mots masquables.
///
/// La [AnswerKey.typing] contient, pour chaque trou, le texte exact masqué
/// en tête de [Blank.acceptedForms], puis d'éventuelles variantes du lexique
/// des noms propres, et la [Severity] de la ligne de grille.
Question? generateFillBlankTyped({
  required Verse verse,
  required VerseAnnotation annotation,
  required int gridRow,
  required int seed,
  required String corpusVersion,
  List<String> contextVerseIds = const [],
  List<String> contextTexts = const [],
  List<ProperName> properNames = const [],
}) {
  if (!annotation.eligible || annotation.maskableWords.isEmpty) return null;
  final settings = gridRowSettings(gridRow);
  // Lignes 1 à 3 : TROU_CHOIX seulement. Sans sévérité, pas de TROU_LIBRE.
  final severity = settings.severity;
  if (severity == null) return null;
  final rng = Prng(seed);

  // Qualité : uniquement des noms propres bibliques.
  final words = [
    for (final w in knowledgeWords(
      verse,
      annotation,
      contextTexts: contextTexts,
    ))
      if (w.category == MaskableCategory.properName) w,
  ];
  if (words.isEmpty) return null;

  final count = blankCountFor(settings, words.length, rng);
  final blanks = pickBlanks(words, count, rng);
  if (blanks.length < settings.minBlanks) return null;
  blanks.sort((a, b) => a.start.compareTo(b.start));

  final answerBlanks = [
    for (final w in blanks)
      Blank(
        acceptedForms: _acceptedForms(
          formOf(verse, w),
          w.category,
          properNames,
        ),
      ),
  ];

  final passage = buildBlankPassage(verse.text, blanks);
  final answerKey = AnswerKey.typing(blanks: answerBlanks, severity: severity);
  final prompt = answerBlanks.length == 1
      ? 'Complétez le verset en tapant le mot manquant.'
      : 'Complétez le verset en tapant les mots manquants.';
  final fingerprint = questionFingerprint(
    generatorVersion: generatorVersion,
    patternId: PatternId.fillBlankTyped,
    supportVerseIds: [verse.id],
    prompt: prompt,
    passage: passage,
    answerKey: answerKey,
  );

  return Question(
    fingerprint: fingerprint,
    patternId: PatternId.fillBlankTyped,
    gridRow: gridRow,
    prompt: prompt,
    passage: passage,
    passageVerseId: verse.id,
    contextVerseIds: contextVerseIds,
    supportVerseIds: [verse.id],
    answerKey: answerKey,
    seed: seed,
    generatorVersion: generatorVersion,
    corpusVersion: corpusVersion,
  );
}

/// Première forme = texte exact du verset ; puis variantes du lexique.
List<String> _acceptedForms(
  String exact,
  MaskableCategory category,
  List<ProperName> lexicon,
) {
  final forms = <String>[exact];
  if (category != MaskableCategory.properName &&
      category != MaskableCategory.divineTitle) {
    return forms;
  }
  final norm = normaliser(exact);
  final seen = {norm};
  for (final p in lexicon) {
    if (p.normalizedForm != norm) continue;
    for (final candidate in [p.canonicalForm]) {
      final n = normaliser(candidate);
      if (seen.add(n)) forms.add(candidate);
    }
  }
  return forms;
}
