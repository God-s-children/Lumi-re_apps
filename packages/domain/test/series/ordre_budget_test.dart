// LUM-048 / LUM-050 : ORDRE ne sort pas du budget du niveau.
@TestOn('vm')
library;

import 'dart:io';

import 'package:domain/domain.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart';
import 'package:test/test.dart';

import '../support/sqlite3_reader.dart';

void main() {
  final fichier = File(p.join('..', '..', 'build', 'corpus.sqlite'));

  test(
    'Marc niveau 10 : la série se construit, ORDRE reste dans le budget',
    () async {
      final db = sqlite3.open(fichier.path, mode: OpenMode.readOnly);
      addTearDown(db.close);
      final corpus = SqlCorpusRepository(Sqlite3Reader(db), checksum: 'full');
      final gen = DiscoverySeriesGenerator(corpus);
      final budget = {
        for (final a in await corpus.levelAnnotations('Mark', 10)) a.verseId,
      };

      var seriesConstruites = 0;
      for (var i = 0; i < 12; i++) {
        final serie = await gen.buildSeries(
          SeriesRequest(
            seriesId: 'mark-10-$i',
            profileId: 'profil-1',
            bookId: 'Mark',
            level: 10,
            kind: SeriesKind.discovery,
            index: i,
          ),
        );
        if (serie == null) continue;
        seriesConstruites++;
        for (final q in serie.questions) {
          if (q.patternId != PatternId.order) continue;
          for (final id in q.supportVerseIds) {
            expect(budget.contains(id), isTrue, reason: id);
          }
          // Les événements qui complètent la question (#229) ne deviennent
          // pas « vus » : ils restent en contexte.
          expect(q.supportVerseIds, isNotEmpty);
          expect(
            (q.answerKey as OrderingAnswerKey).items,
            hasLength(q.supportVerseIds.length + q.contextVerseIds.length),
          );
        }
      }
      expect(seriesConstruites, greaterThan(0));
    },
    skip: fichier.existsSync()
        ? false
        : 'build/corpus.sqlite pas encore construit',
  );
}
