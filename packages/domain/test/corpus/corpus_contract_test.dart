// LUM-041 : la même batterie de contrat sur InMemoryCorpus et sur
// SqlCorpusRepository (mini_corpus.sqlite, Marc 1 à 4).
@TestOn('vm')
library;

import 'dart:io';

import 'package:domain/domain.dart';
import 'package:domain/testing/testing.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart';
import 'package:test/test.dart';

import '../support/sqlite3_reader.dart';

void main() {
  group('InMemoryCorpus.markSample', () {
    runCorpusContract(
      () async => InMemoryCorpus.markSample(),
      expectMarkChapters: const {1, 4},
      // L'échantillon n'a que quelques versets, pas Marc 1–4 entier.
      expectFullMark1to4: false,
    );
  });

  group('SqlCorpusRepository (mini_corpus.sqlite)', () {
    final fixture = File(p.join('test', 'fixtures', 'mini_corpus.sqlite'));
    late Database db;
    late SqlCorpusRepository corpus;

    setUpAll(() {
      expect(
        fixture.existsSync(),
        isTrue,
        reason:
            'Générer la fixture : cd packages/corpus_tools && '
            'dart run tool/build_fixture_mini_corpus.dart',
      );
      db = sqlite3.open(fixture.path, mode: OpenMode.readOnly);
      corpus = SqlCorpusRepository(Sqlite3Reader(db), checksum: 'fixture');
    });
    tearDownAll(() => db.close());

    runCorpusContract(
      () async => corpus,
      expectMarkChapters: const {1, 2, 3, 4},
      expectFullMark1to4: true,
    );
  });
}

/// Batterie commune aux deux implémentations de [CorpusRepository].
void runCorpusContract(
  Future<CorpusRepository> Function() create, {
  required Set<int> expectMarkChapters,
  required bool expectFullMark1to4,
}) {
  late CorpusRepository corpus;
  setUpAll(() async => corpus = await create());

  test('manifeste non vide', () async {
    final m = await corpus.manifest();
    expect(m.corpusVersion, isNotEmpty);
    expect(m.allocationVersion, isNotEmpty);
  });

  test('livre Marc présent, livre inconnu absent', () async {
    final marc = (await corpus.book('Mark'))!;
    expect(marc.shortName, 'Marc');
    expect(marc.id, 'Mark');
    expect(await corpus.book('Inconnu'), isNull);
    final livres = await corpus.books();
    expect(livres.map((b) => b.id), contains('Mark'));
    expect(livres, orderedEquals(List.of(livres)));
  });

  test('versets éligibles par livre, dans l’ordre, sans les autres', () async {
    final parLivre = await corpus.eligibleVerseIdsByBook();
    final marc = parLivre['Mark'] ?? const <String>[];
    expect(marc, isNotEmpty);
    var precedent = 0;
    for (final id in marc) {
      expect((await corpus.annotation(id))?.eligible, isTrue);
      final verset = (await corpus.verse(id))!;
      expect(verset.bookId, 'Mark');
      final ordre = verset.chapter * 1000 + verset.number;
      expect(ordre, greaterThan(precedent));
      precedent = ordre;
    }
  });

  test('chapitres dans l’ordre, versets d’un chapitre ordonnés', () async {
    final chapitres = await corpus.chapters('Mark');
    expect(chapitres.map((c) => c.number), containsAll(expectMarkChapters));
    final nums = chapitres.map((c) => c.number).toList();
    expect(nums, orderedEquals(List.of(nums)..sort()));
    for (final c in expectMarkChapters) {
      final versets = await corpus.chapterVerses('Mark', c);
      expect(versets, isNotEmpty);
      expect(
        versets.every((v) => v.bookId == 'Mark' && v.chapter == c),
        isTrue,
      );
      final numbers = versets.map((v) => v.number).toList();
      expect(numbers, orderedEquals(List.of(numbers)..sort()));
    }
  });

  test('verses() ignore les inconnus et garde l’ordre canonique', () async {
    final sample = await corpus.chapterVerses('Mark', expectMarkChapters.first);
    final a = sample.first.id;
    final b = sample.last.id;
    final choisis = await corpus.verses([b, a, 'Inconnu', a]);
    expect(choisis.map((v) => v.id).toList(), [a, b]);
  });

  test(
    'annotations : positions dans le texte, budget de niveau cohérent',
    () async {
      final allocations = await corpus.levelAllocations('Mark');
      expect(allocations, isNotEmpty);
      var totalEligible = 0;
      for (final a in allocations) {
        final annotations = await corpus.levelAnnotations('Mark', a.level);
        expect(annotations, hasLength(a.verseCount));
        totalEligible += annotations.length;
        for (final an in annotations) {
          expect(an.eligible, isTrue);
          expect(an.level, a.level);
          final texte = (await corpus.verse(an.verseId))!.text;
          for (final w in an.maskableWords) {
            expect(w.start, lessThanOrEqualTo(w.end));
            expect(w.end, lessThan(texte.length));
            final mot = texte.substring(w.start, w.end + 1);
            expect(mot, isNotEmpty);
          }
        }
      }
      expect(totalEligible, greaterThan(0));
    },
  );

  test(
    'identifiant de verset inconnu → null ; liste vide pour livre vide',
    () async {
      expect(await corpus.verse('Mark.99.1'), isNull);
      expect(await corpus.annotation('Mark.99.1'), isNull);
      expect(await corpus.chapterVerses('Mark', 99), isEmpty);
      expect(await corpus.entities('Gen'), isEmpty);
      expect(await corpus.mentions('Gen'), isEmpty);
      expect(await corpus.speakers('Gen'), isEmpty);
      expect(await corpus.storyEvents('Gen'), isEmpty);
      expect(await corpus.pericopes('Gen'), isEmpty);
    },
  );

  if (expectFullMark1to4) {
    test('Marc 1 à 4 : 149 versets (Segond)', () async {
      var total = 0;
      for (var c = 1; c <= 4; c++) {
        total += (await corpus.chapterVerses('Mark', c)).length;
      }
      expect(total, 149);
      expect(await corpus.verse('Mark.5.1'), isNull);
      final marc = (await corpus.book('Mark'))!;
      expect(marc.chapterCount, 4);
    });
  }
}
