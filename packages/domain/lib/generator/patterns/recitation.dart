/// Deux patrons de récitation.
///
/// - [PatternId.writeVerse] : « Écrivez Jean 1:1 », l'utilisateur tape le texte.
/// - [PatternId.citeReference] : le texte est affiché, l'utilisateur tape
///   la référence.
library;

import '../../model/corpus.dart';
import '../../model/question.dart';
import '../generator_version.dart';

/// Au-delà, le verset entier n'est plus demandé à l'écrit (le champ
/// resterait trop long sur un téléphone). La référence, elle, peut porter
/// sur n'importe quel verset.
const int maxWriteVerseLength = 240;

/// Génère « Écrivez Jean 1:1 », ou `null` si le verset est trop long ou
/// non éligible.
///
/// Le passage est un seul trou dont la forme acceptée est le texte exact
/// du verset : une fois rempli, il redonne ce texte (décision D24).
Question? generateWriteVerse({
  required Verse verse,
  required VerseAnnotation annotation,
  required Book book,
  required int gridRow,
  required int seed,
  required String corpusVersion,
}) {
  if (!annotation.eligible) return null;
  if (verse.text.length > maxWriteVerseLength) return null;

  final prompt = 'Écrivez ${book.shortName} ${verse.chapter}:${verse.number}.';
  const passage = [PassageSegment.blank(0)];
  final answerKey = AnswerKey.typing(
    blanks: [
      Blank(acceptedForms: [verse.text]),
    ],
    severity: Severity.normal,
  );
  final fingerprint = questionFingerprint(
    generatorVersion: generatorVersion,
    patternId: PatternId.writeVerse,
    supportVerseIds: [verse.id],
    prompt: prompt,
    passage: passage,
    answerKey: answerKey,
  );

  return Question(
    fingerprint: fingerprint,
    patternId: PatternId.writeVerse,
    gridRow: gridRow,
    prompt: prompt,
    passage: passage,
    passageVerseId: verse.id,
    supportVerseIds: [verse.id],
    answerKey: answerKey,
    seed: seed,
    generatorVersion: generatorVersion,
    corpusVersion: corpusVersion,
  );
}

/// Génère « Quelle est la référence de ce verset ? », ou `null` si le
/// verset n'est pas éligible.
///
/// Le passage est le texte exact, sans trou. La réponse tapée est
/// « Jean 3:16 » : le validateur ignore la casse, les accents et les
/// deux-points.
Question? generateCiteReference({
  required Verse verse,
  required VerseAnnotation annotation,
  required Book book,
  required int gridRow,
  required int seed,
  required String corpusVersion,
}) {
  if (!annotation.eligible) return null;

  const prompt = 'Quelle est la référence de ce verset ?';
  final passage = [PassageSegment.text(verse.text)];
  final reference = '${book.shortName} ${verse.chapter}:${verse.number}';
  final answerKey = AnswerKey.typing(
    blanks: [
      Blank(acceptedForms: [reference]),
    ],
    severity: Severity.normal,
  );
  final fingerprint = questionFingerprint(
    generatorVersion: generatorVersion,
    patternId: PatternId.citeReference,
    supportVerseIds: [verse.id],
    prompt: prompt,
    passage: passage,
    answerKey: answerKey,
  );

  return Question(
    fingerprint: fingerprint,
    patternId: PatternId.citeReference,
    gridRow: gridRow,
    prompt: prompt,
    passage: passage,
    passageVerseId: verse.id,
    supportVerseIds: [verse.id],
    answerKey: answerKey,
    seed: seed,
    generatorVersion: generatorVersion,
    corpusVersion: corpusVersion,
  );
}
