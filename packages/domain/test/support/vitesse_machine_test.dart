@TestOn('vm')
library;

import 'package:test/test.dart';

import 'vitesse_machine.dart';

void main() {
  const ref = temoinReferenceMicros;

  test('la limite suit une machine lente, jamais une machine rapide', () {
    expect(lenteurMachine(ref * 4, ci: false), 4);
    expect(lenteurMachine(ref, ci: false), 1);
    expect(lenteurMachine(ref ~/ 2, ci: false), 1);
  });

  test('un instant à part ne change pas la mesure', () {
    expect(mediane([50, 16, 52, 51, 400]), 51);
  });

  test('dans la CI, la limite ne bouge pas', () {
    expect(lenteurMachine(ref * 4, ci: true), 1);
  });
}
