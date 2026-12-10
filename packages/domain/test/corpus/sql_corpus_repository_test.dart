// LUM-008 : SqlCorpusRepository lit le mini-corpus provisoire, et ce qu'il
// renvoie pointe sur le texte exact des versets.
@TestOn('vm')
library;

import 'package:domain/domain.dart';
import 'package:domain/testing/testing.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:test/test.dart';

import '../support/sqlite3_reader.dart';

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
    // Deuxième appel : même instance mise en cache (audit PERF-03).
    expect(identical(await corpus.properNames(), noms), isTrue);
  });
}
