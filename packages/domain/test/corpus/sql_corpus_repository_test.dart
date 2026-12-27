// LUM-008 : SqlCorpusRepository lit le mini-corpus provisoire, et ce qu'il
// renvoie pointe sur le texte exact des versets.
@TestOn('vm')
library;

import 'package:domain/domain.dart';
import 'package:domain/testing/testing.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:test/test.dart';

import '../support/sqlite3_reader.dart';

/// Retient les requêtes, pour demander ensuite leur plan à SQLite.
class _Espion implements SqlReader {
  _Espion(this._base);

  final SqlReader _base;
  final requetes = <(String, List<Object?>)>[];

  @override
  Future<List<Map<String, Object?>>> select(
    String sql, [
    List<Object?> arguments = const [],
  ]) {
    requetes.add((sql, arguments));
    return _base.select(sql, arguments);
  }
}

void main() {
  late Database db;
  late SqlCorpusRepository corpus;
  setUpAll(() {
    db = sqlite3.open(
      'test/fixtures/mini_corpus_provisoire.sqlite',
      mode: OpenMode.readOnly,
    );
    corpus = SqlCorpusRepository(Sqlite3Reader(db), checksum: 'abc');
  });
  tearDownAll(() => db.close());

  test('manifeste du mini-corpus', () async {
    final m = await corpus.manifest();
    expect(m.corpusVersion, 'mini-provisoire-1');
    expect(m.allocationVersion, 'mini-provisoire-1');
    expect(m.checksum, 'abc');
  });

  test('verset écarté de « De quel épisode ? », et corpus sans la colonne '
      '(LUM-110)', () async {
    final copie = sqlite3.openInMemory();
    addTearDown(copie.close);
    await db.backup(copie, nPage: -1).drain<void>();
    Future<bool> ecarte(String id) async => (await SqlCorpusRepository(
      Sqlite3Reader(copie),
      checksum: 'abc',
    ).annotation(id))!.excludedFromEpisode;

    copie.execute(
      'UPDATE verse_annotations SET hors_episode = 1 WHERE verse_id = ?',
      ['Mark.4.39'],
    );
    expect(await ecarte('Mark.4.39'), isTrue);
    expect(await ecarte('Mark.4.40'), isFalse);

    copie.execute('ALTER TABLE verse_annotations DROP COLUMN hors_episode');
    expect(await ecarte('Mark.4.39'), isFalse);
  });

  test('catégorie, livre et chapitres de Marc', () async {
    expect((await corpus.categories()).single.name, 'Évangiles');
    final marc = (await corpus.book('Mark'))!;
    expect(marc.shortName, 'Marc');
    expect(marc.genitiveForm, "de l'Évangile selon Marc");
    expect(marc.testament, Testament.newTestament);
    expect(marc.levelCount, 2);
    expect(marc.hasTierB, isTrue);
    expect(await corpus.books(), [marc]);
    expect(await corpus.book('Gen'), isNull);
    expect((await corpus.chapters('Mark')).map((c) => c.verseCount), [
      45,
      28,
      35,
      41,
    ]);
  });

  test('les versets d\'un niveau se cherchent dans le livre, pas dans toute '
      'la Bible (LUM-112)', () async {
    final espion = _Espion(Sqlite3Reader(db));
    await SqlCorpusRepository(
      espion,
      checksum: 'abc',
    ).levelAnnotations('Mark', 1);
    final (sql, parametres) = espion.requetes.single;
    final plan = [
      for (final r in db.select('EXPLAIN QUERY PLAN $sql', parametres))
        '${r['detail']}',
    ];
    // D'abord le livre, puis l'annotation de chaque verset.
    expect(plan.first, contains('(book_id=?)'));
    expect(plan[1], contains('(verse_id=?)'));
  });

  test('les mots masquables se lisent pareil dans l\'ancien format et dans le '
      'compact (LUM-171)', () async {
    Future<List<MaskableWord>> lire(String json) async {
      final copie = sqlite3.openInMemory();
      addTearDown(copie.close);
      await db.backup(copie, nPage: -1).drain<void>();
      copie.execute(
        'UPDATE verse_annotations SET maskable_json = ? WHERE verse_id = ?',
        [json, 'Mark.4.39'],
      );
      final annotation = await SqlCorpusRepository(
        Sqlite3Reader(copie),
        checksum: 'abc',
      ).annotation('Mark.4.39');
      return annotation!.maskableWords;
    }

    final compact = await lire('[0,4,1,537,9,14,2,300,30,38,0,46]');
    expect(compact, const [
      MaskableWord(
        start: 0,
        end: 4,
        category: MaskableCategory.properName,
        score: 5.37,
      ),
      MaskableWord(
        start: 9,
        end: 14,
        category: MaskableCategory.divineTitle,
        score: 3,
      ),
      MaskableWord(
        start: 30,
        end: 38,
        category: MaskableCategory.other,
        score: 0.46,
      ),
    ]);
    expect(
      await lire(
        '[{"d":0,"f":4,"c":"nom_propre","s":5.37},'
        '{"d":9,"f":14,"c":"titre_divin","s":3},'
        '{"d":30,"f":38,"c":"autre","s":0.46}]',
      ),
      compact,
    );
    expect(await lire('[]'), isEmpty);
  });

  test('versets de Marc 1 à 4, au même texte que les doublures', () async {
    final tous = [
      for (var c = 1; c <= 4; c++) ...await corpus.chapterVerses('Mark', c),
    ];
    expect(tous, hasLength(149));
    // Deux sources indépendantes (le vrai corpus et le lecteur USFM) donnent
    // le même texte exact.
    for (final v in markSampleVerses.where((v) => v.chapter <= 4)) {
      expect(await corpus.verse(v.id), v);
    }
    final choisis = await corpus.verses(['Mark.4.39', 'Mark.1.1', 'Inconnu']);
    expect(choisis.map((v) => v.id), ['Mark.1.1', 'Mark.4.39']);
    expect(await corpus.verse('Mark.5.1'), isNull);
    // Liste vide : pas de `IN ()` (audit SQL-02).
    expect(await corpus.verses(const []), isEmpty);
  });

  test(
    'deux niveaux, et des mots masquables qui sont des mots du texte',
    () async {
      final allocations = await corpus.levelAllocations('Mark');
      expect(allocations.map((a) => a.level), [1, 2]);
      var total = 0;
      for (final a in allocations) {
        final annotations = await corpus.levelAnnotations('Mark', a.level);
        expect(annotations, hasLength(a.verseCount));
        total += annotations.length;
        for (final an in annotations) {
          expect(an.eligible, isTrue);
          final texte = (await corpus.verse(an.verseId))!.text;
          for (final w in an.maskableWords) {
            final mot = texte.substring(w.start, w.end + 1);
            expect(mot, matches(RegExp(r"^[\p{L}\p{M}-]+$", unicode: true)));
          }
        }
      }
      final marc = (await corpus.book('Mark'))!;
      expect(total, lessThanOrEqualTo(149));
      expect(marc.levelCount, allocations.length);
    },
  );

  test('palier B : positions exactes et citations exactes', () async {
    final textes = {
      for (var c = 1; c <= 4; c++)
        for (final v in await corpus.chapterVerses('Mark', c)) v.id: v.text,
    };
    expect(await corpus.entities('Mark'), hasLength(3));
    for (final m in await corpus.mentions('Mark')) {
      expect(textes[m.verseId]!.substring(m.start, m.end + 1), m.form);
    }
    final paroles = await corpus.speakers('Mark');
    expect(paroles, hasLength(2));
    expect(
      paroles.map((s) => textes[s.verseId]!.substring(s.start, s.end + 1)),
      contains('Silence! Tais-toi!'),
    );
    final evenements = await corpus.storyEvents('Mark');
    expect(evenements.map((e) => e.rank), [1, 2, 3, 4]);
    for (final e in evenements) {
      expect(textes[e.keyVerseId], contains(e.label));
      expect(e.verseIds, [e.keyVerseId]);
    }
    final pericopes = await corpus.pericopes('Mark');
    expect(pericopes.map((p) => p.title), contains('La tempête apaisée'));
    expect(pericopes.first.firstVerseId, 'Mark.1.1');
  });

  test('lexique des noms propres de ces chapitres', () async {
    final noms = await corpus.properNames();
    expect(noms.map((n) => n.normalizedForm), contains('jesus'));
    expect(noms.map((n) => n.canonicalForm), contains('Lévi'));
    expect(
      noms.where((n) => n.normalizedForm == 'saul').map((n) => n.canonicalForm),
      containsAll(['Saul', 'Saül']),
    );
    // Deuxième appel : même instance mise en cache (audit PERF-03).
    expect(identical(await corpus.properNames(), noms), isTrue);
  });

  group('banque d\'encouragements publiée (LUM-098)', () {
    test('vide tant qu\'aucun message n\'est relu', () async {
      expect(await corpus.encouragements(), isEmpty);
    });

    test('relit les colonnes écrites par corpus_tools build', () async {
      final mem = sqlite3.openInMemory()
        ..execute(
          'CREATE TABLE encouragements (id TEXT PRIMARY KEY, '
          'evenement TEXT NOT NULL, conditions_json TEXT NOT NULL, '
          'texte TEXT NOT NULL)',
        )
        ..execute('INSERT INTO encouragements VALUES (?, ?, ?, ?)', [
          'coverage_milestone_02',
          'coverage_milestone',
          '{"milestone":50}',
          'La moitié de {livre.formeNominale} !',
        ])
        ..execute('INSERT INTO encouragements VALUES (?, ?, ?, ?)', [
          'series_passed_01',
          'series_passed',
          '{"score_min":0.8,"level_max":3}',
          'Série validée.',
        ]);
      addTearDown(mem.close);
      final banque = await SqlCorpusRepository(Sqlite3Reader(mem))
          .encouragements();
      expect(banque.map((m) => m.id), [
        'coverage_milestone_02',
        'series_passed_01',
      ]);
      expect(banque[0].trigger, EncouragementTrigger.coverageMilestone);
      expect(banque[0].conditions.milestone, 50);
      expect(banque[0].text, 'La moitié de {livre.formeNominale} !');
      expect(banque[1].conditions.scoreMin, 0.8);
      expect(banque[1].conditions.levelMax, 3);
      expect(banque.every((m) => m.active), isTrue);
      final engine = BankEncouragementEngine.published(banque);
      expect(engine.hasMessagesFor(EncouragementTrigger.seriesPassed), isTrue);
    });
  });

  group('banque d\'encouragements publiée (LUM-098)', () {
    test('vide tant qu\'aucun message n\'est relu', () async {
      expect(await corpus.encouragements(), isEmpty);
    });

    test('relit les colonnes écrites par corpus_tools build', () async {
      final mem = sqlite3.openInMemory()
        ..execute(
          'CREATE TABLE encouragements (id TEXT PRIMARY KEY, '
          'evenement TEXT NOT NULL, conditions_json TEXT NOT NULL, '
          'texte TEXT NOT NULL)',
        )
        ..execute('INSERT INTO encouragements VALUES (?, ?, ?, ?)', [
          'coverage_milestone_02',
          'coverage_milestone',
          '{"milestone":50}',
          'La moitié de {livre.formeNominale} !',
        ])
        ..execute('INSERT INTO encouragements VALUES (?, ?, ?, ?)', [
          'series_passed_01',
          'series_passed',
          '{"score_min":0.8,"level_max":3}',
          'Série validée.',
        ]);
      addTearDown(mem.close);
      final banque = await SqlCorpusRepository(Sqlite3Reader(mem))
          .encouragements();
      expect(banque.map((m) => m.id), [
        'coverage_milestone_02',
        'series_passed_01',
      ]);
      expect(banque[0].trigger, EncouragementTrigger.coverageMilestone);
      expect(banque[0].conditions.milestone, 50);
      expect(banque[0].text, 'La moitié de {livre.formeNominale} !');
      expect(banque[1].conditions.scoreMin, 0.8);
      expect(banque[1].conditions.levelMax, 3);
      expect(banque.every((m) => m.active), isTrue);
      final engine = BankEncouragementEngine.published(banque);
      expect(engine.hasMessagesFor(EncouragementTrigger.seriesPassed), isTrue);
    });
  });
}
