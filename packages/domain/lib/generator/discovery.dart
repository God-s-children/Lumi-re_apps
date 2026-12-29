/// Séries de découverte et de révision (LUM-050, LUM-051, GEN-04 à GEN-09).
library;

import '../config/parametres.dart';
import '../model/corpus.dart';
import '../model/projections.dart';
import '../model/question.dart';
import '../model/question_checks.dart';
import '../model/series.dart';
import '../model/tier_b.dart';
import '../ports/corpus_repository.dart';
import '../ports/series_generator.dart';
import '../question_bank/prepared_question.dart';
import 'distractor_pool.dart';
import 'generator_version.dart';
import 'grid.dart';
import 'patterns/patterns.dart';
import 'prng.dart';
import 'seed.dart';
import 'verse_choices.dart';
import 'verse_ref.dart';

/// Vrai générateur de séries (découverte + révision).
class DiscoverySeriesGenerator implements SeriesGenerator {
  DiscoverySeriesGenerator(this.corpus, {this.pause});

  final CorpusRepository corpus;

  /// Appelée entre deux questions, si elle est donnée (LUM-093, CLI-04).
  ///
  /// Sur le Web, où il n'y a pas d'isolat, l'application s'en sert pour
  /// rendre la main au navigateur (`Future.delayed(Duration.zero)`) : la
  /// construction d'une série ne bloque pas l'affichage plus longtemps que
  /// celle d'une question. Elle ne change rien à la série construite.
  final Future<void> Function()? pause;

  /// Livres gardés en mémoire, du plus ancien au plus récent (LUM-053). Le
  /// serveur garde le même générateur d'une partie à l'autre : sans cela,
  /// chaque série relirait tout le livre dans la base.
  final Map<String, Future<_BookData>> _books = {};
  static const int _maxBooks = 3;

  /// Cache par livre : évite un SELECT à chaque série quand la banque
  /// est absente ou trop courte (corpus embarqué sans `prepared_questions`).
  final Map<String, Future<List<PreparedQuestion>>> _preparedByBook = {};

  Future<_BookData> _bookData(Book book) async {
    final known = _books.remove(book.id);
    final data = known ?? _BookData.load(corpus, book);
    _books[book.id] = data;
    if (_books.length > _maxBooks) _books.remove(_books.keys.first);
    try {
      return await data;
    } on Object {
      // Un échec de lecture n'est pas gardé : le prochain appel relit.
      if (identical(_books[book.id], data)) _books.remove(book.id)?.ignore();
      rethrow;
    }
  }

  @override
  String get version => generatorVersion;

  @override
  Future<Series?> buildSeries(SeriesRequest request) => switch (request.kind) {
    SeriesKind.discovery => _buildDiscovery(request),
    SeriesKind.review => _buildReview(request),
  };

  Future<Series?> _buildDiscovery(SeriesRequest request) async {
    final book = await corpus.book(request.bookId);
    if (book == null) return null;

    final allocations = await corpus.levelAllocations(request.bookId);
    LevelAllocation? allocation;
    for (final a in allocations) {
      if (a.level == request.level) {
        allocation = a;
        break;
      }
    }
    if (allocation == null || allocation.verseCount == 0) return null;
    final gridRow = allocation.gridRow;
    final targetLen = seriesLengthForRow(gridRow);
    final seed = seriesSeed(
      profileId: request.profileId,
      bookId: request.bookId,
      level: request.level,
      kind: request.kind,
      index: request.index,
    );

    // Banque préparée : prioritaire dès qu'elle couvre le livre (indépendant
    // du pool de versets non vus — la banque a ses propres supports).
    final bankSeries = await _buildFromPreparedBank(
      request: request,
      book: book,
      gridRow: gridRow,
      length: targetLen,
      seed: seed,
    );
    if (bankSeries != null) return bankSeries;
    // Un livre couvert par la banque ne retombe pas sur le générateur
    // classique : s'il ne reste plus assez de versets non vus, le niveau
    // est épuisé.
    if ((await _preparedPool(request.bookId)).isNotEmpty) return null;

    final levelAnns = await corpus.levelAnnotations(
      request.bookId,
      request.level,
    );
    final seen = request.seenVerseIds.toSet();
    final allUnseen = [
      for (final a in levelAnns)
        if (!seen.contains(a.verseId)) a,
    ];
    // Grands livres : privilégier les versets marquants (notoriété). Les
    // petits pools gardent tous les candidats pour ne pas épuiser le niveau.
    final filteredUnseen = allUnseen.length >= quizNotorietyFilterMinCandidates
        ? [
            for (final a in allUnseen)
              if (a.notoriety >= quizMinNotoriety) a,
          ]
        : allUnseen;
    final candidateAnns =
        filteredUnseen.length >=
            (book.levelCount <= 1
                ? seriesMinLengthSingleLevel
                : seriesMinLength)
        ? filteredUnseen
        : allUnseen;
    final candidateIds = [for (final a in candidateAnns) a.verseId];

    final minLen = book.levelCount <= 1
        ? seriesMinLengthSingleLevel
        : seriesMinLength;
    // NiveauEpuise (GEN-04).
    if (candidateIds.length < minLen) return null;

    final length = candidateIds.length < targetLen
        ? candidateIds.length
        : targetLen;
    if (length < minLen) return null;

    final shuffledIds = Prng(seed).shuffle(candidateIds);

    final data = await _bookData(book);
    final ctx = _GenCtx(
      data: data,
      gridRow: gridRow,
      annotations: {for (final a in levelAnns) a.verseId: a},
    );

    final remaining = shuffledIds.toSet();
    final questions = <Question>[];
    var fillCount = 0;
    var chapterCount = 0;
    var jesusWhoCount = 0;
    final maxFills = maxFillBlanksPerSeries(length);

    for (var i = 0; i < length; i++) {
      if (i > 0) await pause?.call();
      final qSeed = questionSeed(seed, i);

      var baseWeights = patternWeightsForRow(gridRow);
      if (fillCount >= maxFills) {
        baseWeights = {
          for (final e in baseWeights.entries)
            if (!e.key.hasBlanks) e.key: e.value,
        };
      }
      if (chapterCount >= maxChapterQuestionsPerSeries) {
        baseWeights = {
          for (final e in baseWeights.entries)
            if (e.key != PatternId.chapter) e.key: e.value,
        };
      }
      ctx.jesusAnswered = jesusWhoCount >= maxJesusWhoPerSeries;

      final available = _availablePatterns(
        weights: baseWeights,
        remaining: remaining.toList(),
        ctx: ctx,
      );
      if (available.isEmpty) break;

      final preferred = _pickWeighted(Prng(qSeed), available);
      final tryOrder = [
        preferred,
        for (final p in available.keys)
          if (p != preferred) p,
      ];

      Question? q;
      for (final pattern in tryOrder) {
        q = _tryGenerate(
          pattern: pattern,
          remaining: remaining,
          qSeed: qSeed,
          ctx: ctx,
        );
        if (q != null) break;
      }
      if (q == null) break;

      for (final id in q.supportVerseIds) {
        remaining.remove(id);
      }
      if (_answersJesus(q, ctx)) jesusWhoCount++;
      if (q.patternId.hasBlanks) fillCount++;
      if (q.patternId == PatternId.chapter) chapterCount++;
      questions.add(q);
    }

    if (questions.length < minLen) return null;

    return Series(
      id: request.seriesId,
      bookId: request.bookId,
      level: request.level,
      kind: SeriesKind.discovery,
      index: request.index,
      seed: seed,
      questions: questions,
    );
  }

  Future<List<PreparedQuestion>> _preparedPool(String bookId) =>
      _preparedByBook[bookId] ??= corpus.preparedQuestions(bookId);

  /// Série tirée de `prepared_questions` si le livre en a assez.
  Future<Series?> _buildFromPreparedBank({
    required SeriesRequest request,
    required Book book,
    required int gridRow,
    required int length,
    required int seed,
  }) async {
    final pool = await _preparedPool(request.bookId);
    if (pool.isEmpty) return null;
    // Comme le générateur classique : un verset déjà vu ne revient pas.
    final seen = request.seenVerseIds.toSet();
    final unseen = [
      for (final q in pool)
        if (!seen.contains(q.supportVerseId)) q,
    ];
    if (unseen.length < length) return null;
    // On tire large : une entrée invalide (verset absent, payload
    // incomplet) est sautée, sans abandonner toute la série.
    final candidates = pickPreparedForSeries(
      pool: unseen,
      level: request.level,
      length: unseen.length,
      seed: seed,
    );
    if (candidates.length < length) return null;

    final corpusVersion = (await corpus.manifest()).corpusVersion;
    final questions = <Question>[];
    var slot = 0;
    for (final p in candidates) {
      if (questions.length >= length) break;
      final verse = await corpus.verse(p.supportVerseId);
      final q = preparedToQuestion(
        prepared: p,
        gridRow: gridRow,
        seed: questionSeed(seed, slot),
        corpusVersion: corpusVersion,
        passageVerse: verse,
      );
      slot++;
      if (q == null) continue;
      // La vérité des références est validée hors ligne (validate_bank.py) ;
      // le fixture de test n'a pas tous les versets du livre.
      if (questionProblems(q).isNotEmpty) continue;
      questions.add(q);
      if (questions.length < length) await pause?.call();
    }
    if (questions.length < length) return null;
    return Series(
      id: request.seriesId,
      bookId: request.bookId,
      level: request.level,
      kind: SeriesKind.discovery,
      index: request.index,
      seed: seed,
      questions: questions,
    );
  }

  /// Séries de révision (GEN-09).
  Future<Series?> _buildReview(SeriesRequest request) async {
    final book = await corpus.book(request.bookId);
    if (book == null) return null;

    final due = [
      for (final item in request.dueItems)
        if (item.bookId == request.bookId) item,
    ];
    if (due.length < reviewMinDueItems) return null;

    final seed = seriesSeed(
      profileId: request.profileId,
      bookId: request.bookId,
      level: request.level,
      kind: request.kind,
      index: request.index,
    );
    final shuffled = Prng(seed).shuffle(due);

    final data = await _bookData(book);
    final verseById = data.verseById;

    final annotations = <String, VerseAnnotation>{};
    for (final item in shuffled) {
      final a = data.bookAnnotations[item.verseId];
      if (a != null) annotations[item.verseId] = a;
    }

    final allocations = await corpus.levelAllocations(request.bookId);
    final gridRowByLevel = {for (final a in allocations) a.level: a.gridRow};

    final baseCtx = _GenCtx(data: data, gridRow: 1, annotations: annotations);

    final forbidden = {
      ...request.servedFingerprints,
      for (final item in shuffled) item.lastFingerprint,
    };

    final questions = <Question>[];
    var jesusWhoCount = 0;
    for (var i = 0; i < shuffled.length; i++) {
      if (questions.length >= reviewSeriesLength) break;
      final item = shuffled[i];
      final ann = annotations[item.verseId];
      if (ann == null || !verseById.containsKey(item.verseId)) continue;

      final level = ann.level ?? request.level;
      final gridRow = gridRowByLevel[level] ?? level.clamp(1, 10);
      final ctx = baseCtx.withGridRow(gridRow)
        ..jesusAnswered = jesusWhoCount >= maxJesusWhoPerSeries;

      final q = _reviewQuestion(
        item: item,
        rank: i,
        seriesSeed: seed,
        remaining: {item.verseId},
        ctx: ctx,
        forbidden: forbidden,
      );
      if (q == null) continue;
      if (_answersJesus(q, ctx)) jesusWhoCount++;
      forbidden.add(q.fingerprint);
      questions.add(q);
      await pause?.call();
    }

    if (questions.length < reviewMinDueItems) return null;

    return Series(
      id: request.seriesId,
      bookId: request.bookId,
      level: request.level,
      kind: SeriesKind.review,
      index: request.index,
      seed: seed,
      questions: questions,
    );
  }
}

/// Patrons mono-verset pour la révision (ORDRE consomme plusieurs supports).
const _reviewPatterns = [
  PatternId.fillBlankChoice,
  PatternId.fillBlankTyped,
  PatternId.chapter,
  PatternId.episode,
  PatternId.who,
  PatternId.trueFalse,
  PatternId.verseEnding,
  PatternId.nextVerse,
];

/// Révision : seulement les patrons de la ligne de grille du verset.
List<PatternId> _reviewPatternsFor(int gridRow) {
  final weights = patternWeightsForRow(gridRow);
  final allowed = [
    for (final p in _reviewPatterns)
      if (weights.containsKey(p)) p,
  ];
  if (allowed.isNotEmpty) return allowed;
  return [fillPatternForRow(gridRow)];
}

Question? _reviewQuestion({
  required RevisionItem item,
  required int rank,
  required int seriesSeed,
  required Set<String> remaining,
  required _GenCtx ctx,
  required Set<String> forbidden,
}) {
  final rem = remaining.toList();
  final allowed = _reviewPatternsFor(ctx.gridRow);
  final alternatives = [
    for (final p in allowed)
      if (p != item.lastPatternId &&
          _patternPossible(p, remaining: rem, ctx: ctx))
        p,
  ];
  final fallback = [
    for (final p in allowed)
      if (p == item.lastPatternId &&
          _patternPossible(p, remaining: rem, ctx: ctx))
        p,
  ];

  for (var attempt = 0; attempt < 8; attempt++) {
    final qSeed = questionSeed(seriesSeed, rank) ^ (attempt * 0x9E3779B9);
    final rng = Prng(qSeed);
    final ranked = [...rng.shuffle(alternatives), ...fallback];
    for (final pattern in ranked) {
      final q = _tryGenerate(
        pattern: pattern,
        remaining: remaining,
        qSeed: qSeed,
        ctx: ctx,
      );
      if (q == null) continue;
      if (forbidden.contains(q.fingerprint)) continue;
      return q;
    }
  }
  return null;
}

/// Ce que les séries d'un livre ont en commun : le corpus ne change pas, ces
/// données ne dépendent ni du niveau ni de la graine.
class _BookData {
  _BookData({
    required this.book,
    required this.corpusVersion,
    required this.allVerses,
    required this.bookAnnotations,
    required this.bookCandidates,
    required this.pericopes,
    required this.speakers,
    required this.mentions,
    required this.entities,
    required this.events,
    required this.properNames,
  });

  static Future<_BookData> load(CorpusRepository corpus, Book book) async {
    final allVerses = <Verse>[
      for (final ch in await corpus.chapters(book.id))
        ...await corpus.chapterVerses(book.id, ch.number),
    ];
    final bookAnnotations = await loadAnnotations(corpus, allVerses);
    return _BookData(
      book: book,
      corpusVersion: (await corpus.manifest()).corpusVersion,
      allVerses: allVerses,
      bookAnnotations: bookAnnotations,
      bookCandidates: await buildDistractorPool(
        corpus,
        book.id,
        annotations: bookAnnotations,
      ),
      pericopes: await corpus.pericopes(book.id),
      speakers: await corpus.speakers(book.id),
      mentions: await corpus.mentions(book.id),
      entities: {for (final e in await corpus.entities(book.id)) e.id: e},
      events: await corpus.storyEvents(book.id),
      properNames: await corpus.properNames(),
    );
  }

  final Book book;
  final String corpusVersion;
  final List<Verse> allVerses;
  final Map<String, VerseAnnotation> bookAnnotations;
  final List<DistractorCandidate> bookCandidates;
  final List<Pericope> pericopes;
  final List<SpeakerAnnotation> speakers;

  /// Toutes les mentions du livre, voir [singleReferent].
  final List<Mention> mentions;
  final Map<String, Entity> entities;
  final List<StoryEvent> events;
  final List<ProperName> properNames;

  late final Map<String, Verse> verseById = {
    for (final v in allVerses) v.id: v,
  };
  late final Map<String, int> ordinalOf = {
    for (var i = 0; i < allVerses.length; i++) allVerses[i].id: i,
  };
  late final BookVerseChoices verseChoices = BookVerseChoices.of(
    allVerses,
    bookAnnotations,
  );
  late final List<Mention> singleReferent = singleReferentMentions(mentions);

  late final List<WhoEntityOccurrence> whoOccs = [
    for (final s in speakers) ?_occurrence(s.entityId, s.verseId),
    for (final m in mentions) ?_occurrence(m.entityId, m.verseId),
  ];

  WhoEntityOccurrence? _occurrence(String entityId, String verseId) {
    final entity = entities[entityId];
    final verse = verseById[verseId];
    if (entity == null || verse == null) return null;
    return WhoEntityOccurrence(
      entity: entity,
      verseId: verseId,
      chapter: verse.chapter,
      ordinal: ordinalOf[verseId]!,
    );
  }
}

class _GenCtx {
  _GenCtx({
    required this.data,
    required this.gridRow,
    required this.annotations,
  });

  final _BookData data;
  final int gridRow;

  /// Annotations des versets interrogeables de cette série.
  final Map<String, VerseAnnotation> annotations;

  Book get book => data.book;
  String get corpusVersion => data.corpusVersion;
  Map<String, Verse> get verseById => data.verseById;
  List<Verse> get allVerses => data.allVerses;
  Map<String, int> get ordinalOf => data.ordinalOf;
  List<DistractorCandidate> get bookCandidates => data.bookCandidates;
  BookVerseChoices get verseChoices => data.verseChoices;
  List<Pericope> get pericopes => data.pericopes;
  List<WhoEntityOccurrence> get whoOccs => data.whoOccs;
  List<SpeakerAnnotation> get speakers => data.speakers;
  List<Mention> get mentions => data.singleReferent;
  Map<String, Entity> get entities => data.entities;
  List<StoryEvent> get events => data.events;
  List<ProperName> get properNames => data.properNames;

  /// Une série n'a qu'une réponse « Jésus » à « Qui… » (D26) : il est
  /// celui qui parle dans 9 citations sur 10.
  bool jesusAnswered = false;

  _GenCtx withGridRow(int row) =>
      _GenCtx(data: data, gridRow: row, annotations: annotations);
}

const _jesusId = 'PERS:jesus';

/// Vrai si [q] est une question « Qui… » dont la réponse est Jésus.
bool _answersJesus(Question q, _GenCtx ctx) {
  if (q.patternId != PatternId.who) return false;
  final key = q.answerKey;
  return key is ChoiceAnswerKey &&
      key.choices[key.correctIndex].label ==
          ctx.entities[_jesusId]?.displayName;
}

Map<PatternId, int> _availablePatterns({
  required Map<PatternId, int> weights,
  required List<String> remaining,
  required _GenCtx ctx,
}) {
  final out = <PatternId, int>{};
  for (final e in weights.entries) {
    if (e.value <= 0) continue;
    if (_patternPossible(e.key, remaining: remaining, ctx: ctx)) {
      out[e.key] = e.value;
    }
  }
  return out;
}

bool _patternPossible(
  PatternId pattern, {
  required List<String> remaining,
  required _GenCtx ctx,
}) {
  final book = ctx.book;
  final annotations = ctx.annotations;
  switch (pattern) {
    case PatternId.fillBlankChoice:
    case PatternId.fillBlankTyped:
      final minWords = gridRowSettings(ctx.gridRow).minBlanks;
      return remaining.any((id) {
        final words = annotations[id]?.maskableWords ?? const [];
        final proper = words
            .where((w) => w.category == MaskableCategory.properName)
            .length;
        return proper >= minWords;
      });
    case PatternId.verseEnding:
    case PatternId.nextVerse:
      return _versePoolFor(
        pattern: pattern,
        remaining: remaining,
        ctx: ctx,
      ).isNotEmpty;
    case PatternId.chapter:
      return book.chapterCount > 1 &&
          book.chapterCount <= chapterPatternMaxBookChapters &&
          remaining.any((id) => _hasOnePlace(id, ctx));
    case PatternId.episode:
      if (ctx.pericopes.isEmpty || !book.hasTierB) return false;
      return remaining.any((id) => _hasOneEpisode(id, ctx));
    case PatternId.who:
      if (!book.hasTierB) return false;
      final spoken = {for (final s in ctx.speakers) s.verseId};
      final mentioned = {for (final m in ctx.mentions) m.verseId};
      return remaining.any(
        (id) => spoken.contains(id) || mentioned.contains(id),
      );
    case PatternId.trueFalse:
      if (!book.hasTierB) return false;
      final spoken = {for (final s in ctx.speakers) s.verseId};
      final mentioned = {for (final m in ctx.mentions) m.verseId};
      return remaining.any(
        (id) =>
            !(annotations[id]?.sensitiveOutOfContext ?? true) &&
            (spoken.contains(id) || mentioned.contains(id)),
      );
    case PatternId.order:
      if (!book.hasTierB) return false;
      final need = _orderNeed(ctx.gridRow);
      final rem = remaining.toSet();
      final bySeq = <String, Set<String>>{};
      final inLevel = <String>{};
      for (final e in ctx.events) {
        if (rem.contains(e.keyVerseId)) inLevel.add(e.sequence);
        // Compter les libellés distincts (D24), pas les événements bruts.
        (bySeq[e.sequence] ??= {}).add(e.label);
      }
      // Un événement du niveau suffit : les autres le complètent (#229).
      return inLevel.any((s) => bySeq[s]!.length >= need);
    case PatternId.intruder:
      return ctx.properNames.length >=
              gridRowSettings(ctx.gridRow).choiceCount &&
          remaining.isNotEmpty;
    case PatternId.bankMcq:
    case PatternId.bankTrueFalse:
    case PatternId.bankMatch:
    case PatternId.bankOrder:
    case PatternId.bankFillFact:
      return false;
  }
}

/// Vrai si « De quel épisode ? » n'a qu'une bonne réponse pour ce verset.
bool _hasOneEpisode(String verseId, _GenCtx ctx) =>
    _hasOnePlace(verseId, ctx) &&
    !(ctx.annotations[verseId]?.excludedFromEpisode ?? false) &&
    ctx.pericopes.any((p) => inPericope(verseId, p));

/// Faux si le même texte se lit ailleurs dans le livre : « quel chapitre ? »
/// et « quel épisode ? » auraient alors plusieurs bonnes réponses.
bool _hasOnePlace(String verseId, _GenCtx ctx) {
  final verse = ctx.verseById[verseId];
  return verse != null && !ctx.verseChoices.isRepeated(verse);
}

int _orderNeed(int gridRow) {
  final proximity = gridRowSettings(gridRow).proximity;
  return switch (proximity) {
    DistractorProximity.distant || DistractorProximity.medium => 3,
    DistractorProximity.close || DistractorProximity.neighbor => 4,
    DistractorProximity.veryClose => 5,
  };
}

PatternId _pickWeighted(Prng rng, Map<PatternId, int> weights) {
  final entries = weights.entries.toList();
  final i = rng.weightedIndex([for (final e in entries) e.value]);
  return entries[i].key;
}

List<String> _versePoolFor({
  required PatternId pattern,
  required List<String> remaining,
  required _GenCtx ctx,
}) {
  final annotations = ctx.annotations;
  switch (pattern) {
    case PatternId.fillBlankChoice:
    case PatternId.fillBlankTyped:
      final minWords = gridRowSettings(ctx.gridRow).minBlanks;
      return [
        for (final id in remaining)
          if ((annotations[id]?.maskableWords
                      .where((w) => w.category == MaskableCategory.properName)
                      .length ??
                  0) >=
              minWords)
            id,
      ];
    case PatternId.episode:
      return [
        for (final id in remaining)
          if (_hasOneEpisode(id, ctx)) id,
      ];
    case PatternId.who:
      final spoken = {for (final s in ctx.speakers) s.verseId};
      final mentioned = {for (final m in ctx.mentions) m.verseId};
      return [
        for (final id in remaining)
          if (spoken.contains(id) || mentioned.contains(id)) id,
      ];
    case PatternId.trueFalse:
      final spoken = {for (final s in ctx.speakers) s.verseId};
      final mentioned = {for (final m in ctx.mentions) m.verseId};
      return [
        for (final id in remaining)
          if (!(annotations[id]?.sensitiveOutOfContext ?? true) &&
              (spoken.contains(id) || mentioned.contains(id)))
            id,
      ];
    case PatternId.verseEnding:
      return [
        for (final id in remaining)
          if (ctx.verseById[id] case final v?)
            if (ctx.verseChoices.cutsOf(v).isNotEmpty) id,
      ];
    case PatternId.nextVerse:
      return [
        for (final id in remaining)
          if (ctx.verseById[id] case final v?)
            if (ctx.verseChoices.nextOf(v) != null) id,
      ];
    case PatternId.chapter:
      return [
        for (final id in remaining)
          if (_hasOnePlace(id, ctx)) id,
      ];
    case PatternId.order:
    case PatternId.intruder:
      return List<String>.of(remaining);
    case PatternId.bankMcq:
    case PatternId.bankTrueFalse:
    case PatternId.bankMatch:
    case PatternId.bankOrder:
    case PatternId.bankFillFact:
      return const [];
  }
}

Question? _tryGenerate({
  required PatternId pattern,
  required Set<String> remaining,
  required int qSeed,
  required _GenCtx ctx,
}) {
  final rng = Prng(qSeed ^ 0xA5A5A5A5);

  Question? accept(Question? q) {
    if (q == null) return null;
    // Contrat SeriesGenerator / D24 : jamais de question avec problème.
    if (questionProblems(q, verses: ctx.verseById).isNotEmpty) return null;
    return q;
  }

  if (pattern == PatternId.order) {
    return accept(
      generateOrder(
        bookEvents: ctx.events,
        hasTierB: ctx.book.hasTierB,
        gridRow: ctx.gridRow,
        seed: qSeed,
        corpusVersion: ctx.corpusVersion,
        allowedKeyVerseIds: remaining,
      ),
    );
  }

  final pool = _versePoolFor(
    pattern: pattern,
    remaining: remaining.toList(),
    ctx: ctx,
  );
  if (pool.isEmpty) return null;

  final order = rng.shuffle(pool);
  for (final id in order) {
    final verse = ctx.verseById[id];
    final ann = ctx.annotations[id];
    if (verse == null || ann == null) continue;
    final context = _contextIds(
      pattern: pattern,
      verse: verse,
      allVerses: ctx.allVerses,
      ordinalOf: ctx.ordinalOf,
      gridRow: ctx.gridRow,
      sensitive: ann.sensitiveOutOfContext,
    );
    final q = accept(
      _generateOne(
        pattern: pattern,
        verse: verse,
        annotation: ann,
        seed: qSeed,
        contextVerseIds: context,
        ctx: ctx,
      ),
    );
    if (q != null) return q;
  }
  return null;
}

List<String> _contextIds({
  required PatternId pattern,
  required Verse verse,
  required List<Verse> allVerses,
  required Map<String, int> ordinalOf,
  required int gridRow,
  required bool sensitive,
}) {
  final settings = gridRowSettings(gridRow);
  var radius = settings.contextRadius;
  if (sensitive && radius < sensitiveMinContext) {
    radius = sensitiveMinContext;
  }
  if (radius <= 0) return const [];
  final i = ordinalOf[verse.id];
  if (i == null) return const [];
  // Pour « le verset suivant », ceux d'après donneraient la réponse.
  final after = pattern != PatternId.nextVerse;
  final out = <String>[];
  for (var d = 1; d <= radius; d++) {
    if (i - d >= 0) out.add(allVerses[i - d].id);
    if (after && i + d < allVerses.length) out.add(allVerses[i + d].id);
  }
  out.sort((a, b) => ordinalOf[a]!.compareTo(ordinalOf[b]!));
  return out;
}

/// Textes des versets de contexte affichés, pour ne pas masquer un mot
/// qu'ils montrent (#229).
List<String> _contextTexts(List<String> ids, _GenCtx ctx) => [
  for (final id in ids)
    if (ctx.verseById[id] != null) ctx.verseById[id]!.text,
];

Question? _generateOne({
  required PatternId pattern,
  required Verse verse,
  required VerseAnnotation annotation,
  required int seed,
  required List<String> contextVerseIds,
  required _GenCtx ctx,
}) {
  final book = ctx.book;
  final gridRow = ctx.gridRow;
  final corpusVersion = ctx.corpusVersion;
  switch (pattern) {
    case PatternId.fillBlankChoice:
      return generateFillBlankChoice(
        verse: verse,
        annotation: annotation,
        book: book,
        gridRow: gridRow,
        seed: seed,
        corpusVersion: corpusVersion,
        bookCandidates: ctx.bookCandidates,
        contextVerseIds: contextVerseIds,
        contextTexts: _contextTexts(contextVerseIds, ctx),
        pericopes: ctx.pericopes,
      );
    case PatternId.fillBlankTyped:
      return generateFillBlankTyped(
        verse: verse,
        annotation: annotation,
        gridRow: gridRow,
        seed: seed,
        corpusVersion: corpusVersion,
        contextVerseIds: contextVerseIds,
        contextTexts: _contextTexts(contextVerseIds, ctx),
        properNames: ctx.properNames,
      );
    case PatternId.verseEnding:
      return generateVerseEnding(
        verse: verse,
        book: ctx.verseChoices,
        gridRow: gridRow,
        seed: seed,
        corpusVersion: corpusVersion,
        contextVerseIds: contextVerseIds,
        contextTexts: _contextTexts(contextVerseIds, ctx),
      );
    case PatternId.nextVerse:
      // Un verset sensible garde au moins deux versets de contexte (GEN-07).
      if (annotation.sensitiveOutOfContext &&
          contextVerseIds.length < sensitiveMinContext) {
        return null;
      }
      return generateNextVerse(
        verse: verse,
        book: ctx.verseChoices,
        gridRow: gridRow,
        seed: seed,
        corpusVersion: corpusVersion,
        contextVerseIds: contextVerseIds,
      );
    case PatternId.chapter:
      return generateChapter(
        verse: verse,
        book: book,
        gridRow: gridRow,
        seed: seed,
        corpusVersion: corpusVersion,
        contextVerseIds: contextVerseIds,
      );
    case PatternId.episode:
      return generateEpisode(
        verse: verse,
        bookPericopes: ctx.pericopes,
        closeVerseIds: ctx.verseChoices.closeTo(verse),
        gridRow: gridRow,
        seed: seed,
        corpusVersion: corpusVersion,
        contextVerseIds: contextVerseIds,
      );
    case PatternId.who:
      for (final speech in ctx.speakers) {
        if (speech.verseId != verse.id) continue;
        final entity = ctx.entities[speech.entityId];
        if (entity == null) continue;
        if (ctx.jesusAnswered && entity.id == _jesusId) continue;
        final q = generateWho(
          verse: verse,
          kind: WhoKind.speaker,
          correct: entity,
          bookOccurrences: ctx.whoOccs,
          gridRow: gridRow,
          seed: seed,
          corpusVersion: corpusVersion,
          contextVerseIds: contextVerseIds,
          contextTexts: _contextTexts(contextVerseIds, ctx),
          pericopes: ctx.pericopes,
          start: speech.start,
          end: speech.end,
        );
        if (q != null) return q;
      }
      for (final mention in ctx.mentions) {
        if (mention.verseId != verse.id) continue;
        final entity = ctx.entities[mention.entityId];
        if (entity == null) continue;
        if (ctx.jesusAnswered && entity.id == _jesusId) continue;
        final q = generateWho(
          verse: verse,
          kind: WhoKind.mention,
          correct: entity,
          bookOccurrences: ctx.whoOccs,
          gridRow: gridRow,
          seed: seed,
          corpusVersion: corpusVersion,
          contextVerseIds: contextVerseIds,
          pericopes: ctx.pericopes,
          start: mention.start,
          end: mention.end,
        );
        if (q != null) return q;
      }
      return null;
    case PatternId.trueFalse:
      for (final speech in ctx.speakers) {
        if (speech.verseId != verse.id) continue;
        final entity = ctx.entities[speech.entityId];
        if (entity == null) continue;
        final q = generateTrueFalse(
          verse: verse,
          sensitiveOutOfContext: annotation.sensitiveOutOfContext,
          subject: TrueFalseSubject.speaker,
          correct: entity,
          bookOccurrences: ctx.whoOccs,
          gridRow: gridRow,
          seed: seed,
          corpusVersion: corpusVersion,
          contextVerseIds: contextVerseIds,
          pericopes: ctx.pericopes,
          sameRoleEntityIds: {
            for (final s in ctx.speakers)
              if (s.entityId != speech.entityId) s.entityId,
          },
          start: speech.start,
          end: speech.end,
        );
        if (q != null) return q;
      }
      for (final mention in ctx.mentions) {
        if (mention.verseId != verse.id) continue;
        final entity = ctx.entities[mention.entityId];
        if (entity == null) continue;
        final q = generateTrueFalse(
          verse: verse,
          sensitiveOutOfContext: annotation.sensitiveOutOfContext,
          subject: TrueFalseSubject.mention,
          correct: entity,
          bookOccurrences: ctx.whoOccs,
          gridRow: gridRow,
          seed: seed,
          corpusVersion: corpusVersion,
          contextVerseIds: contextVerseIds,
          pericopes: ctx.pericopes,
          start: mention.start,
          end: mention.end,
        );
        if (q != null) return q;
      }
      return null;
    case PatternId.order:
      return null;
    case PatternId.bankMcq:
    case PatternId.bankTrueFalse:
    case PatternId.bankMatch:
    case PatternId.bankOrder:
    case PatternId.bankFillFact:
      return null;
    case PatternId.intruder:
      // Préfère l'intrus d'épisode (palier B) ; sinon l'intrus de livre.
      if (book.hasTierB && ctx.pericopes.isNotEmpty) {
        for (final p in ctx.pericopes) {
          if (!inPericope(verse.id, p)) continue;
          final episodeTexts = [
            for (final v in ctx.allVerses)
              if (inPericope(v.id, p)) v.text,
          ];
          final q = generateIntruderInEpisode(
            verse: verse,
            book: book,
            episodeTexts: episodeTexts,
            lexicon: ctx.properNames,
            gridRow: gridRow,
            seed: seed,
            corpusVersion: corpusVersion,
            contextVerseIds: contextVerseIds,
          );
          if (q != null) return q;
        }
      }
      return generateIntruder(
        verse: verse,
        book: book,
        lexicon: ctx.properNames,
        bookVerseTexts: [for (final v in ctx.allVerses) v.text],
        gridRow: gridRow,
        seed: seed,
        corpusVersion: corpusVersion,
        contextVerseIds: contextVerseIds,
      );
  }
}
