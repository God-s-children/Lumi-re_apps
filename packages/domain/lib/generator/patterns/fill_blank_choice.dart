/// Patron TROU_CHOIX (LUM-043).
library;

import '../../model/corpus.dart';
import '../../model/question.dart';
import '../../model/tier_b.dart';
import '../../text/normaliser.dart';
import '../edit_distance.dart';
import '../generator_version.dart';
import '../grid.dart';
import '../prng.dart';

/// Mot masquable d'un autre verset, pour les distracteurs (GEN-06).
class DistractorCandidate {
  const DistractorCandidate({
    required this.verseId,
    required this.chapter,
    required this.ordinal,
    required this.form,
    required this.category,
  });

  final String verseId;
  final int chapter;

  /// Rang du verset dans le livre (ordre canonique), pour ±5 versets.
  final int ordinal;
  final String form;
  final MaskableCategory category;

  String get normalized => normaliser(form);
}

/// Génère une question [PatternId.fillBlankChoice], ou `null` si le verset
/// n'a pas assez de mots masquables / distracteurs.
Question? generateFillBlankChoice({
  required Verse verse,
  required VerseAnnotation annotation,
  required Book book,
  required int gridRow,
  required int seed,
  required String corpusVersion,
  required List<DistractorCandidate> bookCandidates,
  List<String> contextVerseIds = const [],
  List<Pericope> pericopes = const [],
}) {
  if (!annotation.eligible || annotation.maskableWords.isEmpty) return null;
  final settings = gridRowSettings(gridRow);
  final rng = Prng(seed);

  final words = [
    for (final w in annotation.maskableWords)
      if (_formOf(verse, w).trim().isNotEmpty) w,
  ];
  if (words.isEmpty) return null;

  final blankCount = _blankCount(settings, words.length, rng);
  final blanks = _pickBlanks(words, blankCount, rng);
  if (blanks.length < settings.minBlanks) return null;
  blanks.sort((a, b) => a.start.compareTo(b.start));

  final correctParts = [for (final w in blanks) _formOf(verse, w)];
  final forbidden = {
    for (final p in correctParts) ...[p, normaliser(p)],
  };

  final choices = _buildChoices(
    blanks: blanks,
    correctParts: correctParts,
    forbidden: forbidden,
    verse: verse,
    settings: settings,
    bookCandidates: bookCandidates,
    pericopes: pericopes,
    rng: rng,
  );
  if (choices == null) return null;

  final passage = _buildPassage(verse.text, blanks);
  final answerKey = AnswerKey.choice(
    choices: choices.choices,
    correctIndex: choices.correctIndex,
  );
  const prompt = 'Complétez le verset.';
  final fingerprint = questionFingerprint(
    generatorVersion: generatorVersion,
    patternId: PatternId.fillBlankChoice,
    supportVerseIds: [verse.id],
    prompt: prompt,
    passage: passage,
    answerKey: answerKey,
  );

  return Question(
    fingerprint: fingerprint,
    patternId: PatternId.fillBlankChoice,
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

int _blankCount(GridRowSettings settings, int available, Prng rng) {
  final max = settings.maxBlanks < available ? settings.maxBlanks : available;
  final min = settings.minBlanks < max ? settings.minBlanks : max;
  if (min >= max) return max;
  return min + rng.nextInt(max - min + 1);
}

List<MaskableWord> _pickBlanks(List<MaskableWord> words, int count, Prng rng) {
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

String _formOf(Verse verse, MaskableWord w) =>
    verse.text.substring(w.start, w.end + 1);

List<PassageSegment> _buildPassage(String text, List<MaskableWord> blanks) {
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

class _ChoiceSet {
  _ChoiceSet(this.choices, this.correctIndex);
  final List<Choice> choices;
  final int correctIndex;
}

_ChoiceSet? _buildChoices({
  required List<MaskableWord> blanks,
  required List<String> correctParts,
  required Set<String> forbidden,
  required Verse verse,
  required GridRowSettings settings,
  required List<DistractorCandidate> bookCandidates,
  required List<Pericope> pericopes,
  required Prng rng,
}) {
  final need = settings.choiceCount - 1;
  if (need < 1) return null;

  final perBlank = <List<String>>[];
  for (var i = 0; i < blanks.length; i++) {
    final pool = _distractorsFor(
      blank: blanks[i],
      correct: correctParts[i],
      verse: verse,
      proximity: settings.proximity,
      bookCandidates: bookCandidates,
      pericopes: pericopes,
      forbidden: forbidden,
    );
    if (pool.isEmpty) return null;
    final shuffled = rng.shuffle(pool);
    perBlank.add(shuffled);
  }

  final wrong = <List<String>>[];
  final seen = {normaliser(correctParts.join(' … '))};
  var guard = 0;
  while (wrong.length < need && guard < 200) {
    guard++;
    final parts = <String>[
      for (var i = 0; i < blanks.length; i++)
        perBlank[i][rng.nextInt(perBlank[i].length)],
    ];
    // Au moins un trou différent de la bonne réponse.
    if (_sameParts(parts, correctParts)) continue;
    final key = normaliser(parts.join(' … '));
    if (seen.contains(key)) continue;
    // Homonyme d'affichage (GEN-06) : déjà évité via forbidden / pool.
    seen.add(key);
    wrong.add(parts);
  }
  if (wrong.length < need) {
    // Relâchement : compléter avec d'autres formes du pool élargi.
    final loose = _loosePool(bookCandidates, blanks.first.category, forbidden);
    if (loose.isEmpty) return null;
    while (wrong.length < need) {
      final parts = [
        for (var i = 0; i < blanks.length; i++)
          loose[rng.nextInt(loose.length)],
      ];
      if (_sameParts(parts, correctParts)) continue;
      final key = normaliser(parts.join(' … '));
      if (seen.contains(key)) {
        if (guard++ > 400) return null;
        continue;
      }
      seen.add(key);
      wrong.add(parts);
    }
  }

  final all = [
    Choice(parts: correctParts),
    for (final p in wrong) Choice(parts: p),
  ];
  final order = rng.shuffle([for (var i = 0; i < all.length; i++) i]);
  final shuffled = [for (final i in order) all[i]];
  final correctIndex = order.indexOf(0);
  return _ChoiceSet(shuffled, correctIndex);
}

bool _sameParts(List<String> a, List<String> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

List<String> _distractorsFor({
  required MaskableWord blank,
  required String correct,
  required Verse verse,
  required DistractorProximity proximity,
  required List<DistractorCandidate> bookCandidates,
  required List<Pericope> pericopes,
  required Set<String> forbidden,
}) {
  final category = blank.category;
  final verseOrd = _ordinalOf(verse.id, bookCandidates) ?? 0;
  final levels = [
    proximity,
    // Relâchement progressif si le livre est trop petit (section 4.3).
    ...DistractorProximity.values.where((p) => p.index < proximity.index),
  ];

  for (final level in levels) {
    final out = <String>[];
    final seen = <String>{};
    for (final c in bookCandidates) {
      if (c.category != category) continue;
      if (c.verseId == verse.id && c.form == correct) continue;
      if (forbidden.contains(c.form) || forbidden.contains(c.normalized)) {
        continue;
      }
      if (!_matchesProximity(
        level: level,
        candidate: c,
        verse: verse,
        verseOrdinal: verseOrd,
        correct: correct,
        pericopes: pericopes,
      )) {
        continue;
      }
      final key = normaliser(c.form);
      if (!seen.add(key)) continue;
      out.add(c.form);
    }
    if (out.isNotEmpty) return out;
  }
  return const [];
}

List<String> _loosePool(
  List<DistractorCandidate> bookCandidates,
  MaskableCategory category,
  Set<String> forbidden,
) {
  final seen = <String>{};
  final out = <String>[];
  for (final c in bookCandidates) {
    if (c.category != category) continue;
    if (forbidden.contains(c.form) || forbidden.contains(c.normalized)) {
      continue;
    }
    if (seen.add(normaliser(c.form))) out.add(c.form);
  }
  return out;
}

bool _matchesProximity({
  required DistractorProximity level,
  required DistractorCandidate candidate,
  required Verse verse,
  required int verseOrdinal,
  required String correct,
  required List<Pericope> pericopes,
}) {
  switch (level) {
    case DistractorProximity.distant:
      return true;
    case DistractorProximity.medium:
      return (candidate.chapter - verse.chapter).abs() <= 3;
    case DistractorProximity.close:
      return candidate.chapter == verse.chapter;
    case DistractorProximity.neighbor:
      return _samePericopeOrNear(
        candidate,
        verse,
        verseOrdinal,
        pericopes,
        near: 5,
      );
    case DistractorProximity.veryClose:
      if (!_samePericopeOrNear(
        candidate,
        verse,
        verseOrdinal,
        pericopes,
        near: 5,
      )) {
        return false;
      }
      final sameInitial =
          correct.isNotEmpty &&
          candidate.form.isNotEmpty &&
          correct[0].toLowerCase() == candidate.form[0].toLowerCase();
      return sameInitial ||
          editDistance(normaliser(correct), candidate.normalized, limit: 3) <=
              3;
  }
}

bool _samePericopeOrNear(
  DistractorCandidate candidate,
  Verse verse,
  int verseOrdinal,
  List<Pericope> pericopes, {
  required int near,
}) {
  if ((candidate.ordinal - verseOrdinal).abs() <= near) return true;
  for (final p in pericopes) {
    if (_inPericope(verse.id, p) && _inPericope(candidate.verseId, p)) {
      return true;
    }
  }
  return false;
}

bool _inPericope(String verseId, Pericope p) {
  final v = _parseRef(verseId);
  final a = _parseRef(p.firstVerseId);
  final b = _parseRef(p.lastVerseId);
  if (v == null || a == null || b == null) return false;
  if (v.$1 != a.$1) return false; // livre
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

int? _ordinalOf(String verseId, List<DistractorCandidate> pool) {
  for (final c in pool) {
    if (c.verseId == verseId) return c.ordinal;
  }
  return null;
}
