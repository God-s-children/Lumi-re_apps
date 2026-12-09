/// Masquage commun à TROU_CHOIX et TROU_LIBRE (LUM-043, LUM-044).
library;

import '../../model/corpus.dart';
import '../../model/question.dart';
import '../grid.dart';
import '../prng.dart';

/// Mots masquables non vides du verset.
List<MaskableWord> usableMaskableWords(Verse verse, VerseAnnotation ann) => [
  for (final w in ann.maskableWords)
    if (formOf(verse, w).trim().isNotEmpty) w,
];

int blankCountFor(GridRowSettings settings, int available, Prng rng) {
  final max = settings.maxBlanks < available ? settings.maxBlanks : available;
  final min = settings.minBlanks < max ? settings.minBlanks : max;
  if (min >= max) return max;
  return min + rng.nextInt(max - min + 1);
}

/// Tirage pondéré par score, sans chevauchement de positions.
List<MaskableWord> pickBlanks(List<MaskableWord> words, int count, Prng rng) {
  final remaining = List<MaskableWord>.of(words)
    ..sort((a, b) => b.score.compareTo(a.score));
  final picked = <MaskableWord>[];
  while (picked.length < count && remaining.isNotEmpty) {
    final weights = [
      for (final w in remaining) ((w.score * 1000).round().clamp(1, 1000)),
    ];
    final i = rng.weightedIndex(weights);
    final w = remaining.removeAt(i);
    final overlaps = picked.any((p) => !(w.end < p.start || w.start > p.end));
    if (!overlaps) picked.add(w);
  }
  return picked;
}

String formOf(Verse verse, MaskableWord w) =>
    verse.text.substring(w.start, w.end + 1);

List<PassageSegment> buildBlankPassage(String text, List<MaskableWord> blanks) {
  final segments = <PassageSegment>[];
  var cursor = 0;
  for (var i = 0; i < blanks.length; i++) {
    final w = blanks[i];
    if (w.start > cursor) {
      segments.add(PassageSegment.text(text.substring(cursor, w.start)));
    }
    segments.add(PassageSegment.blank(i));
    cursor = w.end + 1;
  }
  if (cursor < text.length) {
    segments.add(PassageSegment.text(text.substring(cursor)));
  }
  return segments;
}
