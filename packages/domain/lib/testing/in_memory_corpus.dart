import '../encouragements/bank.dart';
import '../model/corpus.dart';
import '../model/tier_b.dart';
import '../ports/corpus_repository.dart';
import '../question_bank/prepared_question.dart';
import 'mark_sample_verses.dart';

/// Un corpus en mémoire, pour les tests (LUM-040).
///
/// Les listes passées au constructeur doivent être dans l'ordre canonique.
/// [InMemoryCorpus.markSample] donne un petit extrait de Marc, au texte
/// exact de la Segond.
class InMemoryCorpus implements CorpusRepository {
  InMemoryCorpus({
    required CorpusManifest manifest,
    List<Category> categories = const [],
    List<Book> books = const [],
    List<Chapter> chapters = const [],
    List<Verse> verses = const [],
    List<VerseAnnotation> annotations = const [],
    List<LevelAllocation> levelAllocations = const [],
    List<ProperName> properNames = const [],
    List<Entity> entities = const [],
    List<Mention> mentions = const [],
    List<SpeakerAnnotation> speakers = const [],
    List<StoryEvent> storyEvents = const [],
    List<Pericope> pericopes = const [],
    List<EncouragementMessage> encouragements = const [],
    List<PreparedQuestion> preparedQuestions = const [],
  }) : _corpusManifest = manifest,
       _categories = List.unmodifiable(categories),
       _books = List.unmodifiable(books),
       _chapters = List.unmodifiable(chapters),
       _verses = List.unmodifiable(verses),
       _annotations = {for (final a in annotations) a.verseId: a},
       _levelAllocations = List.unmodifiable(levelAllocations),
       _properNames = List.unmodifiable(properNames),
       _entities = List.unmodifiable(entities),
       _mentions = List.unmodifiable(mentions),
       _speakers = List.unmodifiable(speakers),
       _storyEvents = List.unmodifiable(storyEvents),
       _pericopes = List.unmodifiable(pericopes),
       _encouragements = List.unmodifiable(encouragements),
       _preparedQuestions = List.unmodifiable(preparedQuestions);

  /// Marc 1.1–3 et 4.35–41, avec des annotations de palier A et B.
  ///
  /// Le texte et les titres d'épisodes sont ceux de la Segond 1910. Les
  /// annotations (niveaux, scores, entités) sont des exemples : seules les
  /// positions dans le texte sont exactes.
  factory InMemoryCorpus.markSample({
    List<PreparedQuestion> preparedQuestions = const [],
  }) {
    final verses = {for (final v in markSampleVerses) v.id: v};
    MaskableWord word(
      String verseId,
      String form,
      MaskableCategory category,
      double score,
    ) {
      final (start, end) = _span(verses[verseId]!, form);
      return MaskableWord(
        start: start,
        end: end,
        category: category,
        score: score,
      );
    }

    SpeakerAnnotation speaker(String verseId, String words, String entityId) {
      final (start, end) = _span(verses[verseId]!, words);
      return SpeakerAnnotation(
        verseId: verseId,
        start: start,
        end: end,
        entityId: entityId,
      );
    }

    Mention mention(String verseId, String form, String entityId) {
      final (start, end) = _span(verses[verseId]!, form);
      return Mention(
        verseId: verseId,
        start: start,
        end: end,
        form: form,
        entityId: entityId,
      );
    }

    StoryEvent event(int rank, String verseId, String quote) {
      _span(verses[verseId]!, quote); // Le libellé est une citation exacte.
      return StoryEvent(
        id: 'EVT:tempete-apaisee-$rank',
        bookId: 'Mark',
        sequence: 'tempete-apaisee',
        rank: rank,
        label: quote,
        keyVerseId: verseId,
        verseIds: [verseId],
      );
    }

    const level1 = ['4.35', '4.36', '4.37', '4.38', '4.39', '4.40', '4.41'];
    return InMemoryCorpus(
      manifest: const CorpusManifest(
        corpusVersion: markSampleCorpusVersion,
        checksum:
            '0000000000000000000000000000000000000000000000000000000000000000',
        allocationVersion: markSampleCorpusVersion,
      ),
      categories: const [
        Category(
          id: 'evangiles',
          name: 'Évangiles',
          testament: Testament.newTestament,
          rank: 5,
        ),
      ],
      books: const [
        Book(
          id: 'Mark',
          rank: 41,
          shortName: 'Marc',
          longName: 'Évangile selon Marc',
          nominalForm: "l'Évangile selon Marc",
          genitiveForm: "de l'Évangile selon Marc",
          testament: Testament.newTestament,
          categoryId: 'evangiles',
          chapterCount: 16,
          levelCount: 10,
          hasTierB: true,
        ),
      ],
      chapters: const [
        Chapter(bookId: 'Mark', number: 1, verseCount: 45),
        Chapter(bookId: 'Mark', number: 4, verseCount: 41),
      ],
      verses: markSampleVerses,
      annotations: [
        for (final v in markSampleVerses)
          VerseAnnotation(
            verseId: v.id,
            eligible: true,
            notoriety: v.id == 'Mark.4.39' ? 0.8 : 0.4,
            difficulty: v.id == 'Mark.4.39' ? 0.2 : 0.5,
            level: level1.contains('${v.chapter}.${v.number}') ? 1 : 2,
            maskableWords: switch (v.id) {
              'Mark.1.1' => [
                word(v.id, 'Jésus-Christ', MaskableCategory.properName, 0.9),
              ],
              'Mark.1.2' => [
                word(v.id, 'Ésaïe', MaskableCategory.properName, 0.9),
              ],
              'Mark.1.3' => [
                word(v.id, 'désert', MaskableCategory.other, 0.7),
                word(v.id, 'Seigneur', MaskableCategory.divineTitle, 0.6),
              ],
              'Mark.4.35' => [
                word(v.id, 'Jésus', MaskableCategory.properName, 0.9),
              ],
              'Mark.4.37' => [
                word(v.id, 'tourbillon', MaskableCategory.other, 0.7),
              ],
              'Mark.4.39' => [
                word(v.id, 'mer', MaskableCategory.other, 0.8),
                word(v.id, 'calme', MaskableCategory.other, 0.7),
              ],
              'Mark.4.40' => [word(v.id, 'foi', MaskableCategory.other, 0.9)],
              _ => const <MaskableWord>[],
            },
          ),
      ],
      levelAllocations: [
        for (var level = 1; level <= 10; level++)
          LevelAllocation(
            bookId: 'Mark',
            level: level,
            gridRow: level,
            verseCount: switch (level) {
              1 => level1.length,
              2 => markSampleVerses.length - level1.length,
              _ => 0,
            },
          ),
      ],
      properNames: const [
        ProperName(
          normalizedForm: 'esaie',
          canonicalForm: 'Ésaïe',
          type: 'PERS',
        ),
        ProperName(normalizedForm: 'jean', canonicalForm: 'Jean', type: 'PERS'),
        ProperName(
          normalizedForm: 'jesus',
          canonicalForm: 'Jésus',
          type: 'PERS',
        ),
        ProperName(
          normalizedForm: 'pierre',
          canonicalForm: 'Pierre',
          type: 'PERS',
        ),
      ],
      entities: const [
        Entity(id: 'PERS:jesus', type: 'PERS', displayName: 'Jésus'),
        Entity(
          id: 'GROUPE:disciples',
          type: 'GROUPE',
          displayName: 'Les disciples',
        ),
        Entity(id: 'GROUPE:foule', type: 'GROUPE', displayName: 'La foule'),
        Entity(
          id: 'PERS:jean-baptiste',
          type: 'PERS',
          displayName: 'Jean-Baptiste',
        ),
        Entity(id: 'PERS:esaie', type: 'PERS', displayName: 'Ésaïe'),
      ],
      mentions: [
        mention('Mark.1.1', 'Jésus-Christ', 'PERS:jesus'),
        mention('Mark.1.2', 'Ésaïe', 'PERS:esaie'),
        mention('Mark.4.35', 'Jésus', 'PERS:jesus'),
        mention('Mark.4.36', 'la foule', 'GROUPE:foule'),
      ],
      speakers: [
        speaker('Mark.4.35', 'Passons à l’autre bord.', 'PERS:jesus'),
        speaker(
          'Mark.4.38',
          'Maître, ne t’inquiètes-tu pas de ce que nous périssons?',
          'GROUPE:disciples',
        ),
        speaker('Mark.4.39', 'Silence! Tais-toi!', 'PERS:jesus'),
        speaker(
          'Mark.4.40',
          'Pourquoi avez-vous ainsi peur? Comment n’avez-vous point de foi?',
          'PERS:jesus',
        ),
        speaker(
          'Mark.4.41',
          'Quel est donc celui-ci, à qui obéissent même le vent et la mer?',
          'GROUPE:disciples',
        ),
      ],
      storyEvents: [
        event(1, 'Mark.4.35', 'Passons à l’autre bord.'),
        event(2, 'Mark.4.37', 'Il s’éleva un grand tourbillon'),
        event(3, 'Mark.4.38', 'Ils le réveillèrent'),
        event(4, 'Mark.4.39', 'Silence! Tais-toi!'),
        event(
          5,
          'Mark.4.41',
          'Quel est donc celui-ci, à qui obéissent même le vent et la mer?',
        ),
      ],
      // Titres de section de la Segond 1910 (pré-annotation LUM-032).
      pericopes: const [
        Pericope(
          id: 'PER:mark-001',
          bookId: 'Mark',
          title: 'Prédication de Jean-Baptiste',
          firstVerseId: 'Mark.1.1',
          lastVerseId: 'Mark.1.8',
        ),
        Pericope(
          id: 'PER:mark-004',
          bookId: 'Mark',
          title: 'Vocation de quatre disciples',
          firstVerseId: 'Mark.1.16',
          lastVerseId: 'Mark.1.20',
        ),
        Pericope(
          id: 'PER:mark-036',
          bookId: 'Mark',
          title: 'La tempête apaisée',
          firstVerseId: 'Mark.4.35',
          lastVerseId: 'Mark.4.41',
        ),
        Pericope(
          id: 'PER:mark-040',
          bookId: 'Mark',
          title: 'Jésus à Nazareth. Incrédulité des habitants',
          firstVerseId: 'Mark.6.1',
          lastVerseId: 'Mark.6.6',
        ),
      ],
      preparedQuestions: preparedQuestions,
    );
  }

  final CorpusManifest _corpusManifest;
  final List<Category> _categories;
  final List<Book> _books;
  final List<Chapter> _chapters;
  final List<Verse> _verses;
  final Map<String, VerseAnnotation> _annotations;
  final List<LevelAllocation> _levelAllocations;
  final List<ProperName> _properNames;
  final List<Entity> _entities;
  final List<Mention> _mentions;
  final List<SpeakerAnnotation> _speakers;
  final List<StoryEvent> _storyEvents;
  final List<Pericope> _pericopes;
  final List<EncouragementMessage> _encouragements;
  final List<PreparedQuestion> _preparedQuestions;

  /// Tous les versets, dans l'ordre canonique (accès direct pour les tests).
  List<Verse> get allVerses => _verses;

  @override
  Future<CorpusManifest> manifest() async => _corpusManifest;

  @override
  Future<List<Category>> categories() async => _categories;

  @override
  Future<List<Book>> books() async => _books;

  @override
  Future<Book?> book(String bookId) async =>
      _books.where((b) => b.id == bookId).firstOrNull;

  @override
  Future<List<Chapter>> chapters(String bookId) async =>
      _chapters.where((c) => c.bookId == bookId).toList();

  @override
  Future<Verse?> verse(String verseId) async =>
      _verses.where((v) => v.id == verseId).firstOrNull;

  @override
  Future<List<Verse>> verses(List<String> verseIds) async {
    final ids = verseIds.toSet();
    return _verses.where((v) => ids.contains(v.id)).toList();
  }

  @override
  Future<List<Verse>> chapterVerses(String bookId, int chapter) async =>
      _verses.where((v) => v.bookId == bookId && v.chapter == chapter).toList();

  @override
  Future<VerseAnnotation?> annotation(String verseId) async =>
      _annotations[verseId];

  @override
  Future<List<VerseAnnotation>> levelAnnotations(
    String bookId,
    int level,
  ) async => [
    for (final v in _verses)
      if (v.bookId == bookId)
        if (_annotations[v.id] case final a?
            when a.eligible && a.level == level)
          a,
  ];

  @override
  Future<List<LevelAllocation>> levelAllocations(String bookId) async =>
      _levelAllocations.where((a) => a.bookId == bookId).toList();

  @override
  Future<List<ProperName>> properNames() async => _properNames;

  @override
  Future<List<Entity>> entities(String bookId) async {
    final ids = {
      for (final m in await mentions(bookId)) m.entityId,
      for (final s in await speakers(bookId)) s.entityId,
    };
    return _entities.where((e) => ids.contains(e.id)).toList();
  }

  @override
  Future<List<Mention>> mentions(String bookId) async =>
      _mentions.where((m) => _bookOf(m.verseId) == bookId).toList();

  @override
  Future<List<SpeakerAnnotation>> speakers(String bookId) async =>
      _speakers.where((s) => _bookOf(s.verseId) == bookId).toList();

  @override
  Future<List<StoryEvent>> storyEvents(String bookId) async =>
      _storyEvents.where((e) => e.bookId == bookId).toList();

  @override
  Future<List<Pericope>> pericopes(String bookId) async =>
      _pericopes.where((p) => p.bookId == bookId).toList();

  @override
  Future<List<EncouragementMessage>> encouragements() async => _encouragements;

  @override
  Future<List<PreparedQuestion>> preparedQuestions(String bookId) async => [
    for (final q in _preparedQuestions)
      if (q.bookId == bookId) q,
  ];

  static String _bookOf(String verseId) => verseId.split('.').first;
}

/// Version du corpus de [InMemoryCorpus.markSample].
const String markSampleCorpusVersion = 'mark-sample-1';

/// Position (début, fin incluse) de [words] dans le texte de [verse] ;
/// échoue si le texte ne contient pas ces mots exacts.
(int, int) _span(Verse verse, String words) {
  final start = verse.text.indexOf(words);
  if (start < 0) {
    throw StateError('« $words » absent du texte exact de ${verse.id}');
  }
  return (start, start + words.length - 1);
}
