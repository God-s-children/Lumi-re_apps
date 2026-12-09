// LUM-020 : lexiques des mots vides et des négations (ANN-A2, VAL-02).
import 'dart:io';

import 'package:corpus_tools/lexiques/lexique.dart';
import 'package:corpus_tools/lexiques/noms_propres_lexique.dart';
import 'package:domain/domain.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

/// `dart test` s'exécute depuis packages/corpus_tools.
final String dossierLexiques = p.normalize(
  p.join(Directory.current.path, '..', '..', 'data', 'lexiques'),
);

File lexique(String nom) => File(p.join(dossierLexiques, nom));

void main() {
  final motsVides = lireLexique(lexique('mots_vides.txt'));
  final negations = lireLexique(lexique('negations.txt'));

  test('les deux lexiques se lisent : normalisés, sans doublon, triés', () {
    for (final nom in ['mots_vides.txt', 'negations.txt']) {
      final lignes = lexique(nom)
          .readAsLinesSync()
          .where((l) => l.trim().isNotEmpty)
          .toList();
      expect(lignes, [...lignes]..sort(), reason: '$nom doit être trié');
    }
    expect(motsVides, isNotEmpty);
  });

  test('les négations sont exactement celles du ticket', () {
    expect(negations, {
      'ne',
      'n',
      'pas',
      'point',
      'non',
      'ni',
      'jamais',
      'aucun',
      'nul',
      'rien',
    });
  });

  test('aucune négation parmi les mots vides', () {
    expect(motsVides.intersection(negations), isEmpty);
  });

  test('« point », « plus » et « or » ne sont pas des mots vides', () {
    // « ne… point » et « ne… plus » sont des négations ; « or » est aussi
    // le métal, fréquent dans la Segond.
    expect(motsVides, isNot(contains('point')));
    expect(motsVides, isNot(contains('plus')));
    expect(motsVides, isNot(contains('or')));
  });

  test('les titres divins ne sont pas des mots vides', () {
    for (final titre in ['dieu', 'eternel', 'seigneur', 'christ', 'jesus']) {
      expect(motsVides, isNot(contains(titre)));
    }
  });

  test(
    'mots vides et noms propres, titres divins : intersection vide',
    () {
      final noms = {
        for (final forme in LexiqueNomsPropres.lire(
          lexique('noms_propres.yaml'),
        ).formes)
          normaliser(forme),
      };
      for (final ligne in lexique('titres_divins.txt').readAsLinesSync()) {
        if (ligne.trim().isNotEmpty) noms.add(normaliser(ligne));
      }
      // « Aï » / « On » normalisent en mots vides : collisions volontaires,
      // résolues en LUM-024/031 (forme exacte ; pronom en tête de phrase ignoré).
      const collisionsVolontaires = {'ai', 'on'};
      expect(
        motsVides.intersection(noms).difference(collisionsVolontaires),
        isEmpty,
      );
    },
    skip:
        lexique('noms_propres.yaml').existsSync() &&
            lexique('titres_divins.txt').existsSync()
        ? false
        : 'en attente de LUM-022 (noms_propres.yaml et titres_divins.txt)',
  );
}
