// LUM-044 : patron TROU_LIBRE.
@TestOn('vm')
library;

import 'dart:io';

import 'package:domain/domain.dart';
import 'package:domain/testing/testing.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart';
import 'package:test/test.dart';

import '../support/sqlite3_reader.dart';

void main() {
  late CorpusRepository corpus;
  late List<ProperName> lexicon;
  late Database db;
  final verses = <String, Verse>{};

  setUpAll(() async {
    final fixture = File(p.join('test', 'fixtures', 'mini_corpus.sqlite'));
    expect(fixture.existsSync(), isTrue);
    db = sqlite3.open(fixture.path, mode: OpenMode.readOnly);
    corpus = SqlCorpusRepository(Sqlite3Reader(db), checksum: 'fixture');
    lexicon = await corpus.properNames();
    for (var c = 1; c <= 4; c++) {
      for (final v in await corpus.chapterVerses('Mark', c)) {
        verses[v.id] = v;
      }
    }
  });
  tearDownAll(() => db.close());

  Future<Question?> gen(String verseId, int gridRow, int seed) async {
    final verse = (await corpus.verse(verseId))!;
    final ann = (await corpus.annotation(verseId))!;
    final settings = gridRowSettings(gridRow);
    final context = await _contextIds(corpus, verse, settings.contextRadius);
    return generateFillBlankTyped(
      verse: verse,
      annotation: ann,
      gridRow: gridRow,
      seed: seed,
      corpusVersion: (await corpus.manifest()).corpusVersion,
      contextVerseIds: context,
      properNames: lexicon,
    );
  }

  test('lignes 1 à 3 : TROU_LIBRE indisponible', () async {
    expect(await gen('Mark.4.39', 1, 1), isNull);
    expect(await gen('Mark.4.39', 2, 1), isNull);
    expect(await gen('Mark.4.39', 3, 1), isNull);
  });

  test('déterminisme : même graine → même question', () async {
    // Nom propre masquable requis (générateur v10).
    final a = (await gen('Mark.1.2', 4, 42))!;
    final b = (await gen('Mark.1.2', 4, 42))!;
    expect(a, b);
  });

  test('structure TypingAnswerKey et sévérité selon la grille', () async {
    final cases = {4: Severity.lenient, 6: Severity.normal, 9: Severity.strict};
    for (final MapEntry(:key, :value) in cases.entries) {
      final q = await _firstQuestion(gen, key);
      expect(q, isNotNull, reason: 'ligne $key');
      expect(q!.patternId, PatternId.fillBlankTyped);
      expect(q.answerMode, AnswerMode.typing);
      final typing = q.answerKey as TypingAnswerKey;
      expect(typing.severity, value);
      expect(typing.blanks, hasLength(q.blankCount));
      expect(
        q.blankCount,
        greaterThanOrEqualTo(gridRowSettings(key).minBlanks),
      );
      for (final blank in typing.blanks) {
        expect(blank.acceptedForms, isNotEmpty);
        expect(blank.acceptedForms.first.trim(), isNotEmpty);
      }
      expect(questionProblems(q, verses: verses), isEmpty);
    }
  });

  test('l’énoncé annonce un mot ou plusieurs (LUM-094)', () async {
    final vus = <int>{};
    for (final id in verses.keys) {
      for (final ligne in [4, 7, 10]) {
        final q = await gen(id, ligne, 1);
        if (q == null) continue;
        vus.add(q.blankCount);
        expect(
          q.prompt,
          q.blankCount == 1
              ? endsWith('le mot manquant.')
              : endsWith('les mots manquants.'),
          reason: '$id, ligne $ligne',
        );
      }
    }
    expect(vus, containsAll([1, 2]));
  });

  test('la première forme acceptée est le texte exact du verset', () async {
    final q = (await _firstQuestion(gen, 4))!;
    final verse = verses[q.passageVerseId!]!;
    final typing = q.answerKey as TypingAnswerKey;
    // Reconstitue le verset avec les formes exactes.
    final filled = [
      for (final s in q.passage)
        switch (s) {
          TextSegment(:final text) => text,
          BlankSegment(:final blankIndex) =>
            typing.blanks[blankIndex].acceptedForms.first,
        },
    ].join();
    expect(filled, verse.text);
  });

  test('tout ce qu\'il faut au validateur est dans la Question', () async {
    final q = (await _firstQuestion(gen, 6))!;
    final typing = q.answerKey as TypingAnswerKey;
    expect(typing.blanks, isNotEmpty);
    expect(typing.severity, isNotNull);
    expect(q.supportVerseIds, [q.passageVerseId]);
    expect(q.passageVerseId, isNotNull);
    // Pas besoin de relire le corpus pour corriger.
    expect(questionProblems(q, verses: verses), isEmpty);
  });

  test('InMemoryCorpus : Mark.1.2 en ligne 4', () async {
    final mem = InMemoryCorpus.markSample();
    final verse = (await mem.verse('Mark.1.2'))!;
    final ann = (await mem.annotation('Mark.1.2'))!;
    final q = generateFillBlankTyped(
      verse: verse,
      annotation: ann,
      gridRow: 4,
      seed: 3,
      corpusVersion: markSampleCorpusVersion,
      properNames: await mem.properNames(),
    );
    expect(q, isNotNull);
    final typing = q!.answerKey as TypingAnswerKey;
    expect(typing.severity, Severity.lenient);
    expect(
      questionProblems(q, verses: {for (final v in mem.allVerses) v.id: v}),
      isEmpty,
    );
  });
}

Future<Question?> _firstQuestion(
  Future<Question?> Function(String, int, int) gen,
  int row,
) async {
  for (var c = 1; c <= 4; c++) {
    for (var n = 1; n <= 45; n++) {
      final q = await gen('Mark.$c.$n', row, 2000 + row * 100 + n);
      if (q != null) return q;
    }
  }
  return null;
}

Future<List<String>> _contextIds(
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
