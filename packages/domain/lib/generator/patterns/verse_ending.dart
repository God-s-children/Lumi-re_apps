/// Patron « la suite du verset » (D26, #229).
library;

import '../../model/corpus.dart';
import '../../model/question.dart';
import '../../text/normaliser.dart';
import '../generator_version.dart';
import '../grid.dart';
import '../prng.dart';
import '../verse_choices.dart';

/// Génère une question [PatternId.verseEnding], ou `null` si le verset ne se
/// coupe pas bien ou si le livre n'a pas assez de fins comparables.
///
/// Le début affiché et la bonne fin redonnent exactement le verset (D24).
Question? generateVerseEnding({
  required Verse verse,
  required BookVerseChoices book,
  required int gridRow,
  required int seed,
  required String corpusVersion,
  List<String> contextVerseIds = const [],
  List<String> contextTexts = const [],
}) {
  final settings = gridRowSettings(gridRow);
  final rng = Prng(seed);
  final context = contextTexts.map(normaliser).join(' ');

  for (final cut in rng.shuffle(book.cutsOf(verse))) {
    // Un refrain visible dans le contexte donnerait la réponse.
    if (context.contains(normaliser(cut.ending))) continue;
    final others = book.endingsLike(
      cut: cut,
      hiddenIds: contextVerseIds.toSet(),
      need: settings.choiceCount - 1,
      proximity: settings.proximity,
      rng: rng,
    );
    if (others.length < settings.choiceCount - 1) continue;

    final all = [cut.ending, ...others];
    final order = rng.shuffle([for (var i = 0; i < all.length; i++) i]);
    final answerKey = AnswerKey.choice(
      choices: [
        for (final i in order) Choice(parts: [all[i]]),
      ],
      correctIndex: order.indexOf(0),
    );
    const prompt = 'Comment ce verset se termine-t-il ?';
    final passage = [PassageSegment.text(cut.beginning)];
    return Question(
      fingerprint: questionFingerprint(
        generatorVersion: generatorVersion,
        patternId: PatternId.verseEnding,
        supportVerseIds: [verse.id],
        prompt: prompt,
        passage: passage,
        answerKey: answerKey,
      ),
      patternId: PatternId.verseEnding,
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
  return null;
}
