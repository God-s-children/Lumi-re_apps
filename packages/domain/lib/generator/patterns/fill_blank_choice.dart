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
import 'fill_blank_shared.dart';

/// Mot masquable d'un autre verset, pour les distracteurs (GEN-06).
class DistractorCandidate {
  DistractorCandidate({
    required this.verseId,
    required this.chapter,
    required this.ordinal,
    required this.form,
    required this.category,
    this.leftWord = '',
    this.kinds = const {},
  });

  final String verseId;
  final int chapter;

  /// Rang du verset dans le livre (ordre canonique), pour ±5 versets.
  final int ordinal;
  final String form;
  final MaskableCategory category;

  /// Mot à gauche de cette occurrence, voir [leftWordBefore] (#229).
  final String leftWord;

  /// Types précis, voir [kindsOf] (D26) ; vide : la catégorie suffit.
  final Set<String> kinds;

  /// Calculés une seule fois : tout le livre est relu à chaque trou.
  late final String normalized = normaliser(form);
  late final bool exclu = estNormaliseExclue(normalized);
}

/// Types précis d'un mot (D26) : `personne`, `lieu`, `peuple`… pour un nom
/// propre, d'après le lexique [types] (forme normalisée → types) ; `rang` ou
/// `quantite` pour un nombre. Un leurre a un type commun avec la réponse.
Set<String> kindsOf(
  String normalized,
  MaskableCategory category,
  Map<String, Set<String>> types,
) => switch (category) {
  MaskableCategory.properName => types[normalized] ?? const {},
  MaskableCategory.number => {
    normalized.endsWith('ieme') ? 'rang' : 'quantite',
  },
  _ => const {},
};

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
  List<String> contextTexts = const [],
  List<Pericope> pericopes = const [],
}) {
  if (!annotation.eligible || annotation.maskableWords.isEmpty) return null;
  final settings = gridRowSettings(gridRow);
  final rng = Prng(seed);

  final words = knowledgeWords(verse, annotation, contextTexts: contextTexts);
  if (words.isEmpty) return null;

  final blankCount = blankCountFor(settings, words.length, rng);
  final blanks = pickBlanks(words, blankCount, rng);
  if (blanks.length < settings.minBlanks) return null;
  blanks.sort((a, b) => a.start.compareTo(b.start));

  final correctParts = [for (final w in blanks) formOf(verse, w)];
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

  final passage = buildBlankPassage(verse.text, blanks);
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
      need: need,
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
    if (_repeatsWord(parts, correctParts)) continue;
    final key = normaliser(parts.join(' … '));
    if (seen.contains(key)) continue;
    // Homonyme d'affichage (GEN-06) : déjà évité via forbidden / pool.
    seen.add(key);
    wrong.add(parts);
  }
  if (wrong.length < need) {
    // Relâchement : compléter avec d'autres formes du pool élargi.
    final loose = [
      for (var i = 0; i < blanks.length; i++)
        _loosePool(
          bookCandidates,
          blanks[i].category,
          forbidden,
          left: leftWordBefore(verse.text, blanks[i].start),
          correct: correctParts[i],
          need: need,
        ),
    ];
    if (loose.any((p) => p.isEmpty)) return null;
    while (wrong.length < need) {
      final parts = [
        for (var i = 0; i < blanks.length; i++)
          loose[i][rng.nextInt(loose[i].length)],
      ];
      if (_sameParts(parts, correctParts)) continue;
      if (_repeatsWord(parts, correctParts) && guard++ < 400) continue;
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

/// Un leurre à plusieurs trous ne répète pas un mot (#229), sauf si la
/// bonne réponse le fait aussi.
bool _repeatsWord(List<String> parts, List<String> correct) {
  if (parts.length < 2) return false;
  final distinct = {for (final p in parts) normaliser(p)};
  final distinctCorrect = {for (final p in correct) normaliser(p)};
  return distinct.length < parts.length &&
      distinctCorrect.length == correct.length;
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
  int need = 1,
}) {
  final category = blank.category;
  final verseOrd = _ordinalOf(verse.id, bookCandidates) ?? 0;
  final left = leftWordBefore(verse.text, blank.start);
  final correctNorm = normaliser(correct);
  final nombre = category == MaskableCategory.number;
  final kinds = _kindsAt(bookCandidates, verse.id, correct);
  final levels = [
    proximity,
    // Relâchement progressif si le livre est trop petit (section 4.3).
    ...DistractorProximity.values.where((p) => p.index < proximity.index),
  ];

  // #229 : à chaque niveau de proximité, on préfère les leurres vus après
  // le même mot à gauche, puis ceux qui s'accordent avec lui (élision,
  // pluriel), puis des mots accordés d'une autre catégorie. Faute de mieux
  // seulement, n'importe quel leurre du niveau.
  List<String>? loose;
  for (final level in levels) {
    final out = <String>[];
    final sameLeft = <String>[];
    final compatible = <String>[];
    final seen = <String>{};
    for (final c in bookCandidates) {
      if (c.category != category || !_sameKind(c, kinds)) continue;
      if (c.verseId == verse.id && c.form == correct) continue;
      if (forbidden.contains(c.form) || forbidden.contains(c.normalized)) {
        continue;
      }
      if (c.exclu) continue;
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
      if (!seen.add(c.normalized)) continue;
      out.add(c.form);
      if (accordeAvecGauche(left, c.normalized, correctNorm, nombre: nombre)) {
        compatible.add(c.form);
        if (left.isNotEmpty && c.leftWord == left) sameLeft.add(c.form);
      }
    }
    if (sameLeft.length >= need) return sameLeft;
    if (compatible.length >= need) return compatible;
    if (out.isNotEmpty) loose ??= out;
  }
  if (loose == null) return const [];
  return _accordes(
        bookCandidates,
        category,
        forbidden,
        left: left,
        correct: correct,
        need: need,
      ) ??
      loose;
}

/// Leurres du livre accordés avec le mot à gauche, complétés par d'autres
/// catégories si la bonne en a trop peu (#229) ; `null` s'il en manque.
///
/// Après « l’ », les titres divins n'offrent que « Éternel » et « Esprit » :
/// sans ce complément, « Dieu » ou « Seigneur » trahiraient la réponse. On
/// complète d'abord avec des mots de même casse initiale, sinon la majuscule
/// trahirait la réponse à son tour, et de préférence vus après le même mot à
/// gauche.
List<String>? _accordes(
  List<DistractorCandidate> bookCandidates,
  MaskableCategory category,
  Set<String> forbidden, {
  required String left,
  required String correct,
  required int need,
}) {
  final correctNorm = normaliser(correct);
  final nombre = category == MaskableCategory.number;
  final majuscule = _commenceParMajuscule(correct);
  final memeCategorie = <String, String>{};
  final memeCasseEtGauche = <String, String>{};
  final memeCasse = <String, String>{};
  final autres = <String, String>{};
  for (final c in bookCandidates) {
    if (c.exclu || forbidden.contains(c.normalized)) continue;
    if (!accordeAvecGauche(left, c.normalized, correctNorm, nombre: nombre)) {
      continue;
    }
    if (c.category == category) {
      memeCategorie.putIfAbsent(c.normalized, () => c.form);
      continue;
    }
    // Un nombre se repère parmi des noms, et un nom parmi des nombres.
    if (nombre || c.category == MaskableCategory.number) continue;
    autres.putIfAbsent(c.normalized, () => c.form);
    if (_commenceParMajuscule(c.form) != majuscule) continue;
    memeCasse.putIfAbsent(c.normalized, () => c.form);
    if (left.isNotEmpty && c.leftWord == left) {
      memeCasseEtGauche.putIfAbsent(c.normalized, () => c.form);
    }
  }
  if (memeCategorie.length >= need) return [...memeCategorie.values];
  for (final complement in [memeCasseEtGauche, memeCasse, autres]) {
    final tous = {...complement, ...memeCategorie};
    if (tous.length >= need) return [...tous.values];
  }
  return null;
}

/// Types précis de la réponse, lus sur sa propre entrée du livre.
Set<String> _kindsAt(
  List<DistractorCandidate> candidates,
  String verseId,
  String form,
) {
  for (final c in candidates) {
    if (c.verseId == verseId && c.form == form) return c.kinds;
  }
  return const {};
}

bool _sameKind(DistractorCandidate c, Set<String> kinds) =>
    kinds.isEmpty || c.kinds.any(kinds.contains);

bool _commenceParMajuscule(String form) =>
    form.isNotEmpty && form[0] != form[0].toLowerCase();

List<String> _loosePool(
  List<DistractorCandidate> bookCandidates,
  MaskableCategory category,
  Set<String> forbidden, {
  required String left,
  required String correct,
  required int need,
}) {
  final accordes = _accordes(
    bookCandidates,
    category,
    forbidden,
    left: left,
    correct: correct,
    need: need,
  );
  if (accordes != null) return accordes;
  final seen = <String>{};
  final out = <String>[];
  for (final c in bookCandidates) {
    if (c.category != category) continue;
    if (forbidden.contains(c.form) || forbidden.contains(c.normalized)) {
      continue;
    }
    if (c.exclu) continue;
    if (seen.add(c.normalized)) out.add(c.form);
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
