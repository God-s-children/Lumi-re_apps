// LUM-042 : même graine → même suite, sur la VM et dans Chrome (PR-5).
@Tags(['determinisme'])
library;

import 'package:domain/domain.dart';
import 'package:test/test.dart';

import 'prng_reference.dart';

void main() {
  test('10 000 nextUint32 identiques à la suite de référence', () {
    final g = Prng(0xC0FFEE);
    final got = [
      for (var i = 0; i < prngReferenceUint32.length; i++) g.nextUint32(),
    ];
    expect(got, prngReferenceUint32);
  });

  test('deux générateurs à la même graine restent synchrones', () {
    final a = Prng(42);
    final b = Prng(42);
    for (var i = 0; i < 200; i++) {
      expect(a.nextUint32(), b.nextUint32());
      expect(a.nextInt(17), b.nextInt(17));
    }
  });

  test('graines de série et de question stables (GEN-02)', () {
    expect(
      seriesSeed(
        profileId: 'p1',
        bookId: 'Mark',
        level: 1,
        kind: SeriesKind.discovery,
        index: 0,
      ),
      2479994251,
    );
    final s = seriesSeed(
      profileId: 'p1',
      bookId: 'Mark',
      level: 1,
      kind: SeriesKind.discovery,
      index: 0,
    );
    expect(questionSeed(s, 0), isNot(questionSeed(s, 1)));
    expect(
      seriesSeed(
        profileId: 'p1',
        bookId: 'Mark',
        level: 1,
        kind: SeriesKind.review,
        index: 0,
      ),
      isNot(s),
    );
  });

  test('χ² : nextInt(10) est uniforme sur 50 000 tirages', () {
    // 9 degrés de liberté, seuil 0,001 ≈ 27,88. On reste largement sous.
    const max = 10;
    const n = 50000;
    final g = Prng(0xA11CE);
    final counts = List<int>.filled(max, 0);
    for (var i = 0; i < n; i++) {
      counts[g.nextInt(max)]++;
    }
    final expected = n / max;
    var chi2 = 0.0;
    for (final c in counts) {
      final d = c - expected;
      chi2 += d * d / expected;
    }
    expect(chi2, lessThan(27.88), reason: 'counts=$counts χ²=$chi2');
  });

  test('nextInt reste dans [0, max) ; shuffle permute ; weightedIndex respecte les poids', () {
    final g = Prng(7);
    for (var i = 0; i < 1000; i++) {
      final v = g.nextInt(13);
      expect(v, inInclusiveRange(0, 12));
    }
    final shuffled = g.shuffle([1, 2, 3, 4, 5]);
    expect(shuffled.toSet(), {1, 2, 3, 4, 5});
    expect(shuffled, hasLength(5));

    final counts = List<int>.filled(3, 0);
    for (var i = 0; i < 3000; i++) {
      counts[g.weightedIndex(const [1, 0, 3])]++;
    }
    expect(counts[1], 0);
    expect(counts[2], greaterThan(counts[0]));
  });

  test('generatorVersion est non vide', () {
    expect(generatorVersion, isNotEmpty);
  });
}
