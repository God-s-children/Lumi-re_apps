import 'dart:io';

import 'package:domain/domain.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart';

import '../support/sqlite3_reader.dart';

/// Corpus SQLite pour la batterie LUM-065 (VM uniquement).
class SqlCompatCorpus {
  SqlCompatCorpus({
    required this.label,
    required this.seriesPerLevel,
    required this.path,
  });

  final String label;
  final int seriesPerLevel;
  final String path;

  Database? _db;

  CorpusRepository open() {
    _db = sqlite3.open(path, mode: OpenMode.readOnly);
    return SqlCorpusRepository(Sqlite3Reader(_db!), checksum: label);
  }

  void close() {
    _db?.dispose();
    _db = null;
  }
}

/// Mini-corpus (Marc 1–4) et, s'il est construit, le corpus complet (tout Marc).
List<SqlCompatCorpus> sqlCompatCorpora() {
  final out = <SqlCompatCorpus>[];
  final mini = File(p.join('test', 'fixtures', 'mini_corpus.sqlite'));
  if (mini.existsSync()) {
    out.add(
      SqlCompatCorpus(
        label: 'mini_corpus (Marc 1–4)',
        seriesPerLevel: 25,
        path: mini.path,
      ),
    );
  }
  // Racine du dépôt : packages/domain → ../..
  final full = File(p.join('..', '..', 'build', 'corpus.sqlite'));
  if (full.existsSync()) {
    out.add(
      SqlCompatCorpus(
        label: 'corpus.sqlite (tout Marc)',
        seriesPerLevel: 10,
        path: full.path,
      ),
    );
  }
  return out;
}
