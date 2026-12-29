import 'dart:convert';

import '../encouragements/bank.dart';
import '../model/corpus.dart';
import '../model/tier_b.dart';
import '../ports/corpus_repository.dart';
import '../question_bank/prepared_question.dart';
import 'sql_reader.dart';

/// [CorpusRepository] sur une base au schéma de la section 3.4 d :
/// `corpus.sqlite` (LUM-016) ou le mini-corpus provisoire (LUM-008).
///
/// C'est le seul endroit qui traduit les tables du corpus en modèles : les
/// noms de colonnes en français du schéma deviennent les noms anglais du
/// domaine (D24).
class SqlCorpusRepository implements CorpusRepository {
  /// [checksum] : la somme SHA-256 du fichier, donnée par `manifest.json`
  /// (la base ne peut pas contenir sa propre somme). Vide si inconnue.
  SqlCorpusRepository(this._db, {this.checksum = ''});

  final SqlReader _db;

  /// Somme SHA-256 du fichier de la base.
  final String checksum;

  /// Taille des paquets d'identifiants dans une requête `IN (...)`.
  static const int _chunk = 500;

  /// Lexique chargé une fois par instance (évite de relire toute la table
  /// à chaque construction de validateur).
  List<ProperName>? _properNamesCache;

  @override
  Future<CorpusManifest> manifest() async {
    final meta = {
      for (final r in await _db.select('SELECT key, value FROM meta'))
        r['key'] as String: r['value'] as String,
    };
    return CorpusManifest(
      corpusVersion: meta['corpus_version'] ?? '',
      checksum: checksum,
      allocationVersion: meta['allocation_version'] ?? '',
    );
  }

  @override
  Future<List<Category>> categories() async => [
    for (final r in await _db.select('SELECT * FROM categories ORDER BY rang'))
      Category(
        id: r['id'] as String,
        name: r['nom'] as String,
        testament: _testament(r['testament_id']),
        rank: r['rang'] as int,
      ),
  ];

  @override
  Future<List<Book>> books() async => [
    for (final r in await _db.select('SELECT * FROM books ORDER BY rang'))
      _book(r),
  ];

  @override
  Future<Book?> book(String bookId) async {
    final rows = await _db.select('SELECT * FROM books WHERE id = ?', [bookId]);
    return rows.isEmpty ? null : _book(rows.single);
  }

  @override
  Future<List<Chapter>> chapters(String bookId) async => [
    for (final r in await _db.select(
      'SELECT * FROM chapters WHERE book_id = ? ORDER BY numero',
      [bookId],
    ))
      Chapter(
        bookId: r['book_id'] as String,
        number: r['numero'] as int,
        verseCount: r['nb_versets'] as int,
      ),
  ];

  @override
  Future<Verse?> verse(String verseId) async {
    final rows = await _db.select('SELECT * FROM verses WHERE id = ?', [
      verseId,
    ]);
    return rows.isEmpty ? null : _verse(rows.single);
  }

  @override
  Future<List<Verse>> verses(List<String> verseIds) async {
    final ids = verseIds.toSet().toList();
    // `IN ()` est invalide en SQL : une liste vide ne doit jamais générer
    // la requête (audit SQL-02).
    if (ids.isEmpty) return const [];
    final rows = <Map<String, Object?>>[];
    for (var i = 0; i < ids.length; i += _chunk) {
      final part = ids.sublist(i, (i + _chunk).clamp(0, ids.length));
      rows.addAll(
        await _db.select(
          'SELECT * FROM verses WHERE id IN '
          '(${List.filled(part.length, '?').join(', ')})',
          part,
        ),
      );
    }
    rows.sort((a, b) => (a['ord'] as int).compareTo(b['ord'] as int));
    return [for (final r in rows) _verse(r)];
  }

  @override
  Future<List<Verse>> chapterVerses(String bookId, int chapter) async => [
    for (final r in await _db.select(
      'SELECT * FROM verses WHERE book_id = ? AND chapter = ? ORDER BY ord',
      [bookId, chapter],
    ))
      _verse(r),
  ];

  @override
  Future<VerseAnnotation?> annotation(String verseId) async {
    final rows = await _db.select(
      'SELECT * FROM verse_annotations WHERE verse_id = ?',
      [verseId],
    );
    return rows.isEmpty ? null : _annotation(rows.single);
  }

  @override
  Future<List<VerseAnnotation>> levelAnnotations(
    String bookId,
    int level,
  ) async => [
    // `CROSS JOIN` fixe l'ordre de lecture de SQLite : les versets du livre
    // d'abord. Laissé libre, il partait de tous les versets de ce niveau
    // dans la Bible, et cela pour chaque niveau du livre (LUM-112).
    for (final r in await _db.select(
      'SELECT a.* FROM verses v '
      'CROSS JOIN verse_annotations a ON a.verse_id = v.id '
      'WHERE v.book_id = ? AND a.level = ? AND a.eligible = 1 ORDER BY v.ord',
      [bookId, level],
    ))
      _annotation(r),
  ];

  @override
  Future<List<LevelAllocation>> levelAllocations(String bookId) async => [
    for (final r in await _db.select(
      'SELECT * FROM level_allocation WHERE book_id = ? ORDER BY level',
      [bookId],
    ))
      LevelAllocation(
        bookId: r['book_id'] as String,
        level: r['level'] as int,
        gridRow: r['grid_row'] as int,
        verseCount: r['nb_versets'] as int,
      ),
  ];

  @override
  Future<List<ProperName>> properNames() async {
    final cached = _properNamesCache;
    if (cached != null) return cached;
    final names = [
      for (final r in await _db.select(
        'SELECT * FROM proper_names ORDER BY forme_norm, canonique',
      ))
        ProperName(
          normalizedForm: r['forme_norm'] as String,
          canonicalForm: r['canonique'] as String,
          type: r['type'] as String,
        ),
    ];
    return _properNamesCache = List.unmodifiable(names);
  }

  @override
  Future<List<Entity>> entities(String bookId) async => [
    for (final r in await _db.select(
      'SELECT * FROM entities WHERE id IN ('
      'SELECT m.entity_id FROM mentions m JOIN verses v ON v.id = m.verse_id '
      'WHERE v.book_id = ? UNION '
      'SELECT s.entity_id FROM speakers s JOIN verses v ON v.id = s.verse_id '
      'WHERE v.book_id = ?) ORDER BY id',
      [bookId, bookId],
    ))
      Entity(
        id: r['id'] as String,
        type: r['type'] as String,
        displayName: r['nom_affiche'] as String,
        description: r['description'] as String?,
      ),
  ];

  @override
  Future<List<Mention>> mentions(String bookId) async => [
    for (final r in await _db.select(
      'SELECT m.* FROM mentions m JOIN verses v ON v.id = m.verse_id '
      'WHERE v.book_id = ? ORDER BY v.ord, m.debut',
      [bookId],
    ))
      Mention(
        verseId: r['verse_id'] as String,
        start: r['debut'] as int,
        end: r['fin'] as int,
        form: r['forme'] as String,
        entityId: r['entity_id'] as String,
      ),
  ];

  @override
  Future<List<SpeakerAnnotation>> speakers(String bookId) async => [
    for (final r in await _db.select(
      'SELECT s.* FROM speakers s JOIN verses v ON v.id = s.verse_id '
      'WHERE v.book_id = ? ORDER BY v.ord, s.debut',
      [bookId],
    ))
      SpeakerAnnotation(
        verseId: r['verse_id'] as String,
        start: r['debut'] as int,
        end: r['fin'] as int,
        entityId: r['entity_id'] as String,
      ),
  ];

  @override
  Future<List<StoryEvent>> storyEvents(String bookId) async {
    final verseIds = <String, List<String>>{};
    for (final r in await _db.select(
      'SELECT ev.event_id, ev.verse_id FROM event_verses ev '
      'JOIN events e ON e.id = ev.event_id JOIN verses v ON v.id = ev.verse_id '
      'WHERE e.book_id = ? ORDER BY v.ord',
      [bookId],
    )) {
      (verseIds[r['event_id'] as String] ??= []).add(r['verse_id'] as String);
    }
    return [
      for (final r in await _db.select(
        'SELECT * FROM events WHERE book_id = ? ORDER BY sequence, rang',
        [bookId],
      ))
        StoryEvent(
          id: r['id'] as String,
          bookId: r['book_id'] as String,
          sequence: r['sequence'] as String,
          rank: r['rang'] as int,
          label: r['libelle'] as String,
          keyVerseId: r['key_verse_id'] as String,
          verseIds: verseIds[r['id']] ?? const [],
        ),
    ];
  }

  @override
  Future<List<Pericope>> pericopes(String bookId) async => [
    for (final r in await _db.select(
      'SELECT p.id, p.book_id, p.titre, f.id AS first_id, l.id AS last_id '
      'FROM pericopes p JOIN verses f ON f.ord = p.first_ord '
      'JOIN verses l ON l.ord = p.last_ord '
      'WHERE p.book_id = ? ORDER BY p.first_ord',
      [bookId],
    ))
      Pericope(
        id: r['id'] as String,
        bookId: r['book_id'] as String,
        title: r['titre'] as String,
        firstVerseId: r['first_id'] as String,
        lastVerseId: r['last_id'] as String,
      ),
  ];

  @override
  Future<List<EncouragementMessage>> encouragements() async => [
    for (final r in await _db.select(
      'SELECT id, evenement, conditions_json, texte FROM encouragements '
      'ORDER BY id',
    ))
      // Les colonnes reprennent les clés JSON de la banque (`trigger` en
      // snake_case, conditions `score_min`…) : fromJson les relit telles
      // quelles. Seuls des messages actifs et relus entrent dans le corpus.
      EncouragementMessage.fromJson({
        'id': r['id'],
        'trigger': r['evenement'],
        'conditions': jsonDecode(r['conditions_json'] as String),
        'text': r['texte'],
        'active': true,
      }),
  ];

  /// `null` = pas encore testé ; évite un SELECT en échec à chaque série
  /// quand le corpus embarqué n'a pas encore `prepared_questions`.
  bool? _hasPreparedQuestionsTable;

  Future<bool> _preparedQuestionsTableExists() async {
    final cached = _hasPreparedQuestionsTable;
    if (cached != null) return cached;
    try {
      // Paramètres, pas de chaînes dans le SQL : DriftSqlReader refuse les
      // apostrophes (SQL-03). Sans cela, l'app croit la table absente.
      final rows = await _db.select(
        'SELECT 1 AS ok FROM sqlite_master '
        'WHERE type = ? AND name = ? LIMIT 1',
        ['table', 'prepared_questions'],
      );
      final ok = rows.isNotEmpty;
      _hasPreparedQuestionsTable = ok;
      return ok;
    } on Object {
      _hasPreparedQuestionsTable = false;
      return false;
    }
  }

  @override
  Future<List<PreparedQuestion>> preparedQuestions(String bookId) async {
    if (!await _preparedQuestionsTableExists()) return const [];
    try {
      final rows = await _db.select(
        'SELECT id, book_id, chapter, verse_start, verse_end, reference, '
        'difficulty, type, prompt, passage_hint, payload_json, explanation, '
        'tags_json FROM prepared_questions WHERE book_id = ? ORDER BY id',
        [bookId],
      );
      return [for (final r in rows) PreparedQuestion.fromSqlRow(r)];
    } on Object {
      // Schéma partiel / lecture impossible : fallback générateur.
      _hasPreparedQuestionsTable = false;
      return const [];
    }
  }

  static Testament _testament(Object? id) => switch (id) {
    'AT' => Testament.oldTestament,
    'NT' => Testament.newTestament,
    _ => throw FormatException('testament inconnu : $id'),
  };

  static Book _book(Map<String, Object?> r) => Book(
    id: r['id'] as String,
    rank: r['rang'] as int,
    shortName: r['nom_court'] as String,
    longName: r['nom_long'] as String,
    nominalForm: r['forme_nominale'] as String,
    genitiveForm: r['forme_genitive'] as String,
    testament: _testament(r['testament_id']),
    categoryId: r['category_id'] as String,
    chapterCount: r['nb_chapitres'] as int,
    levelCount: r['nb_niveaux'] as int,
    hasTierB: r['palier_b'] == 1,
  );

  static Verse _verse(Map<String, Object?> r) => Verse(
    id: r['id'] as String,
    bookId: r['book_id'] as String,
    chapter: r['chapter'] as int,
    number: r['number'] as int,
    text: r['text'] as String,
    normalizedText: r['text_norm'] as String,
  );

  static VerseAnnotation _annotation(Map<String, Object?> r) => VerseAnnotation(
    verseId: r['verse_id'] as String,
    eligible: r['eligible'] == 1,
    exclusionReason: r['exclusion_reason'] as String?,
    maskableWords: _maskableWords(
      jsonDecode(r['maskable_json'] as String) as List<dynamic>,
    ),
    notoriety: (r['notoriety'] as num).toDouble(),
    difficulty: (r['difficulty'] as num).toDouble(),
    level: r['level'] as int?,
    sensitiveOutOfContext: r['sensitive'] == 1,
    // Colonne absente d'un corpus construit avant LUM-110 : rien d'écarté.
    excludedFromEpisode: r['hors_episode'] == 1,
  );

  /// Quatre entiers par mot (LUM-171), ou un objet par mot dans un corpus
  /// construit avant.
  static List<MaskableWord> _maskableWords(List<dynamic> json) => [
    if (json.isNotEmpty && json.first is int)
      for (var i = 0; i + 3 < json.length; i += 4)
        MaskableWord(
          start: json[i] as int,
          end: json[i + 1] as int,
          category: switch (json[i + 2]) {
            1 => MaskableCategory.properName,
            2 => MaskableCategory.divineTitle,
            3 => MaskableCategory.number,
            _ => MaskableCategory.other,
          },
          score: (json[i + 3] as int) / 100,
        )
    else
      for (final m in json)
        if (m case {
          'd': final int d,
          'f': final int f,
          'c': final String c,
          's': final num s,
        })
          MaskableWord(
            start: d,
            end: f,
            category: switch (c) {
              'nom_propre' => MaskableCategory.properName,
              'titre_divin' => MaskableCategory.divineTitle,
              _ => MaskableCategory.other,
            },
            score: s.toDouble(),
          ),
  ];
}
