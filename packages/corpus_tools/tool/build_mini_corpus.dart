// LUM-008 : construit packages/domain/test/fixtures/mini_corpus_provisoire.sqlite
// à partir de mini_corpus_provisoire.sql. Le fichier .sqlite est versionné :
// l'application (LUM-091, LUM-092) et la progression (LUM-071) le lisent.
//
// Usage, depuis packages/corpus_tools : dart run tool/build_mini_corpus.dart
import 'dart:io';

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
}
