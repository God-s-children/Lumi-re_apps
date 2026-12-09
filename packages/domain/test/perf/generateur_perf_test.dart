// LUM-053 : performance du générateur (GEN-10).
@Tags(['perf'])
library;

import 'package:domain/config/parametres.dart';
import 'package:domain/domain.dart';
import 'package:test/test.dart';

import '../series/discovery_fixture.dart';

void main() {
  late DiscoverySeriesGenerator gen;

  setUpAll(() {
    final corpus = discoveryCorpus(
      gridRow: 1,
      verseCount: 40,
      hasTierB: true,
      chapterCount: 6,
    );
    gen = DiscoverySeriesGenerator(corpus);
  });

  test('série de découverte < 300 ms, question < 50 ms (moyenne)', () async {
    // Warm-up (JIT / caches).
    await gen.buildSeries(discoveryRequest(bookId: 'Demo', index: 0));

    final samples = <SeriesPerfSample>[];
    for (var i = 1; i <= 20; i++) {
      final sample = await measureSeriesGeneration(
        gen,
        discoveryRequest(bookId: 'Demo', index: i),
      );
      expect(sample, isNotNull, reason: 'série $i');
      samples.add(sample!);
    }

    final worstSeries = samples
        .map((s) => s.elapsedMicros)
        .reduce((a, b) => a > b ? a : b);
    final worstPerQuestion = samples
        .map((s) => s.perQuestionMicros)
        .reduce((a, b) => a > b ? a : b);

    // Rapport pour docs/qualite/performances.md (CI VM / Chrome).
    // ignore: avoid_print
    print(
      'perf générateur : pire série=${(worstSeries / 1000).toStringAsFixed(1)} ms, '
      'pire moy/question=${(worstPerQuestion / 1000).toStringAsFixed(2)} ms '
      '(n=${samples.length})',
    );

    expect(
      worstSeries,
      lessThanOrEqualTo(maxSeriesGenerationMicros),
      reason: 'GEN-10 : série ≤ 300 ms',
    );
    expect(
      worstPerQuestion,
      lessThanOrEqualTo(maxQuestionGenerationMicros.toDouble()),
      reason: 'GEN-10 : question ≤ 50 ms',
    );
  });
}
