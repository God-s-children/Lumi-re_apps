// LUM-026 : score de difficulté des versets.
import 'package:corpus_tools/annotation/difficulte.dart';
import 'package:corpus_tools/annotation/eligibilite.dart';
import 'package:domain/config/parametres.dart';
import 'package:test/test.dart';

StatutEligibilite statut(int mots, int noms) => StatutEligibilite(
  eligible: true,
  motif: null,
  motsPorteurs: mots,
  nomsPropres: noms,
);

void main() {
  final grille = [0.0, 0.1, 0.25, 0.5, 0.75, 0.9, 1.0];

  group('paramètres', () {
    test('les poids de parametres.dart sont valides', () {
      expect(diffPoidsNotoriete, 0.6);
      expect(diffPoidsLongueur, 0.25);
      expect(diffPoidsNoms, 0.15);
      expect(PoidsDifficulte.parametres.verifier, returnsNormally);
    });

    test('refuse des poids négatifs ou de somme différente de 1', () {
      for (final p in const [
        PoidsDifficulte(notoriete: 0.6, longueur: 0.25, noms: 0.25),
        PoidsDifficulte(notoriete: 1.2, longueur: -0.1, noms: -0.1),
      ]) {
        expect(
          () => difficulte(
            notoriete: 0.5,
            longueur: 0.5,
            densiteNomsPropres: 0.5,
            poids: p,
          ),
          throwsArgumentError,
        );
      }
    });

    test("d'autres poids changent le score sans changer le code", () {
      const p = PoidsDifficulte(notoriete: 1, longueur: 0, noms: 0);
      expect(
        difficulte(
          notoriete: 0.3,
          longueur: 1,
          densiteNomsPropres: 1,
          poids: p,
        ),
        closeTo(0.7, 1e-12),
      );
    });
  });

  group('bornes', () {
    test('0 pour le verset le plus facile, 1 pour le plus difficile', () {
      expect(difficulte(notoriete: 1, longueur: 0, densiteNomsPropres: 0), 0);
      expect(
        difficulte(notoriete: 0, longueur: 1, densiteNomsPropres: 1),
        closeTo(1, 1e-12),
      );
    });

    test('toujours entre 0 et 1', () {
      for (final n in grille) {
        for (final l in grille) {
          for (final d in grille) {
            final s = difficulte(
              notoriete: n,
              longueur: l,
              densiteNomsPropres: d,
            );
            expect(s, inInclusiveRange(0, 1));
          }
        }
      }
    });

    test('refuse une composante hors de [0, 1]', () {
      expect(
        () => difficulte(notoriete: 1.1, longueur: 0, densiteNomsPropres: 0),
        throwsArgumentError,
      );
      expect(
        () => difficulte(notoriete: 0, longueur: -0.1, densiteNomsPropres: 0),
        throwsArgumentError,
      );
      expect(
        () => difficulte(
          notoriete: 0,
          longueur: 0,
          densiteNomsPropres: double.nan,
        ),
        throwsArgumentError,
      );
    });
  });

  group('monotonie', () {
    test('plus de notoriété donne moins de difficulté', () {
      for (final l in grille) {
        for (final d in grille) {
          for (var i = 1; i < grille.length; i++) {
            final avant = difficulte(
              notoriete: grille[i - 1],
              longueur: l,
              densiteNomsPropres: d,
            );
            final apres = difficulte(
              notoriete: grille[i],
              longueur: l,
              densiteNomsPropres: d,
            );
            expect(apres, lessThan(avant));
          }
        }
      }
    });

    test('plus long ou plus de noms propres donne plus de difficulté', () {
      for (var i = 1; i < grille.length; i++) {
        expect(
          difficulte(
            notoriete: 0.5,
            longueur: grille[i],
            densiteNomsPropres: 0.2,
          ),
          greaterThan(
            difficulte(
              notoriete: 0.5,
              longueur: grille[i - 1],
              densiteNomsPropres: 0.2,
            ),
          ),
        );
        expect(
          difficulte(
            notoriete: 0.5,
            longueur: 0.2,
            densiteNomsPropres: grille[i],
          ),
          greaterThan(
            difficulte(
              notoriete: 0.5,
              longueur: 0.2,
              densiteNomsPropres: grille[i - 1],
            ),
          ),
        );
      }
    });
  });

  group('difficultes()', () {
    final statuts = {
      'Jude.1.1': statut(4, 2),
      'Jude.1.2': statut(8, 0),
      'Jude.1.3': statut(12, 0),
      'Obad.1.1': statut(6, 3),
    };

    test('longueur en centile par livre, densité de noms propres', () {
      final s = difficultes({
        'Jude.1.1': 0.5,
        'Jude.1.2': 0.5,
        'Jude.1.3': 0.5,
        'Obad.1.1': 1,
      }, statuts);
      // Jude.1.1 : le plus court (0), densité 0,5.
      expect(s['Jude.1.1'], closeTo(0.6 * 0.5 + 0.15 * 0.5, 1e-12));
      // Jude.1.2 : longueur médiane (0,5), aucun nom propre.
      expect(s['Jude.1.2'], closeTo(0.6 * 0.5 + 0.25 * 0.5, 1e-12));
      // Jude.1.3 : le plus long (1).
      expect(s['Jude.1.3'], closeTo(0.6 * 0.5 + 0.25, 1e-12));
      // Obad.1.1 : seul verset de son livre (longueur 1), densité 0,5.
      expect(s['Obad.1.1'], closeTo(0.25 + 0.15 * 0.5, 1e-12));
    });

    test('à longueur et noms égaux, le plus notoire est le plus facile', () {
      final s = difficultes(
        {'Jude.1.1': 0.9, 'Jude.1.2': 0.1},
        {'Jude.1.1': statut(8, 1), 'Jude.1.2': statut(8, 1)},
      );
      expect(s['Jude.1.1'], lessThan(s['Jude.1.2']!));
    });

    test('refuse un verset sans statut', () {
      expect(
        () => difficultes({'Jude.1.9': 0.5}, statuts),
        throwsArgumentError,
      );
    });
  });
}
