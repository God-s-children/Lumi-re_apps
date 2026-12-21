// LUM-062 : noms propres et noms voisins, sur le vrai lexique
// (data/lexiques/noms_propres.yaml, sans les entrées a_verifier).
@TestOn('vm')
library;

import 'package:domain/domain.dart';
import 'package:test/test.dart';

import '../support/lexicon_loader.dart';

void main() {
  late ProperNameLexicon lexique;
  setUpAll(() => lexique = ProperNameLexicon(loadProperNames()));

  test('le lexique contient bien les noms des critères', () {
    for (final n in ['abram', 'abraham', 'saul', 'marie', 'jerusalem']) {
      expect(lexique.isProperName(n), isTrue, reason: n);
    }
    // « Marthe » (Luc 10:38) a été confirmée à la relecture (LUM-022).
    expect(lexique.isProperName('marthe'), isTrue);
    // « Heureux », mot courant pris pour un nom au premier jet, a été rejeté
    // à la relecture (LUM-022) : il n'est pas un nom propre.
    expect(lexique.isProperName('heureux'), isFalse);
  });

  group('critères du ticket', () {
    test('« Abram » refusé quand « Abraham » est attendu', () {
      expect(lexique.accepts('Abram', ['Abraham']), isFalse);
    });

    test('« Abram » accepté quand le texte dit Abram', () {
      expect(lexique.accepts('Abram', ['Abram']), isTrue);
      expect(lexique.accepts('Abraham', ['Abram']), isFalse);
    });

    test('« Saul » refusé quand « Saül » est attendu, et inversement', () {
      expect(lexique.accepts('Saul', ['Saül']), isFalse);
      expect(lexique.accepts('Saül', ['Saul']), isFalse);
      expect(lexique.accepts('Saül', ['Saül']), isTrue);
      expect(lexique.accepts('SAÜL', ['Saül']), isTrue);
      expect(lexique.accepts('Saul', ['Saul']), isTrue);
    });

    test('« Marthe » refusée quand « Marie » est attendue', () {
      // Deux fautes d'écart : refusée, même si « Marthe » est un nom propre.
      expect(lexique.accepts('Marthe', ['Marie']), isFalse);
      expect(lexique.accepts('Marie', ['Marthe']), isFalse);
      // Et par la règle anti-confusion une fois qu'elle le sera.
      final avecMarthe = ProperNameLexicon([
        ...loadProperNames(),
        const ProperName(
          normalizedForm: 'marthe',
          canonicalForm: 'Marthe',
          type: 'personne',
        ),
      ]);
      expect(avecMarthe.check('Marthe', ['Marie']).accepted, isFalse);
      expect(avecMarthe.accepts('Marthe', ['Marthe']), isTrue);
    });

    test('« Jerusalem », sans accent, accepté pour « Jérusalem »', () {
      expect(lexique.accepts('Jerusalem', ['Jérusalem']), isTrue);
      expect(lexique.accepts('jérusalem', ['Jérusalem']), isTrue);
    });
  });

  group('une faute au plus, quelle que soit la sévérité', () {
    test('une faute sur un nom long : acceptée', () {
      expect(lexique.accepts('Jérusalme', ['Jérusalem']), isTrue);
    });

    test('deux fautes : refusées', () {
      expect(lexique.accepts('Jrusalme', ['Jérusalem']), isFalse);
    });

    test('les accents ne comptent pas comme des fautes', () {
      expect(lexique.accepts('Esaie', ['Ésaïe']), isTrue);
      expect(lexique.accepts('Moise', ['Moïse']), isTrue);
    });

    test('les variantes du nom attendu sont acceptées sans faute', () {
      final avecVariante = ProperNameLexicon([
        const ProperName(
          normalizedForm: 'nebucadnetsar',
          canonicalForm: 'Nebucadnetsar',
          type: 'personne',
        ),
        const ProperName(
          normalizedForm: 'nabuchodonosor',
          canonicalForm: 'Nebucadnetsar',
          type: 'personne',
        ),
      ]);
      expect(avecVariante.accepts('Nabuchodonosor', ['Nebucadnetsar']), isTrue);
      // Relecture d'Elie (#167) : le verset porte la variante, l'utilisateur
      // tape la forme de référence.
      expect(avecVariante.accepts('Nebucadnetsar', ['Nabuchodonosor']), isTrue);
      expect(
        avecVariante.accepts('Nabuchodonosor', ['Nabuchodonosor']),
        isTrue,
      );
      // Une faute reste tolérée sur la forme de référence.
      expect(avecVariante.accepts('Nebucadnetzar', ['Nabuchodonosor']), isTrue);
    });

    test('une variante partagée par deux noms ne les confond pas', () {
      // « saul » est la forme sans accents de Saul et de Saül : la forme
      // attendue « Saül » ne fait pas accepter « Saul », même via les
      // variantes.
      final homographes = ProperNameLexicon([
        const ProperName(
          normalizedForm: 'saul',
          canonicalForm: 'Saul',
          type: 'personne',
        ),
        const ProperName(
          normalizedForm: 'saul',
          canonicalForm: 'Saül',
          type: 'personne',
        ),
      ]);
      expect(homographes.accepts('Saul', ['Saül']), isFalse);
      expect(homographes.accepts('Saül', ['Saul']), isFalse);
      expect(homographes.accepts('Saül', ['Saül']), isTrue);
    });

    test('la raison du refus est donnée', () {
      expect(lexique.check('Abram', ['Abraham']).reason, isNotNull);
      expect(lexique.check('Abraham', ['Abraham']).reason, isNull);
    });
  });

  test('20 paires de noms voisins extraites du lexique', () {
    // Noms distincts à une faute l'un de l'autre (sans accents), pris dans
    // l'ordre alphabétique : chacun est refusé quand l'autre est attendu.
    final noms = {
      for (final e in loadProperNames())
        if (!e.normalizedForm.contains(' '))
          e.canonicalForm: normaliser(e.canonicalForm),
    };
    final tries = noms.keys.toList()..sort();
    final paires = <(String, String)>[];
    for (var i = 0; i < tries.length && paires.length < 20; i++) {
      for (var k = i + 1; k < tries.length && paires.length < 20; k++) {
        final a = tries[i];
        final b = tries[k];
        if (noms[a] != noms[b] && typoDistance(noms[a]!, noms[b]!) == 1) {
          paires.add((a, b));
        }
      }
    }
    expect(paires, hasLength(20));
    for (final (a, b) in paires) {
      expect(lexique.accepts(b, [a]), isFalse, reason: '$b pour $a');
      expect(lexique.accepts(a, [b]), isFalse, reason: '$a pour $b');
      expect(lexique.accepts(a, [a]), isTrue, reason: '$a pour $a');
    }
  });
}
