// LUM-050 : propriétés des séries de découverte.
// Glados : VM seulement (Random JS refuse max=0 au shrink).
@TestOn('vm')
library;

import 'package:domain/config/parametres.dart';
import 'package:domain/domain.dart';
import 'package:glados/glados.dart';

import '../series/discovery_fixture.dart';

void main() {
  final corpus = discoveryCorpus(gridRow: 1, verseCount: 35);
  final gen = DiscoverySeriesGenerator(corpus);
  late List<String> budget;

  setUpAll(() async {
    budget = [
      for (final a in await corpus.levelAnnotations('Demo', 1)) a.verseId,
    ];
  });

  Glados(any.intInRange(0, 200))
      .test('jamais de verset déjà vu ni hors budget', (index) async {
        final seenCount = index % 8;
        final seen = budget.take(seenCount).toList();
        final series = await gen.buildSeries(
          discoveryRequest(bookId: 'Demo', index: index, seenVerseIds: seen),
        );
        if (series == null) {
          expect(budget.length - seen.length, lessThan(seriesMinLength));
          return;
        }
        final seenSet = seen.toSet();
        final budgetSet = budget.toSet();
        for (final q in series.questions) {
          for (final id in q.supportVerseIds) {
            expect(seenSet.contains(id), isFalse, reason: id);
            expect(budgetSet.contains(id), isTrue, reason: id);
          }
        }
      });
}
