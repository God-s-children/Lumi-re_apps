// LUM-027 : allocation des versets par niveau.
import 'dart:io';

import 'package:corpus_tools/annotation/allocation.dart';
import 'package:corpus_tools/annotation/eligibilite.dart';
import 'package:corpus_tools/ids/verse_ids.dart';
import 'package:corpus_tools/integrity/integrite.dart';
import 'package:corpus_tools/lexiques/lexique.dart';
import 'package:corpus_tools/lexiques/noms_propres_lexique.dart';
import 'package:corpus_tools/usfm/usfm_parser.dart';
import 'package:domain/config/parametres.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

void main() {
  group('nombre de niveaux', () {
    test('clamp(floor(N / 30), 1, 10)', () {
      expect(versetsMinParNiveau, 30);
      for (final (n, attendu) in [
        (0, 1),
        (1, 1),
        (59, 1),
        (60, 2),
        (89, 2),
        (90, 3),
        (299, 9),
        (300, 10),
        (1500, 10),
      ]) {
        expect(nbNiveaux(n), attendu, reason: '$n versets éligibles');
      }
    });
  });

  group('ligne de grille', () {
    test('un seul niveau : GRILLE_LIVRE_UNIQUE', () {
      expect(grilleLivreUnique, 3);
      expect(ligneGrille(1, 1), 3);
    });

    test('10 niveaux : ligne = niveau', () {
      expect(
        [for (var i = 1; i <= 10; i++) ligneGrille(i, 10)],
        [for (var i = 1; i <= 10; i++) i],
      );
    });

    test('2, 3 et 4 niveaux : de la ligne 1 à la ligne 10', () {
      expect([ligneGrille(1, 2), ligneGrille(2, 2)], [1, 10]);
      // 1 + 1 × 9 / 2 = 5,5, arrondi à 6.
      expect([for (var i = 1; i <= 3; i++) ligneGrille(i, 3)], [1, 6, 10]);
      expect([for (var i = 1; i <= 4; i++) ligneGrille(i, 4)], [1, 4, 7, 10]);
    });

    test('refuse un niveau impossible', () {
      expect(() => ligneGrille(0, 3), throwsArgumentError);
      expect(() => ligneGrille(4, 3), throwsArgumentError);
      expect(() => ligneGrille(1, 11), throwsArgumentError);
    });
  });

  group('tranches', () {
    test('tailles égales à un près, les premières plus grandes', () {
      expect(taillesTranches(77, 2), [39, 38]);
      expect(taillesTranches(300, 10), List.filled(10, 30));
      expect(taillesTranches(305, 10), [
        31,
        31,
        31,
        31,
        31,
        30,
        30,
        30,
        30,
        30,
      ]);
      expect(taillesTranches(0, 1), [0]);
    });
  });

  group('allouerLivre', () {
    test('tri par difficulté, puis par ordre du verset', () {
      final niveaux = allouerLivre({
        for (var c = 1; c <= 20; c++)
          for (var v = 1; v <= 3; v++) 'Ruth.$c.$v': v == 1 ? 0.1 : 0.9,
      });
      expect(niveaux, hasLength(2));
      // Les 20 versets « v = 1 » sont les plus faciles, dans l'ordre des
      // chapitres (Ruth.2.1 avant Ruth.10.1, ce que l'ordre alphabétique
      // ne donnerait pas).
      expect(niveaux.first.versets.take(20), [
        for (var c = 1; c <= 20; c++) 'Ruth.$c.1',
      ]);
      expect(niveaux.first.niveau, 1);
      expect(niveaux.first.ligne, 1);
      expect(niveaux.last.ligne, 10);
    });

    test('déterministe, quel que soit l’ordre des entrées', () {
      final difficultes = {
        for (var k = 0; k < 250; k++)
          'Mark.${k ~/ 25 + 1}.${k % 25 + 1}': ((k * 37) % 101) / 100,
      };
      final inverse = Map.fromEntries(difficultes.entries.toList().reversed);
      final a = allouerLivre(difficultes);
      final b = allouerLivre(difficultes);
      final c = allouerLivre(inverse);
      List<List<String>> versets(List<NiveauAlloue> n) => [
        for (final x in n) x.versets,
      ];
      expect(versets(a), versets(b));
      expect(versets(a), versets(c));
      expect(a, hasLength(8));
    });

    test('refuse des versets de plusieurs livres', () {
      expect(
        () => allouerLivre({'Ruth.1.1': 0.5, 'Jude.1.1': 0.5}),
        throwsArgumentError,
      );
    });

    test('un livre sans verset éligible n’a pas de niveau', () {
      expect(allouerLivre({}), isEmpty);
    });
  });

  group('données réelles', () {
    final racine = trouverRacine(Directory.current);
    final data = p.join(racine.path, 'data');
    final regles = ReglesEligibilite(
      motsVides: lireLexique(File(p.join(data, 'lexiques', 'mots_vides.txt'))),
      negations: lireLexique(File(p.join(data, 'lexiques', 'negations.txt'))),
      nomsPropres: LexiqueNomsPropres.lire(
        File(p.join(data, 'lexiques', 'noms_propres.yaml')),
      ).formes.toSet(),
    );
    final versets = <(String, String)>[
      for (final f in Directory(
        p.join(data, 'source', 'fraLSG', 'usfm'),
      ).listSync().whereType<File>().where((f) => f.path.endsWith('.usfm')))
        for (final v in lireFichierUsfm(f)) (idDepuisRawVerse(v), v.texte),
    ];
    final statuts = regles.evaluerTout(
      versets,
      derogations: lireDerogations(
        File(p.join(data, 'regles', 'derogations_eligibilite.yaml')),
      ),
    );
    final eligibles = [
      for (final MapEntry(:key, :value) in statuts.entries)
        if (value.eligible) key,
    ];
    // La difficulté ne change pas le nombre de niveaux ni la taille des
    // tranches : une valeur constante suffit ici.
    final allocation = allouerTout({for (final id in eligibles) id: 0.5});

    test('Genèse et Marc : 10 niveaux ; Ruth : 2 ; petits livres : 1', () {
      expect(allocation['Gen'], hasLength(10));
      expect(allocation['Mark'], hasLength(10));
      expect(allocation['Ruth'], hasLength(2));
      for (final livre in ['2John', '3John', 'Obad', 'Phlm', 'Jude']) {
        expect(allocation[livre], hasLength(1), reason: livre);
        expect(allocation[livre]!.single.ligne, 3, reason: livre);
      }
    });

    test('la somme des tranches est le nombre de versets éligibles', () {
      final parVerset = niveauParVerset(allocation);
      expect(parVerset.length, eligibles.length);
      expect(parVerset.keys.toSet(), eligibles.toSet());
      for (final niveaux in allocation.values) {
        final tailles = [for (final n in niveaux) n.versets.length];
        expect(
          tailles.reduce((a, b) => a > b ? a : b) -
              tailles.reduce((a, b) => a < b ? a : b),
          lessThanOrEqualTo(1),
        );
      }
    });
  });
}
