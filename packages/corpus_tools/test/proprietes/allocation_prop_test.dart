// LUM-027 : propriétés de l'allocation, pour N entre 1 et 2 000 versets.
import 'dart:math';

import 'package:corpus_tools/annotation/allocation.dart';
import 'package:test/test.dart';

void main() {
  test('aucun verset perdu ni dupliqué, tranches égales à un près', () {
    for (var n = 1; n <= 2000; n++) {
      final hasard = Random(n);
      // Difficultés arrondies au centième : beaucoup d'ex aequo.
      final difficultes = {
        for (var k = 0; k < n; k++)
          'Gen.${k ~/ 50 + 1}.${k % 50 + 1}': hasard.nextInt(101) / 100,
      };
      final niveaux = allouerLivre(difficultes);
      final tous = [for (final x in niveaux) ...x.versets];

      expect(niveaux, hasLength(nbNiveaux(n)), reason: 'N = $n');
      expect(tous, hasLength(n), reason: 'N = $n');
      expect(tous.toSet(), difficultes.keys.toSet(), reason: 'N = $n');

      final tailles = [for (final x in niveaux) x.versets.length];
      expect(
        tailles.reduce(max) - tailles.reduce(min),
        lessThanOrEqualTo(1),
        reason: 'N = $n',
      );

      // Un niveau n'est jamais plus facile que le précédent.
      for (var i = 1; i < niveaux.length; i++) {
        final avant = niveaux[i - 1].versets.map((id) => difficultes[id]!);
        final apres = niveaux[i].versets.map((id) => difficultes[id]!);
        expect(avant.reduce(max), lessThanOrEqualTo(apres.reduce(min)));
      }
      // Numéros de niveau 1..n et lignes croissantes.
      expect(
        [for (final x in niveaux) x.niveau],
        [for (var i = 1; i <= niveaux.length; i++) i],
      );
      for (var i = 1; i < niveaux.length; i++) {
        expect(niveaux[i].ligne, greaterThan(niveaux[i - 1].ligne));
      }
    }
  });
}
