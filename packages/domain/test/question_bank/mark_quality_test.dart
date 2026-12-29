@TestOn('vm')
library;

import 'dart:convert';
import 'dart:io';

import 'package:domain/domain.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart';
import 'package:test/test.dart';

void main() {
  late List<PreparedQuestion> markBank;
  late Map<String, BankVerseInfo> verses;
  late Set<String> properNames;
  late Set<String> numbers;
  late Directory tmp;

  setUpAll(() {
    final root = Directory.current.path.endsWith('domain')
        ? p.normalize(p.join(Directory.current.path, '../..'))
        : Directory.current.path;
    final raw = jsonDecode(
      File(p.join(root, 'data/question_bank/Mark.json')).readAsStringSync(),
    ) as Map<String, dynamic>;
    markBank = [
      for (final q in raw['questions'] as List)
        PreparedQuestion.fromJson(Map<String, dynamic>.from(q as Map)),
    ];

    tmp = Directory.systemTemp.createTempSync('mark-quality-');
    final gz = File(p.join(root, 'apps/mobile/assets/corpus/corpus.sqlite.gz'));
    final dbFile = File(p.join(tmp.path, 'corpus.sqlite'));
    dbFile.writeAsBytesSync(gzip.decode(gz.readAsBytesSync()));
    final db = sqlite3.open(dbFile.path, mode: OpenMode.readOnly);
    verses = {
      for (final row in db.select(
        "SELECT v.id, v.text, a.eligible, a.sensitive, a.level "
        "FROM verses v JOIN verse_annotations a ON a.verse_id = v.id "
        "WHERE v.book_id = 'Mark'",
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
  });

  tearDownAll(() {
    if (tmp.existsSync()) tmp.deleteSync(recursive: true);
  });

  test('la banque Marc passe le contrôle qualité du pilote', () {
    expect(markBank.length, greaterThanOrEqualTo(180));
    final problems = preparedBankProblems(
      questions: markBank,
      verses: verses,
      properNames: properNames,
      numbers: numbers,
      otherBookNames: const {
        'abraham',
        'noe',
        'paul',
        'timothee',
        'corinthe',
        'babylone',
        'egypte',
      },
    );
    expect(problems, isEmpty, reason: problems.take(40).join('\n'));
  });

  test('chaque niveau de Marc a assez de questions pour une série', () {
    final byLevel = <int, int>{};
    for (final q in markBank) {
      byLevel[q.difficulty] = (byLevel[q.difficulty] ?? 0) + 1;
    }
    for (var level = 1; level <= 10; level++) {
      expect(
        byLevel[level] ?? 0,
        greaterThanOrEqualTo(18),
        reason: 'niveau $level : ${byLevel[level] ?? 0} questions',
      );
    }
  });
}
