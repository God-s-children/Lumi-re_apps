// LUM-050 : séries de découverte (GEN-04 à GEN-08).
library;

import 'package:domain/config/parametres.dart';
import 'package:domain/domain.dart';
import 'package:test/test.dart';

import 'discovery_fixture.dart';

void main() {
  group('déterminisme et structure', () {
    test('même entrée → même série', () async {
      final corpus = discoveryCorpus(gridRow: 1);
      final gen = DiscoverySeriesGenerator(corpus);
      final req = discoveryRequest(bookId: 'Demo', index: 3);
      final a = await gen.buildSeries(req);
      final b = await gen.buildSeries(req);
      expect(a, isNotNull);
      expect(a, b);
      expect(a!.questions, hasLength(seriesLengthForRow(1)));
    });

    test('aucun verset support en double (GEN-05)', () async {
      final corpus = discoveryCorpus(gridRow: 4, verseCount: 40);
      final gen = DiscoverySeriesGenerator(corpus);
      final series = await gen.buildSeries(
        discoveryRequest(bookId: 'Demo', index: 1),
      );
      expect(series, isNotNull);
      final supports = [
        for (final q in series!.questions) ...q.supportVerseIds,
      ];
      expect(supports.toSet(), hasLength(supports.length));
    });

    test('longueur = grille, plafonnée aux candidats', () async {
      final corpus = discoveryCorpus(gridRow: 2, verseCount: 11);
      final gen = DiscoverySeriesGenerator(corpus);
      final series = (await gen.buildSeries(discoveryRequest(bookId: 'Demo')))!;
      expect(series.questions, hasLength(11));
    });

    test('contexte forcé ≥ 2 pour verset sensible (GEN-07)', () async {
      final corpus = discoveryCorpus(
        gridRow: 6, // rayon 0 d'ordinaire
        sensitiveFirst: true,
        verseCount: 20,
      );
      final gen = DiscoverySeriesGenerator(corpus);
      // Cherche une série où le verset sensible apparaît.
      Series? found;
      for (var i = 0; i < 40; i++) {
        final s = await gen.buildSeries(
          discoveryRequest(bookId: 'Demo', index: i),
        );
        if (s == null) continue;
        final hit = s.questions.any(
          (q) => q.supportVerseIds.contains('Demo.1.1'),
        );
        if (hit) {
          found = s;
          break;
        }
      }
      expect(found, isNotNull);
      final q = found!.questions.firstWhere(
        (q) => q.supportVerseIds.contains('Demo.1.1'),
      );
      expect(q.contextVerseIds.length, greaterThanOrEqualTo(2));
    });
  });

  test(
    'un texte présent dans deux chapitres : ni chapitre, ni épisode',
    () async {
      const repetes = {'Demo.1.1', 'Demo.2.1'};
      Future<(Set<PatternId> all, Set<PatternId> onRepetes)> patrons({
        required bool repeatedText,
      }) async {
        final all = <PatternId>{};
        final onRepetes = <PatternId>{};
        for (final row in [3, 7]) {
          final gen = DiscoverySeriesGenerator(
            discoveryCorpus(
              gridRow: row,
              verseCount: 12,
              repeatedText: repeatedText,
            ),
          );
          for (var i = 0; i < 200; i++) {
            final s = await gen.buildSeries(
              discoveryRequest(bookId: 'Demo', index: i),
            );
            for (final q in s?.questions ?? const <Question>[]) {
              all.add(q.patternId);
              if (repetes.contains(q.passageVerseId)) {
                onRepetes.add(q.patternId);
              }
            }
          }
        }
        return (all, onRepetes);
      }

      const interdits = {PatternId.chapter, PatternId.episode};
      final sansRep = await patrons(repeatedText: false);
      expect(sansRep.$1.intersection(interdits), isNotEmpty);
      final avecRep = await patrons(repeatedText: true);
      expect(avecRep.$2, isNotEmpty);
      expect(avecRep.$2.intersection(interdits), isEmpty);
    },
  );

  group('NiveauEpuise (GEN-04)', () {
    test('trop peu de candidats → null', () async {
      final corpus = discoveryCorpus(gridRow: 1, verseCount: 12);
      final gen = DiscoverySeriesGenerator(corpus);
      final verses = [
        for (final a in await corpus.levelAnnotations('Demo', 1)) a.verseId,
      ];
      final seen = verses.take(verses.length - 5).toList();
      final series = await gen.buildSeries(
        discoveryRequest(bookId: 'Demo', seenVerseIds: seen),
      );
      expect(series, isNull);
    });

    test('livre à un seul niveau : minimum 5', () async {
      final corpus = discoveryCorpus(
        gridRow: 3,
        levelCount: 1,
        verseCount: 8,
        hasTierB: false,
      );
      final gen = DiscoverySeriesGenerator(corpus);
      final series = await gen.buildSeries(discoveryRequest(bookId: 'Solo'));
      expect(series, isNotNull);
      expect(series!.questions.length, greaterThanOrEqualTo(5));
      expect(series.questions.length, lessThanOrEqualTo(seriesLengthForRow(3)));
      expect(series.questions.length, lessThanOrEqualTo(8));
    });
  });

  group('redistribution GEN-08', () {
    test('ligne 1 sans palier B : connaissance (suite/intrus) domine, '
        'trous plafonnés, chapitre rare', () async {
      final corpus = discoveryCorpus(
        gridRow: 1,
        hasTierB: false,
        verseCount: 40,
        chapterCount: 6,
      );
      final gen = DiscoverySeriesGenerator(corpus);
      var fill = 0;
      var chapter = 0;
      var ending = 0;
      var intruder = 0;
      var other = 0;
      const n = 200;
      for (var i = 0; i < n; i++) {
        final series = await gen.buildSeries(
          discoveryRequest(bookId: 'Solo', index: i),
        );
        expect(series, isNotNull, reason: 'série $i');
        var chaptersInSeries = 0;
        var fillsInSeries = 0;
        for (final q in series!.questions) {
          switch (q.patternId) {
            case PatternId.fillBlankChoice:
            case PatternId.fillBlankTyped:
              fill++;
              fillsInSeries++;
            case PatternId.chapter:
              chapter++;
              chaptersInSeries++;
            case PatternId.verseEnding:
              ending++;
            case PatternId.intruder:
              intruder++;
            default:
              other++;
          }
        }
        expect(chaptersInSeries, lessThanOrEqualTo(1));
        expect(
          fillsInSeries,
          lessThanOrEqualTo(maxFillBlanksPerSeries(series.questions.length)),
        );
      }
      final total = fill + chapter + ending + intruder + other;
      expect(total, greaterThan(0));
      // Les trous ne sont plus le cœur du quiz.
      expect(100.0 * fill / total, lessThan(25));
      expect(
        100.0 * ending / total + 100.0 * intruder / total,
        greaterThan(40),
      );
      expect(100.0 * chapter / total, lessThan(15));
    });
  });

  group('plafond textes à trous', () {
    for (var row = 1; row <= 10; row++) {
      test('ligne $row : ≤ plafond', () async {
        final corpus = discoveryCorpus(
          gridRow: row,
          verseCount: 40,
          hasTierB: true,
          chapterCount: 6,
        );
        final gen = DiscoverySeriesGenerator(corpus);
        final series = (await gen.buildSeries(
          discoveryRequest(bookId: 'Demo', index: row),
        ))!;
        final fills = series.questions
            .where((q) => q.patternId.hasBlanks)
            .toList();
        expect(
          fills.length,
          lessThanOrEqualTo(maxFillBlanksPerSeries(series.questions.length)),
        );
      });
    }
  });
}
