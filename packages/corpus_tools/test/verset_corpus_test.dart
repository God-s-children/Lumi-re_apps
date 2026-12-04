// LUM-013 : texte affiché et texte normalisé des versets du corpus.
import 'dart:io';

import 'package:corpus_tools/text/verset_corpus.dart';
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

void main() {
  test('un verset garde son texte et reçoit sa forme normalisée', () {
    final v = versetCorpus(
      const RawVerse('EXO', 3, 14, 'Dieu dit à Moïse: Je suis celui qui suis.'),
    );
    expect(v.id, 'Exod.3.14');
    expect(v.ordre, 2003014);
    expect(v.texte, 'Dieu dit à Moïse: Je suis celui qui suis.');
    expect(v.texteNormalise, 'dieu dit a moise je suis celui qui suis');
  });

  test(
    'toute la Segond : texte en NFC, forme normalisée en a-z et chiffres',
    () {
      final fichiers = Directory(dossierUsfm)
          .listSync()
          .whereType<File>()
          .where((f) => f.path.endsWith('.usfm'))
          .toList();
      final forme = RegExp(r'^[a-z0-9]+( [a-z0-9]+)*$');
      var total = 0;
      for (final fichier in fichiers) {
        for (final brut in lireFichierUsfm(fichier)) {
          final v = versetCorpus(brut);
          expect(v.texte, brut.texte, reason: '${v.id} n’était pas en NFC');
          expect(forme.hasMatch(v.texteNormalise), isTrue, reason: v.id);
          total++;
        }
      }
      expect(total, 31170);
    },
  );
}
