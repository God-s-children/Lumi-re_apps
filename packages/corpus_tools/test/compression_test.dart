// CORP-09 : le corpus est embarqué compressé en gzip (corpus.sqlite.gz).
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:corpus_tools/corpus/compression.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

void main() {
  // Des octets qui se compressent comme une base : du texte répété, et un
  // peu de hasard (graine fixe).
  final hasard = Random(7);
  final octets = Uint8List.fromList([
    for (var i = 0; i < 200000; i++)
      i % 5 == 0 ? hasard.nextInt(256) : 'Au commencement'.codeUnitAt(i % 15),
  ]);

  test('se décompresse en la base d’origine, octet pour octet', () {
    expect(gzip.decode(compresserCorpus(octets)), octets);
  });

  test('est plus petit que la base', () {
    expect(compresserCorpus(octets).length, lessThan(octets.length ~/ 2));
  });

  test('ne dépend ni de la date ni de la machine (en-tête gzip fixe)', () {
    final gz = compresserCorpus(octets);
    expect(gz.sublist(0, 3), [0x1f, 0x8b, 8], reason: 'gzip, deflate');
    expect(gz.sublist(4, 8), [0, 0, 0, 0], reason: 'pas de date');
    expect(gz[9], 0xff, reason: 'système « inconnu »');
    expect(compresserCorpus(octets), gz);
  });

  test('ecrireCorpusCompresse écrit le gzip et rend sa taille', () {
    final dossier = Directory.systemTemp.createTempSync('gz');
    addTearDown(() => dossier.deleteSync(recursive: true));
    final source = File(p.join(dossier.path, 'corpus.sqlite'))
      ..writeAsBytesSync(octets);
    final cible = File(p.join(dossier.path, nomCorpusCompresse));
    final taille = ecrireCorpusCompresse(source, cible);
    expect(cible.lengthSync(), taille);
    expect(gzip.decode(cible.readAsBytesSync()), octets);
  });
}
