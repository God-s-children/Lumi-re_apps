// Embarque le corpus plein (LUM-016) dans apps/mobile/assets/corpus/ :
// build/corpus.sqlite compressé en gzip (corpus.sqlite.gz) et
// build/manifest.json, qui décrit la base décompressée. Supprime l'ancien
// corpus.sqlite non compressé s'il est encore là.
//
// Prérequis : `dart run corpus_tools build [--check]` depuis
// packages/corpus_tools.
//
// Usage :
//   dart run tool/embarquer_corpus.dart
import 'dart:io';

import 'package:corpus_tools/corpus/compression.dart';
import 'package:crypto/crypto.dart';
import 'package:path/path.dart' as p;

void main() {
  final racine = _racine(Directory.current);
  final source = File(p.join(racine.path, 'build', 'corpus.sqlite'));
  final manifeste = File(p.join(racine.path, 'build', 'manifest.json'));
  if (!source.existsSync() || !manifeste.existsSync()) {
    stderr.writeln(
      'build/corpus.sqlite ou build/manifest.json manquant : '
      'lancer d’abord `dart run corpus_tools build --check`.',
    );
    exitCode = 1;
    return;
  }
  final destDir = Directory(
    p.join(racine.path, 'apps', 'mobile', 'assets', 'corpus'),
  )..createSync(recursive: true);
  final destGz = File(p.join(destDir.path, nomCorpusCompresse));
  final destManifeste = File(p.join(destDir.path, 'manifest.json'));
  final taille = ecrireCorpusCompresse(source, destGz);
  manifeste.copySync(destManifeste.path);
  final ancien = File(p.join(destDir.path, 'corpus.sqlite'));
  if (ancien.existsSync()) ancien.deleteSync();

  final sha = sha256.convert(source.readAsBytesSync()).toString();
  stdout.writeln(
    'Embarqué : ${p.relative(destGz.path, from: racine.path)} '
    '($taille octets ; base de ${source.lengthSync()} octets, SHA-256 $sha).',
  );
}

Directory _racine(Directory depuis) {
  var d = depuis.absolute;
  while (true) {
    if (Directory(p.join(d.path, 'data')).existsSync() &&
        File(p.join(d.path, 'pubspec.yaml')).existsSync()) {
      return d;
    }
    final parent = d.parent;
    if (parent.path == d.path) {
      throw StateError('Racine du dépôt introuvable depuis ${depuis.path}');
    }
    d = parent;
  }
}
