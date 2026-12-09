import 'dart:io';

import 'package:domain/domain.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart';

import '../test/support/sqlite3_reader.dart';

/// Génère `docs/relectures/trou_choix_Mark.csv` (50 questions, LUM-043).
void main() async {
  final racine = _racine(Directory.current);
  final fixture = File(
    p.join(
      racine.path,
      'packages',
      'domain',
      'test',
      'fixtures',
      'mini_corpus.sqlite',
    ),
  );
  final db = sqlite3.open(fixture.path, mode: OpenMode.readOnly);
  final corpus = SqlCorpusRepository(Sqlite3Reader(db), checksum: 'fixture');
  try {
    final book = (await corpus.book('Mark'))!;
    final pool = await buildDistractorPool(corpus, 'Mark');
    final verses = <String, Verse>{};
    for (var c = 1; c <= 4; c++) {
      for (final v in await corpus.chapterVerses('Mark', c)) {
        verses[v.id] = v;
      }
    }
    final version = (await corpus.manifest()).corpusVersion;
    final rows = <String>[
      'fingerprint;verset;ligne;énoncé;passage;choix;bonne_réponse;ok ?;commentaire',
    ];
    var seed = 1;
    var count = 0;
    for (var c = 1; c <= 4 && count < 50; c++) {
      for (final v in await corpus.chapterVerses('Mark', c)) {
        if (count >= 50) break;
        final ann = await corpus.annotation(v.id);
        if (ann == null || !ann.eligible) continue;
        final row = 1 + (count % 3); // alterne 1, 2, 3 (TROU_CHOIX natif)
        final settings = gridRowSettings(row);
        final context = await _context(corpus, v, settings.contextRadius);
        final q = generateFillBlankChoice(
          verse: v,
          annotation: ann,
          book: book,
          gridRow: row,
          seed: seed++,
          corpusVersion: version,
          bookCandidates: pool,
          contextVerseIds: context,
        );
        if (q == null) continue;
        final problems = questionProblems(q, verses: verses);
        if (problems.isNotEmpty) continue;
        final key = q.answerKey as ChoiceAnswerKey;
        final passage = [
          for (final s in q.passage)
            switch (s) {
              TextSegment(:final text) => text,
              BlankSegment() => '____',
            },
        ].join();
        final choices = [
          for (final c in key.choices) c.label.replaceAll(';', ','),
        ].join(' | ');
        final correct = key.choices[key.correctIndex].label.replaceAll(
          ';',
          ',',
        );
        rows.add(
          [
            q.fingerprint,
            v.id,
            '$row',
            q.prompt.replaceAll(';', ','),
            passage.replaceAll(';', ','),
            choices,
            correct,
            'oui', // pré-contrôle machine (questionProblems vide)
            '',
          ].join(';'),
        );
        count++;
      }
    }
    if (count < 50) {
      stderr.writeln('Seulement $count questions générées (attendu 50).');
      exitCode = 1;
      return;
    }
    final out = File(
      p.join(racine.path, 'docs', 'relectures', 'trou_choix_Mark.csv'),
    );
    out.writeAsStringSync('${rows.join('\n')}\n');
    stdout.writeln('Écrit ${out.path} ($count questions).');
  } finally {
    db.close();
  }
}

Future<List<String>> _context(
  CorpusRepository corpus,
  Verse verse,
  int radius,
) async {
  if (radius <= 0) return const [];
  final chapter = await corpus.chapterVerses(verse.bookId, verse.chapter);
  final i = chapter.indexWhere((v) => v.id == verse.id);
  if (i < 0) return const [];
  final from = (i - radius) < 0 ? 0 : i - radius;
  final to = (i + radius) >= chapter.length ? chapter.length - 1 : i + radius;
  return [
    for (var k = from; k <= to; k++)
      if (k != i) chapter[k].id,
  ];
}

Directory _racine(Directory depuis) {
  var d = depuis.absolute;
  while (true) {
    if (Directory(p.join(d.path, 'docs')).existsSync() &&
        File(p.join(d.path, 'pubspec.yaml')).existsSync()) {
      return d;
    }
    final parent = d.parent;
    if (parent.path == d.path) {
      throw StateError('Racine introuvable depuis ${depuis.path}');
    }
    d = parent;
  }
}
