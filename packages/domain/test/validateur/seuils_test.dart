// LUM-061 : chaque cellule de la table 4.4, à chaque bord (4/5 et 8/9
// lettres).
import 'package:domain/domain.dart';
import 'package:test/test.dart';

void main() {
  // Mots attendus de 4, 5, 8 et 9 lettres.
  const quatre = 'pain';
  const cinq = 'calme';
  const huit = 'eternels';
  const neuf = 'serviteur';

  // Sévérité → tolérance pour 4, 5, 8 et 9 lettres (section 4.4).
  const table = {
    Severity.lenient: [0, 1, 1, 2],
    Severity.normal: [0, 1, 1, 1],
    Severity.strict: [0, 0, 0, 1],
  };

  test('les mots de test ont la bonne longueur', () {
    expect([quatre, cinq, huit, neuf].map((m) => m.length), [4, 5, 8, 9]);
  });

  for (final MapEntry(key: severite, value: attendus) in table.entries) {
    test('${severite.name} : ${attendus.join(' / ')}', () {
      expect(
        [quatre, cinq, huit, neuf].map((m) => typoTolerance(severite, m)),
        attendus,
      );
    });
  }

  test('accepté jusqu\'au seuil, refusé au-delà', () {
    // « calme » (5 lettres), une faute : accepté sauf en strict.
    expect(isWithinTolerance('clame', 'calme', Severity.lenient), isTrue);
    expect(isWithinTolerance('clame', 'calme', Severity.normal), isTrue);
    expect(isWithinTolerance('clame', 'calme', Severity.strict), isFalse);
    // « pain » (4 lettres) : aucune faute, à toutes les sévérités.
    for (final s in Severity.values) {
      expect(isWithinTolerance('pian', 'pain', s), isFalse);
      expect(isWithinTolerance('pain', 'pain', s), isTrue);
    }
    // « serviteur » (9 lettres), deux fautes : seulement en souple.
    expect(
      isWithinTolerance('servitueur', 'serviteur', Severity.lenient),
      isTrue,
    );
    expect(
      isWithinTolerance('srevitueur', 'serviteur', Severity.lenient),
      isTrue,
    );
    expect(
      isWithinTolerance('srevitueur', 'serviteur', Severity.normal),
      isFalse,
    );
    expect(
      isWithinTolerance('srevitueur', 'serviteur', Severity.strict),
      isFalse,
    );
  });

  test('critère de LUM-060 : « leternel » est à une faute d\'« eternel »', () {
    expect(typoDistance('leternel', 'eternel'), 1);
    expect(isWithinTolerance('leternel', 'eternel', Severity.normal), isTrue);
  });
}
