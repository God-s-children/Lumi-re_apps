/// Patron EPISODE (LUM-046).
library;

import '../../model/corpus.dart';
import '../../model/question.dart';
import '../../model/tier_b.dart';
import '../generator_version.dart';
import '../grid.dart';
import '../prng.dart';

/// Génère une question [PatternId.episode], ou `null` si le livre n'a pas
/// de péricopes / pas assez de distracteurs.
Question? generateEpisode({
  required Verse verse,
  required List<Pericope> bookPericopes,
  required int gridRow,
  required int seed,
  required String corpusVersion,
  List<String> contextVerseIds = const [],

  /// Versets presque identiques à [verse] : leur épisode n'est jamais
  /// proposé comme mauvaise réponse.
  Set<String> closeVerseIds = const {},
}) {
  if (bookPericopes.isEmpty) return null;

  final ordered = [...bookPericopes]
    ..sort(
      (a, b) => _verseKey(a.firstVerseId).compareTo(_verseKey(b.firstVerseId)),
    );

  final correctIndexInBook = ordered.indexWhere(
    (p) => _inPericope(verse.id, p),
  );
  if (correctIndexInBook < 0) return null;
  final correct = ordered[correctIndexInBook];
  final ambiguousIds = {
    for (final p in ordered)
      if (p.id != correct.id && closeVerseIds.any((id) => _inPericope(id, p)))
        p.id,
  };

  final settings = gridRowSettings(gridRow);
  final rng = Prng(seed);
  final usable = ordered.length - ambiguousIds.length;
  final choiceCount = settings.choiceCount < usable
      ? settings.choiceCount
      : usable;
  if (choiceCount < 2) return null;

  final distractors = _pickEpisodeDistractors(
    ordered: ordered,
    correctIndex: correctIndexInBook,
    ambiguousIds: ambiguousIds,
    need: choiceCount - 1,
    proximity: settings.proximity,
    verse: verse,
    rng: rng,
  );
  if (distractors.length < choiceCount - 1) return null;

  final all = [correct, ...distractors];
  final order = rng.shuffle([for (var i = 0; i < all.length; i++) i]);
  final choices = [
    for (final i in order) Choice(parts: [all[i].title]),
  ];
  final correctIndex = order.indexOf(0);

  const prompt = 'De quel épisode ce verset est-il tiré ?';
  final passage = [PassageSegment.text(verse.text)];
  final answerKey = AnswerKey.choice(
    choices: choices,
    correctIndex: correctIndex,
  );
  final fingerprint = questionFingerprint(
    generatorVersion: generatorVersion,
    patternId: PatternId.episode,
    supportVerseIds: [verse.id],
    prompt: prompt,
    passage: passage,
    answerKey: answerKey,
  );

  return Question(
    fingerprint: fingerprint,
    patternId: PatternId.episode,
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

/// Élargissement EPISODE : adjacent → ±2 → même chapitre → ±2 chapitres →
/// autres chapitres (les bandes ne sont pas emboîtées).
const _episodeWidenOrder = [
  DistractorProximity.veryClose,
  DistractorProximity.neighbor,
  DistractorProximity.close,
  DistractorProximity.medium,
  DistractorProximity.distant,
];

List<Pericope> _pickEpisodeDistractors({
  required List<Pericope> ordered,
  required int correctIndex,
  required Set<String> ambiguousIds,
  required int need,
  required DistractorProximity proximity,
  required Verse verse,
  required Prng rng,
}) {
  final start = _episodeWidenOrder.indexOf(proximity);
  final picked = <Pericope>[];
  final used = <String>{ordered[correctIndex].id, ...ambiguousIds};

  for (
    var i = start;
    i < _episodeWidenOrder.length && picked.length < need;
    i++
  ) {
    final level = _episodeWidenOrder[i];
    final pool = <Pericope>[];
    for (var j = 0; j < ordered.length; j++) {
      final p = ordered[j];
      if (used.contains(p.id)) continue;
      if (!_matchesEpisodeProximity(
        level: level,
        candidate: p,
        candidateIndex: j,
        correctIndex: correctIndex,
        verse: verse,
      )) {
        continue;
      }
      pool.add(p);
    }
    if (pool.isEmpty) continue;
    for (final p in rng.shuffle(pool)) {
      if (picked.length >= need) break;
      picked.add(p);
      used.add(p.id);
    }
  }

  if (picked.length >= need) return picked;

  // Dernier recours : n'importe quelle autre péricope.
  final any = [
    for (final p in ordered)
      if (!used.contains(p.id)) p,
  ];
  for (final p in rng.shuffle(any)) {
    if (picked.length >= need) break;
    picked.add(p);
  }
  return picked.length >= need ? picked : const [];
}

bool _matchesEpisodeProximity({
  required DistractorProximity level,
  required Pericope candidate,
  required int candidateIndex,
  required int correctIndex,
  required Verse verse,
}) {
  final candChapter = _parseRef(candidate.firstVerseId)?.$2;
  if (candChapter == null) return false;
  final indexGap = (candidateIndex - correctIndex).abs();

  switch (level) {
    case DistractorProximity.distant:
      // Péricopes d'autres chapitres.
      return candChapter != verse.chapter;
    case DistractorProximity.medium:
      // Chapitre ±2.
      return (candChapter - verse.chapter).abs() <= 2 &&
          candChapter != verse.chapter;
    case DistractorProximity.close:
      // Même chapitre.
      return candChapter == verse.chapter;
    case DistractorProximity.neighbor:
      // Péricopes à ±2 dans l'ordre du livre.
      return indexGap >= 1 && indexGap <= 2;
    case DistractorProximity.veryClose:
      // Péricopes adjacentes.
      return indexGap == 1;
  }
}

bool _inPericope(String verseId, Pericope p) {
  final v = _parseRef(verseId);
  final a = _parseRef(p.firstVerseId);
  final b = _parseRef(p.lastVerseId);
  if (v == null || a == null || b == null) return false;
  if (v.$1 != a.$1) return false;
  final key = v.$2 * 1000 + v.$3;
  final lo = a.$2 * 1000 + a.$3;
  final hi = b.$2 * 1000 + b.$3;
  return key >= lo && key <= hi;
}

(String, int, int)? _parseRef(String id) {
  final parts = id.split('.');
  if (parts.length != 3) return null;
  final c = int.tryParse(parts[1]);
  final n = int.tryParse(parts[2]);
  if (c == null || n == null) return null;
  return (parts[0], c, n);
}

int _verseKey(String id) {
  final r = _parseRef(id);
  if (r == null) return 0;
  return r.$2 * 1000 + r.$3;
}
