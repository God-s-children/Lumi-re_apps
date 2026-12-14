// LUM-008 : construit packages/domain/test/fixtures/mini_corpus_provisoire.sqlite
// à partir de mini_corpus_provisoire.sql. Le fichier .sqlite est versionné :
// l'application (LUM-091, LUM-092) et la progression (LUM-071) le lisent.
// Le script en met aussi une copie compressée (corpus.sqlite.gz), avec son
// manifeste (même format que build/manifest.json, LUM-016), dans
// apps/mobile/assets/corpus/ : c'était le corpus embarqué dans
// l'application jusqu'à LUM-094. Il remplace le corpus plein.
//
// Usage, depuis packages/corpus_tools : dart run tool/build_mini_corpus.dart
import 'dart:convert';
import 'dart:io';

import 'package:corpus_tools/corpus/compression.dart';
import 'package:crypto/crypto.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart';

void main() {
  final fixtures = p.normalize(
    p.join(Directory.current.path, '..', 'domain', 'test', 'fixtures'),
  );
  final sql = File(p.join(fixtures, 'mini_corpus_provisoire.sql'));
  final sortie = File(p.join(fixtures, 'mini_corpus_provisoire.sqlite'));
  if (sortie.existsSync()) sortie.deleteSync();

  final db = sqlite3.open(sortie.path);
  try {
    db
      ..execute('PRAGMA foreign_keys = ON;')
      ..execute('BEGIN;')
      ..execute(sql.readAsStringSync())
      ..execute('COMMIT;');
    final violations = db.select('PRAGMA foreign_key_check;');
    if (violations.isNotEmpty) {
      throw StateError('Clés étrangères violées : ${violations.rows.take(5)}');
    }
    db.execute('VACUUM;');
  } finally {
    db.close();
  }
  stdout.writeln(
    '${p.basename(sortie.path)} écrit (${sortie.lengthSync()} octets).',
  );

  // Copie dans les assets de l'application, avec son manifeste.
  final assets = Directory(
    p.normalize(
      p.join(Directory.current.path, '..', '..', 'apps', 'mobile', 'assets'),
    ),
  );
  final dossier = Directory(p.join(assets.path, 'corpus'))
    ..createSync(recursive: true);
  final octets = sortie.readAsBytesSync();
  ecrireCorpusCompresse(sortie, File(p.join(dossier.path, nomCorpusCompresse)));
  final ancien = File(p.join(dossier.path, 'corpus.sqlite'));
  if (ancien.existsSync()) ancien.deleteSync();
  final lecture = sqlite3.open(sortie.path, mode: OpenMode.readOnly);
  final String version;
  final String allocation;
  final int livres, versets, eligibles;
  try {
    String meta(String cle) =>
        lecture
                .select('SELECT value FROM meta WHERE key = ?', [cle])
                .first
                .columnAt(0)
            as String;
    int compte(String sql) => lecture.select(sql).first.columnAt(0) as int;
    version = meta('corpus_version');
    allocation = meta('allocation_version');
    livres = compte('SELECT COUNT(*) FROM books');
    versets = compte('SELECT COUNT(*) FROM verses');
    eligibles = compte(
      'SELECT COUNT(*) FROM verse_annotations WHERE eligible = 1',
    );
  } finally {
    lecture.close();
  }
  final manifeste = {
    'corpus_version': version,
    'allocation_version': allocation,
    'sha256': sha256.convert(octets).toString(),
    'size': octets.length,
    'books': livres,
    'verses': versets,
    'eligible_verses': eligibles,
  };
  File(p.join(dossier.path, 'manifest.json')).writeAsStringSync(
    '${const JsonEncoder.withIndent('  ').convert(manifeste)}\n',
  );
  stdout.writeln('apps/mobile/assets/corpus/ écrit (corpus $version).');
}
