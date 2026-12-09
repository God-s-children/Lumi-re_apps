// LUM-042 : propriétés de melanger / entier (glados).
// Glados s'appuie sur dart:math Random, qui refuse max=0 sous JS.
@TestOn('vm')
library;

import 'package:domain/domain.dart';
import 'package:glados/glados.dart';

void main() {
  Glados(any.int).test('shuffle est une permutation', (seed) {
    final items = [for (var i = 0; i < 12; i++) i];
    final shuffled = Prng(seed).shuffle(items);
    expect(shuffled.toSet(), items.toSet());
    expect(shuffled, hasLength(items.length));
  });

  Glados2(any.int, any.intInRange(1, 1000)).test(
    'nextInt reste dans [0, max)',
    (seed, max) {
      final g = Prng(seed);
      for (var i = 0; i < 40; i++) {
        final v = g.nextInt(max);
        expect(v, greaterThanOrEqualTo(0));
        expect(v, lessThan(max));
      }
    },
  );
}
