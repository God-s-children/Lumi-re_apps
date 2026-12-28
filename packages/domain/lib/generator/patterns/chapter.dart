/// Patron CHAPITRE (LUM-045).
library;

import '../../config/parametres.dart';
import '../../model/corpus.dart';
import '../../model/question.dart';
import '../generator_version.dart';
import '../grid.dart';
import '../prng.dart';

/// Génère une question [PatternId.chapter], ou `null` si le livre n'a qu'un
/// seul chapitre (patron indisponible) ou pas assez de distracteurs.
Question? generateChapter({
  required Verse verse,
  required Book book,
  required int gridRow,
  required int seed,
  required String corpusVersion,
  List<String> contextVerseIds = const [],
}) {
  if (book.chapterCount <= 1) return null;
  // Livres trop longs (Psaumes…) : un numéro de chapitre n'enseigne rien.
  if (book.chapterCount > chapterPatternMaxBookChapters) return null;

  final settings = gridRowSettings(gridRow);
  final rng = Prng(seed);
  final correct = verse.chapter;
  final choiceCount = settings.choiceCount < book.chapterCount
      ? settings.choiceCount
      : book.chapterCount;
  if (choiceCount < 2) return null;

  final distractors = _pickChapterDistractors(
    correct: correct,
    chapterCount: book.chapterCount,
    need: choiceCount - 1,
    proximity: settings.proximity,
    rng: rng,
  );
  if (distractors.length < choiceCount - 1) return null;

  final allChapters = [correct, ...distractors];
  final order = rng.shuffle([for (var i = 0; i < allChapters.length; i++) i]);
  final choices = [
    for (final i in order) Choice(parts: ['Chapitre ${allChapters[i]}']),
  ];
  final correctIndex = order.indexOf(0);

  final prompt =
      'Dans quel chapitre ${book.genitiveForm} se trouve ce verset ?';
  final passage = [PassageSegment.text(verse.text)];
  final answerKey = AnswerKey.choice(
    choices: choices,
    correctIndex: correctIndex,
  );
  final fingerprint = questionFingerprint(
    generatorVersion: generatorVersion,
    patternId: PatternId.chapter,
    supportVerseIds: [verse.id],
    prompt: prompt,
    passage: passage,
    answerKey: answerKey,
  );

  return Question(
    fingerprint: fingerprint,
    patternId: PatternId.chapter,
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

/// Écarts autorisés pour le patron CHAPITRE (section 4.3).
bool chapterGapMatches(DistractorProximity proximity, int gap) {
  if (gap <= 0) return false;
  return switch (proximity) {
    DistractorProximity.distant => gap >= 5,
    DistractorProximity.medium => gap >= 2 && gap <= 4,
    DistractorProximity.close => gap >= 1 && gap <= 3,
    DistractorProximity.neighbor => gap >= 1 && gap <= 2,
    DistractorProximity.veryClose => gap == 1,
  };
}

/// Ordre d'élargissement pour CHAPITRE (section 4.3) : les bandes d'écart
/// ne sont pas emboîtées comme pour TROU_CHOIX, on élargit donc du plus
/// proche au plus éloigné à partir de la proximité demandée.
const _chapterWidenOrder = [
  DistractorProximity.veryClose,
  DistractorProximity.neighbor,
  DistractorProximity.close,
  DistractorProximity.medium,
  DistractorProximity.distant,
];

List<int> _pickChapterDistractors({
  required int correct,
  required int chapterCount,
  required int need,
  required DistractorProximity proximity,
  required Prng rng,
}) {
  final start = _chapterWidenOrder.indexOf(proximity);
  final picked = <int>[];
  final used = <int>{correct};

  for (
    var i = start;
    i < _chapterWidenOrder.length && picked.length < need;
    i++
  ) {
    final level = _chapterWidenOrder[i];
    final pool = [
      for (var c = 1; c <= chapterCount; c++)
        if (!used.contains(c) && chapterGapMatches(level, (c - correct).abs()))
          c,
    ];
    if (pool.isEmpty) continue;
    for (final c in rng.shuffle(pool)) {
      if (picked.length >= need) break;
      picked.add(c);
      used.add(c);
    }
  }

  if (picked.length >= need) return picked;

  // Dernier recours : n'importe quels autres chapitres.
  final any = [
    for (var c = 1; c <= chapterCount; c++)
      if (!used.contains(c)) c,
  ];
  for (final c in rng.shuffle(any)) {
    if (picked.length >= need) break;
    picked.add(c);
  }
  return picked.length >= need ? picked : const [];
}
