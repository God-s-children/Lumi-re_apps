/// Patron « le verset suivant » (D26, #229).
library;

import '../../model/corpus.dart';
import '../../model/question.dart';
import '../generator_version.dart';
import '../grid.dart';
import '../prng.dart';
import '../verse_choices.dart';

/// Génère une question [PatternId.nextVerse], ou `null` si le verset est le
/// dernier de son chapitre, si le suivant ne peut pas être proposé, ou si le
/// livre n'a pas assez de versets comparables.
///
/// Les versets de [contextVerseIds] doivent être placés avant [verse] : ceux
/// d'après donneraient la réponse.
Question? generateNextVerse({
  required Verse verse,
  required BookVerseChoices book,
  required int gridRow,
  required int seed,
  required String corpusVersion,
  List<String> contextVerseIds = const [],
}) {
  final next = book.nextOf(verse);
  if (next == null || contextVerseIds.contains(next.id)) return null;

  final settings = gridRowSettings(gridRow);
  final rng = Prng(seed);
  final others = book.versesLike(
    correct: next,
    shown: verse,
    hiddenIds: contextVerseIds.toSet(),
    need: settings.choiceCount - 1,
    proximity: settings.proximity,
    rng: rng,
  );
  if (others.length < settings.choiceCount - 1) return null;

  final all = [next, ...others];
  final order = rng.shuffle([for (var i = 0; i < all.length; i++) i]);
  final answerKey = AnswerKey.choice(
    choices: [
      for (final i in order) Choice(parts: [all[i].text]),
    ],
    correctIndex: order.indexOf(0),
  );
  const prompt = 'Quel verset vient juste après celui-ci ?';
  final passage = [PassageSegment.text(verse.text)];
  return Question(
    fingerprint: questionFingerprint(
      generatorVersion: generatorVersion,
      patternId: PatternId.nextVerse,
      supportVerseIds: [verse.id],
      prompt: prompt,
      passage: passage,
      answerKey: answerKey,
    ),
    patternId: PatternId.nextVerse,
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
