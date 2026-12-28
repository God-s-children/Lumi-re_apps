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
import '../verse_ref.dart';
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

  // Qualité : uniquement des noms propres bibliques (jamais un verbe /
  // adjectif / nom commun devinable par le français).
  final words = [
    for (final w in knowledgeWords(
      verse,
      annotation,
      contextTexts: contextTexts,
    ))
      if (w.category == MaskableCategory.properName) w,
  ];
  if (words.isEmpty) return null;

  final blankCount = blankCountFor(settings, words.length, rng);
  final blanks = pickBlanks(words, blankCount, rng);
  if (blanks.length < settings.minBlanks) return null;
  blanks.sort((a, b) => a.start.compareTo(b.start));

  final correctParts = [for (final w in blanks) formOf(verse, w)];
  final forbidden = {
    for (final p in correctParts) ...[p, normaliser(p)],
  };

  // Distracteurs : noms propres seulement (même catégorie forcée).
  final properCandidates = [
    for (final c in bookCandidates)
      if (c.category == MaskableCategory.properName) c,
  ];
  if (properCandidates.isEmpty) return null;

  final choices = _buildChoices(
    blanks: blanks,
    correctParts: correctParts,
    forbidden: forbidden,
    verse: verse,
    settings: settings,
    bookCandidates: properCandidates,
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

  final lefts = [
    for (final b in blanks) leftWordBefore(verse.text, b.start),
  ];
  final nombres = [
    for (final b in blanks) b.category == MaskableCategory.number,
  ];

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
      // Multi-trous : jamais de leurre non accordé (sinon triplets absurdes).
      requireAgreement: blanks.length > 1,
    );
    if (pool.isEmpty) return null;
    perBlank.add(rng.shuffle(pool));
  }

  final wrong = <List<String>>[];
  final seen = {normaliser(correctParts.join(' … '))};
  var guard = 0;

  // D'abord : combinaisons tirées d'un même verset (co-occurrence).
  if (blanks.length > 1) {
    final fromSameVerse = _coherentFromSameVerse(
      blanks: blanks,
      correctParts: correctParts,
      lefts: lefts,
      nombres: nombres,
      forbidden: forbidden,
      bookCandidates: bookCandidates,
      need: need,
      rng: rng,
    );
    for (final parts in fromSameVerse) {
      final key = normaliser(parts.join(' … '));
      if (!seen.add(key)) continue;
      wrong.add(parts);
      if (wrong.length >= need) break;
    }
  }

  // Multi-trous : chaque leurre doit s'accorder avec sa gauche. Sur un
  // seul trou, le pool de `_distractorsFor` a déjà priorisé l'accord et
  // n'inclut des non-accordés que si le livre est trop petit (#229).
  final enforceAgreement = blanks.length > 1;
  while (wrong.length < need && guard < 400) {
    guard++;
    final parts = <String>[
      for (var i = 0; i < blanks.length; i++)
        perBlank[i][rng.nextInt(perBlank[i].length)],
    ];
    if (_sameParts(parts, correctParts)) continue;
    if (_repeatsWord(parts, correctParts)) continue;
    if (enforceAgreement &&
        !_partsAccordent(parts, lefts, correctParts, nombres)) {
      continue;
    }
    final key = normaliser(parts.join(' … '));
    if (seen.contains(key)) continue;
    seen.add(key);
    wrong.add(parts);
  }

  if (wrong.length < need) {
    // Relâchement : multi-trous restent accordés ; un trou peut élargir.
    final loose = [
      for (var i = 0; i < blanks.length; i++)
        _loosePool(
          bookCandidates,
          blanks[i].category,
          forbidden,
          left: lefts[i],
          correct: correctParts[i],
          need: need,
          requireAgreement: enforceAgreement,
        ),
    ];
    if (loose.any((p) => p.isEmpty)) return null;
    while (wrong.length < need && guard < 800) {
      guard++;
      final parts = [
        for (var i = 0; i < blanks.length; i++)
          loose[i][rng.nextInt(loose[i].length)],
      ];
      if (_sameParts(parts, correctParts)) continue;
      if (_repeatsWord(parts, correctParts)) continue;
      if (enforceAgreement &&
          !_partsAccordent(parts, lefts, correctParts, nombres)) {
        continue;
      }
      final key = normaliser(parts.join(' … '));
      if (!seen.add(key)) continue;
      wrong.add(parts);
    }
  }
  if (wrong.length < need) return null;

  final all = [
    Choice(parts: correctParts),
    for (final p in wrong) Choice(parts: p),
  ];
  final order = rng.shuffle([for (var i = 0; i < all.length; i++) i]);
  final shuffled = [for (final i in order) all[i]];
  final correctIndex = order.indexOf(0);
  return _ChoiceSet(shuffled, correctIndex);
}

/// Vrai si chaque leurre s'accorde avec le mot à gauche de son trou.
bool _partsAccordent(
  List<String> parts,
  List<String> lefts,
  List<String> correctParts,
  List<bool> nombres,
) {
  for (var i = 0; i < parts.length; i++) {
    if (!accordeAvecGauche(
      lefts[i],
      normaliser(parts[i]),
      normaliser(correctParts[i]),
      nombre: nombres[i],
    )) {
      return false;
    }
  }
  return true;
}

/// Leurres multi-trous pris dans un même autre verset (phrase cohérente).
List<List<String>> _coherentFromSameVerse({
  required List<MaskableWord> blanks,
  required List<String> correctParts,
  required List<String> lefts,
  required List<bool> nombres,
  required Set<String> forbidden,
  required List<DistractorCandidate> bookCandidates,
  required int need,
  required Prng rng,
}) {
  final byVerse = <String, List<DistractorCandidate>>{};
  for (final c in bookCandidates) {
    if (c.exclu) continue;
    if (forbidden.contains(c.form) || forbidden.contains(c.normalized)) {
      continue;
    }
    (byVerse[c.verseId] ??= []).add(c);
  }

  final out = <List<String>>[];
  final seen = <String>{};
  final verseIds = rng.shuffle(byVerse.keys.toList());
  for (final verseId in verseIds) {
    if (out.length >= need) break;
    final cands = byVerse[verseId]!;
    final parts = <String>[];
    var ok = true;
    for (var i = 0; i < blanks.length; i++) {
      final blank = blanks[i];
      final correctNorm = normaliser(correctParts[i]);
      final match = cands.where(
        (c) =>
            c.category == blank.category &&
            c.normalized != correctNorm &&
            accordeAvecGauche(
              lefts[i],
              c.normalized,
              correctNorm,
              nombre: nombres[i],
            ),
      );
      if (match.isEmpty) {
        ok = false;
        break;
      }
      parts.add(match.first.form);
    }
    if (!ok || _sameParts(parts, correctParts)) continue;
    if (_repeatsWord(parts, correctParts)) continue;
    final key = normaliser(parts.join(' … '));
    if (!seen.add(key)) continue;
    out.add(parts);
  }
  return out;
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
  bool requireAgreement = false,
}) {
  final category = blank.category;
  final verseOrd = _ordinalOf(verse.id, bookCandidates) ?? 0;
  final left = leftWordBefore(verse.text, blank.start);
  final correctNorm = normaliser(correct);
  final nombre = category == MaskableCategory.number;
  final kinds = _kindsAt(bookCandidates, verse.id, correct);
  final samePericope = SamePericope(verse.id, pericopes);
  final levels = [
    proximity,
    // Relâchement progressif si le livre est trop petit (section 4.3).
    ...DistractorProximity.values.where((p) => p.index < proximity.index),
  ];

  // #229 / phase 1 : on ne retient un leurre « non accordé » que s'il n'existe
  // aucun candidat compatible à aucun niveau de proximité.
  List<String>? bestCompatible;
  List<String>? looseSameCategory;
  for (final level in levels) {
    final sameLeft = <String>[];
    final compatible = <String>[];
    final sameCategory = <String>[];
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
        correctNorm: correctNorm,
        samePericope: samePericope,
      )) {
        continue;
      }
      if (!seen.add(c.normalized)) continue;
      sameCategory.add(c.form);
      if (accordeAvecGauche(left, c.normalized, correctNorm, nombre: nombre)) {
        compatible.add(c.form);
        if (left.isNotEmpty && c.leftWord == left) sameLeft.add(c.form);
      }
    }
    if (sameLeft.length >= need) return sameLeft;
    if (compatible.length >= need) return compatible;
    if (compatible.isNotEmpty) bestCompatible ??= compatible;
    if (sameCategory.isNotEmpty) looseSameCategory ??= sameCategory;
  }

  final accordes = _accordes(
    bookCandidates,
    category,
    forbidden,
    left: left,
    correct: correct,
    need: need,
  );
  final merged = <String>{
    ...?bestCompatible,
    ...?accordes,
  }.toList();
  if (merged.length >= need) return merged;
  if ((bestCompatible?.length ?? 0) >= need) return bestCompatible!;
  if ((accordes?.length ?? 0) >= need) return accordes!;
  if (requireAgreement) {
    // Multi-trous : plutôt échouer que proposer un leurre non accordé.
    return merged;
  }
  // Livre trop petit / pool maigre : même catégorie, même sans accord.
  if ((looseSameCategory?.length ?? 0) >= need) return looseSameCategory!;
  return merged.isNotEmpty ? merged : (looseSameCategory ?? const []);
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
  bool requireAgreement = false,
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
  if (requireAgreement) return const [];
  // Livre trop petit : même catégorie, sans exiger l'accord.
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
  required String correctNorm,
  required SamePericope samePericope,
}) {
  switch (level) {
    case DistractorProximity.distant:
      return true;
    case DistractorProximity.medium:
      return (candidate.chapter - verse.chapter).abs() <= 3;
    case DistractorProximity.close:
      return candidate.chapter == verse.chapter;
    case DistractorProximity.neighbor:
      return _samePericopeOrNear(candidate, verseOrdinal, samePericope);
    case DistractorProximity.veryClose:
      if (!_samePericopeOrNear(candidate, verseOrdinal, samePericope)) {
        return false;
      }
      final sameInitial =
          correct.isNotEmpty &&
          candidate.form.isNotEmpty &&
          correct[0].toLowerCase() == candidate.form[0].toLowerCase();
      return sameInitial ||
          editDistance(correctNorm, candidate.normalized, limit: 3) <= 3;
  }
}

bool _samePericopeOrNear(
  DistractorCandidate candidate,
  int verseOrdinal,
  SamePericope samePericope,
) =>
    (candidate.ordinal - verseOrdinal).abs() <= 5 ||
    samePericope.contains(candidate.verseId);

int? _ordinalOf(String verseId, List<DistractorCandidate> pool) {
  for (final c in pool) {
    if (c.verseId == verseId) return c.ordinal;
  }
  return null;
}
