// LUM-010 : la copie figée de la Segond 1910 (fraLSG) n'a pas changé.
//
// Le test recalcule la somme SHA-256 de chaque fichier de
// data/source/fraLSG/usfm/ et la compare à data/source/fraLSG/SHA256SUMS.
// Il vérifie aussi que les 66 livres du canon (décision D10) sont présents,
// reconnus par leur balise \id.
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

/// Les 66 livres du canon protestant (décision D10), en codes USFM.
final Set<String> livresCanon =
    ('GEN EXO LEV NUM DEU JOS JDG RUT 1SA 2SA 1KI 2KI 1CH 2CH EZR NEH EST '
            'JOB PSA PRO ECC SNG ISA JER LAM EZK DAN HOS JOL AMO OBA JON MIC '
            'NAM HAB ZEP HAG ZEC MAL MAT MRK LUK JHN ACT ROM 1CO 2CO GAL EPH '
            'PHP COL 1TH 2TH 1TI 2TI TIT PHM HEB JAS 1PE 2PE 1JN 2JN 3JN JUD '
            'REV')
        .split(' ')
        .toSet();

/// `dart test` s'exécute depuis packages/corpus_tools.
final String dossierSource = p.normalize(
  p.join(Directory.current.path, '..', '..', 'data', 'source', 'fraLSG'),
);

/// Lit SHA256SUMS (format de `sha256sum`) : chemin relatif -> somme.
Map<String, String> lireSommes() {
  final sommes = <String, String>{};
  final fichier = File(p.join(dossierSource, 'SHA256SUMS'));
  for (final ligne in fichier.readAsLinesSync()) {
    if (ligne.trim().isEmpty) continue;
    final match = RegExp(r'^([0-9a-f]{64}) [ *](.+)$').firstMatch(ligne);
    if (match == null) {
      fail('Ligne illisible dans SHA256SUMS : "$ligne"');
    }
    sommes[match.group(2)!] = match.group(1)!;
  }
  return sommes;
}

/// Fichiers présents dans usfm/, en chemins relatifs à data/source/fraLSG.
List<String> fichiersUsfm() {
  return Directory(p.join(dossierSource, 'usfm'))
      .listSync(recursive: true)
      .whereType<File>()
      .map(
        (f) =>
            p.posix.joinAll(p.split(p.relative(f.path, from: dossierSource))),
      )
      .toList()
    ..sort();
}

/// Code du livre lu dans la balise \id, ou null s'il n'y en a pas.
String? codeLivre(File fichier) {
  for (final ligne in fichier.readAsLinesSync()) {
    final texte = ligne.replaceFirst('﻿', '').trimLeft();
    if (texte.startsWith(r'\id ')) {
      return texte.substring(4).trim().split(RegExp(r'\s+')).first;
    }
  }
  return null;
}

void main() {
  test('SHA256SUMS existe et liste des fichiers', () {
    expect(File(p.join(dossierSource, 'SHA256SUMS')).existsSync(), isTrue);
    expect(lireSommes(), isNotEmpty);
  });

  test('chaque fichier a la somme SHA-256 attendue', () {
    lireSommes().forEach((chemin, attendue) {
      final fichier = File(p.join(dossierSource, chemin));
      expect(fichier.existsSync(), isTrue, reason: '$chemin manque');
      final calculee = sha256.convert(fichier.readAsBytesSync()).toString();
      expect(calculee, attendue, reason: '$chemin a changé');
    });
  });

  test("aucun fichier de usfm/ n'est absent de SHA256SUMS", () {
    final listes = lireSommes().keys.toSet();
    for (final chemin in fichiersUsfm()) {
      expect(listes, contains(chemin), reason: '$chemin non listé');
    }
  });

  test('les 66 livres du canon sont présents, une seule fois chacun', () {
    final trouves = <String>[];
    for (final chemin in fichiersUsfm()) {
      if (!chemin.toLowerCase().endsWith('.usfm')) continue;
      final code = codeLivre(File(p.join(dossierSource, chemin)));
      if (code != null && livresCanon.contains(code)) trouves.add(code);
    }
    expect(trouves.length, 66, reason: 'livres trouvés : $trouves');
    expect(trouves.toSet(), livresCanon);
  });
}
