// LUM-011 : les 66 livres de data/source/fraLSG/usfm/ sont lus sans erreur,
// et dix versets de référence sont comparés au texte d'eBible.org.
import 'dart:io';

import 'package:corpus_tools/usfm/raw_verse.dart';
import 'package:corpus_tools/usfm/usfm_parser.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

/// `dart test` s'exécute depuis packages/corpus_tools.
final String dossierUsfm = p.normalize(
  p.join(
    Directory.current.path,
    '..',
    '..',
    'data',
    'source',
    'fraLSG',
    'usfm',
  ),
);

/// Texte attendu, relevé dans les fichiers d'eBible.org du 30 octobre 2026.
const Map<String, String> versetsDeReference = {
  'GEN 1:1': 'Au commencement, Dieu créa les cieux et la terre.',
  'PSA 3:3':
      'Combien qui disent à mon sujet: Plus de salut pour lui auprès de '
      'Dieu! — Pause.',
  'PSA 23:1':
      'Cantique de David. L’Éternel est mon berger: je ne manquerai de rien.',
  'MAT 5:3':
      'Heureux les pauvres en esprit, car le royaume des cieux est à eux!',
  'MRK 1:1': 'Commencement de l’Évangile de Jésus-Christ, Fils de Dieu.',
  'JHN 1:1':
      'Au commencement était la Parole, et la Parole était avec Dieu, '
      'et la Parole était Dieu.',
  'JHN 3:16':
      'Car Dieu a tant aimé le monde qu’il a donné son Fils unique, '
      'afin que quiconque croit en lui ne périsse point, mais qu’il ait la vie '
      'éternelle.',
  'JHN 11:35': 'Jésus pleura.',
  'ROM 8:28':
      'Nous savons, du reste, que toutes choses concourent au bien de '
      'ceux qui aiment Dieu, de ceux qui sont appelés selon son dessein.',
  'REV 22:21': 'Que la grâce du Seigneur Jésus soit avec tous!',
};

void main() {
  final fichiers =
      Directory(dossierUsfm)
          .listSync()
          .whereType<File>()
          .where((f) => f.path.endsWith('.usfm'))
          .toList()
        ..sort((a, b) => a.path.compareTo(b.path));

  final versets = <RawVerse>[];
  var balisesVerset = 0;
  for (final fichier in fichiers) {
    versets.addAll(lireFichierUsfm(fichier));
    balisesVerset += RegExp(r'\\v ')
        .allMatches(fichier.readAsStringSync())
        .length;
  }
  final parReference = {
    for (final v in versets)
      '${v.livreUsfm} ${v.chapitre}:${v.verset}': v.texte,
  };

  test('les 66 livres sont lus sans erreur', () {
    expect(fichiers, hasLength(66));
    expect(versets.map((v) => v.livreUsfm).toSet(), hasLength(66));
  });

  test('chaque balise \\v donne un verset, sans doublon', () {
    expect(versets, hasLength(balisesVerset));
    expect(parReference, hasLength(versets.length));
  });

  test('aucune balise, attribut, note ni titre ne reste dans un verset', () {
    for (final v in versets) {
      expect(v.texte, isNot(contains(r'\')), reason: '$v');
      expect(v.texte, isNot(contains('|')), reason: '$v');
      expect(v.texte, isNot(contains('strong=')), reason: '$v');
    }
    // Titre de section et référence croisée de Marc 1 (fichier d'eBible.org).
    final marc = versets.where((v) => v.livreUsfm == 'MRK' && v.chapitre == 1);
    for (final v in marc) {
      expect(v.texte, isNot(contains('Prédication de Jean-Baptiste')));
      expect(v.texte, isNot(contains('Lu 3:1-18')));
    }
  });

  versetsDeReference.forEach((reference, attendu) {
    test(reference, () => expect(parReference[reference], attendu));
  });
}
