// LUM-061 : distance de Damerau-Levenshtein (alignement de chaînes optimal).
import 'dart:math';

import 'package:domain/domain.dart';
import 'package:test/test.dart';

void main() {
  test('exemples du ticket', () {
    expect(typoDistance('moise', 'mosie'), 1); // inversion
    expect(typoDistance('abraham', 'abram'), 2);
  });

  test('distance nulle sur des mots identiques', () {
    for (final m in ['', 'a', 'jesus', 'jerusalem']) {
      expect(typoDistance(m, m), 0);
    }
  });

  test('une opération de chaque sorte', () {
    expect(typoDistance('vent', 'vents'), 1); // insertion
    expect(typoDistance('vents', 'vent'), 1); // suppression
    expect(typoDistance('vent', 'dent'), 1); // remplacement
    expect(typoDistance('calme', 'clame'), 1); // inversion de voisines
  });

  test('chaînes vides', () {
    expect(typoDistance('', 'foi'), 3);
    expect(typoDistance('foi', ''), 3);
  });

  test('alignement optimal : une lettre n\'est pas modifiée deux fois', () {
    // Damerau complet donnerait 2 ; l'alignement optimal donne 3.
    expect(typoDistance('ca', 'abc'), 3);
  });

  test('caractères Unicode comptés une fois', () {
    expect(typoDistance('é', 'e'), 1);
    expect(typoDistance('🙂', ''), 1);
  });

  test('symétrique et bornée (1 000 paires aléatoires)', () {
    final r = Random(1);
    String mot() => String.fromCharCodes([
      for (var i = 0; i < r.nextInt(9); i++) 97 + r.nextInt(5),
    ]);
    for (var i = 0; i < 1000; i++) {
      final a = mot();
      final b = mot();
      final d = typoDistance(a, b);
      expect(d, typoDistance(b, a), reason: '$a / $b');
      expect(d, lessThanOrEqualTo(max(a.length, b.length)));
      expect(d, greaterThanOrEqualTo((a.length - b.length).abs()));
      expect(d == 0, a == b);
    }
  });
}
