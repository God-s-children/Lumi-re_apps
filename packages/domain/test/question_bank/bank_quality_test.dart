@TestOn('vm')
library;

import 'dart:convert';
import 'dart:io';

import 'package:domain/domain.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart';
import 'package:test/test.dart';

void main() {
  late Directory tmp;
  late Map<String, BankVerseInfo> verses;
  late Set<String> properNames;
  late Set<String> numbers;
  late Map<String, List<PreparedQuestion>> banks;
  late String root;

  setUpAll(() {
    root = Directory.current.path.endsWith('domain')
        ? p.normalize(p.join(Directory.current.path, '../..'))
        : Directory.current.path;
    tmp = Directory.systemTemp.createTempSync('bank-quality-');
    final gz = File(p.join(root, 'apps/mobile/assets/corpus/corpus.sqlite.gz'));
    final dbFile = File(p.join(tmp.path, 'corpus.sqlite'));
    dbFile.writeAsBytesSync(gzip.decode(gz.readAsBytesSync()));
    final db = sqlite3.open(dbFile.path, mode: OpenMode.readOnly);
    verses = {
      for (final row in db.select(
        'SELECT v.id, v.text, a.eligible, a.sensitive, a.level '
        'FROM verses v JOIN verse_annotations a ON a.verse_id = v.id',
      ))
        row['id'] as String: BankVerseInfo(
          id: row['id'] as String,
          text: row['text'] as String,
          eligible: (row['eligible'] as int) == 1,
          sensitive: (row['sensitive'] as int) == 1,
          level: row['level'] as int?,
        ),
    };
    properNames = {
      for (final row in db.select('SELECT forme_norm FROM proper_names'))
        row['forme_norm'] as String,
    };
    db.close();

    numbers = {
      for (final line in File(
        p.join(root, 'data/lexiques/nombres.txt'),
      ).readAsLinesSync())
        if (line.trim().isNotEmpty && !line.startsWith('#'))
          normaliser(line.trim()),
    };

    banks = {};
    final dir = Directory(p.join(root, 'data/question_bank'));
    for (final file in dir.listSync().whereType<File>()) {
      if (!file.path.endsWith('.json')) continue;
      final name = p.basenameWithoutExtension(file.path);
      if (name == 'schema' || name == 'plan_10000') continue;
      final raw = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
      banks[name] = [
        for (final q in raw['questions'] as List)
          PreparedQuestion.fromJson(Map<String, dynamic>.from(q as Map)),
      ];
    }
  });

  tearDownAll(() {
    if (tmp.existsSync()) tmp.deleteSync(recursive: true);
  });

  test('les 66 livres ont une banque', () {
    expect(banks, hasLength(66));
  });

  test('chaque banque passe le contrôle qualité', () {
    final problems = <String>[];
    for (final entry in banks.entries) {
      final bookVerses = {
        for (final verse in verses.entries)
          if (verse.key.startsWith('${entry.key}.')) verse.key: verse.value,
      };
      final found = preparedBankProblems(
        questions: entry.value,
        verses: bookVerses,
        properNames: properNames,
        numbers: numbers,
      );
      problems.addAll(found.map((p) => '${entry.key}: $p'));
    }
    expect(problems, isEmpty, reason: problems.take(40).join('\n'));
  });

  test('chaque niveau d\'un livre a des questions à ce niveau', () {
    for (final entry in banks.entries) {
      final levels = <int>{
        for (final verse in verses.values)
          if (verse.id.startsWith('${entry.key}.') &&
              verse.eligible &&
              !verse.sensitive &&
              verse.level != null)
            verse.level!,
      };
      final byLevel = <int, int>{};
      for (final q in entry.value) {
        byLevel[q.difficulty] = (byLevel[q.difficulty] ?? 0) + 1;
      }
      for (final level in levels) {
        expect(
          byLevel[level] ?? 0,
          greaterThan(0),
          reason: '${entry.key} niveau $level sans question',
        );
      }
    }
  });
}
