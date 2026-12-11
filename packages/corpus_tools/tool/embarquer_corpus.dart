// Copie build/corpus.sqlite + build/manifest.json vers
// apps/mobile/assets/corpus/ (corpus plein, LUM-016).
//
// Prérequis : `dart run corpus_tools build [--check]` depuis
// packages/corpus_tools.
//
// Usage :
//   dart run tool/embarquer_corpus.dart
import 'dart:io';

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
  final destSqlite = File(p.join(destDir.path, 'corpus.sqlite'));
  final destManifeste = File(p.join(destDir.path, 'manifest.json'));
  source.copySync(destSqlite.path);
  manifeste.copySync(destManifeste.path);

  final octets = destSqlite.readAsBytesSync();
  final sha = sha256.convert(octets).toString();
  stdout.writeln(
    'Embarqué : ${p.relative(destSqlite.path, from: racine.path)} '
    '(${octets.length} octets, SHA-256 $sha).',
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
