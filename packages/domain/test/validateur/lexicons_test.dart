// LUM-060 : les listes du validateur sont identiques aux lexiques de data/
// (LUM-020).
@TestOn('vm')
library;

import 'dart:io';

import 'package:domain/domain.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

Set<String> lire(String nom) => {
  for (final l in File(
    p.join('..', '..', 'data', 'lexiques', nom),
  ).readAsLinesSync())
    if (l.trim().isNotEmpty) l.trim(),
};

void main() {
  test('stopWords = data/lexiques/mots_vides.txt', () {
    final fichier = lire('mots_vides.txt');
    expect(stopWords.difference(fichier), isEmpty, reason: 'en trop ici');
    expect(fichier.difference(stopWords), isEmpty, reason: 'à ajouter ici');
  });

  test('negationWords = data/lexiques/negations.txt', () {
    expect(negationWords, lire('negations.txt'));
  });

  test('les négations de VAL-02', () {
    expect(negationWords, {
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
}
