// LUM-043 : patron TROU_CHOIX.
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
  late Book book;
  late List<DistractorCandidate> pool;
  late Database db;
  final verses = <String, Verse>{};

  setUpAll(() async {
    final fixture = File(p.join('test', 'fixtures', 'mini_corpus.sqlite'));
    expect(fixture.existsSync(), isTrue);
    db = sqlite3.open(fixture.path, mode: OpenMode.readOnly);
    corpus = SqlCorpusRepository(Sqlite3Reader(db), checksum: 'fixture');
    book = (await corpus.book('Mark'))!;
    pool = await buildDistractorPool(corpus, 'Mark');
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
    return generateFillBlankChoice(
      verse: verse,
      annotation: ann,
      book: book,
      gridRow: gridRow,
      seed: seed,
      corpusVersion: (await corpus.manifest()).corpusVersion,
      bookCandidates: pool,
      contextVerseIds: context,
      pericopes: await corpus.pericopes('Mark'),
    );
  }

  test('déterminisme : même graine → même question', () async {
    final a = (await gen('Mark.4.39', 1, 42))!;
    final b = (await gen('Mark.4.39', 1, 42))!;
    expect(a, b);
    expect(a.fingerprint, b.fingerprint);
  });

  test('nombre de choix selon la grille (lignes 1, 6, 9)', () async {
    for (final row in [1, 6, 9]) {
      final q = await _firstQuestion(gen, row);
      expect(q, isNotNull, reason: 'ligne $row');
      final key = q!.answerKey as ChoiceAnswerKey;
      expect(key.choices, hasLength(gridRowSettings(row).choiceCount));
      expect(q.gridRow, row);
      expect(
        q.blankCount,
        greaterThanOrEqualTo(gridRowSettings(row).minBlanks),
      );
    }
  });

  test(
    'distracteurs : même catégorie, pas de doublon, pas la bonne réponse',
    () async {
      for (final row in [1, 6, 9]) {
        final q = (await _firstQuestion(gen, row))!;
        expect(questionProblems(q, verses: verses), isEmpty);
        final key = q.answerKey as ChoiceAnswerKey;
        final correct = key.choices[key.correctIndex];
        final labels = [for (final c in key.choices) normaliser(c.label)];
        expect(labels.toSet(), hasLength(labels.length));
        for (var i = 0; i < key.choices.length; i++) {
          if (i == key.correctIndex) continue;
          expect(key.choices[i].parts, isNot(correct.parts));
        }
        // Catégorie : chaque partie d'un distracteur vient d'un candidat de
        // même catégorie que le trou correspondant.
        final verse = verses[q.passageVerseId!]!;
        final ann = (await corpus.annotation(verse.id))!;
        final blankWords = _blankWords(verse, ann, q);
        for (final choice in key.choices) {
          for (var i = 0; i < choice.parts.length; i++) {
            final part = choice.parts[i];
            final cat = blankWords[i].category;
            final ok = pool.any((c) => c.form == part && c.category == cat);
            expect(ok, isTrue, reason: '« $part » catégorie $cat (ligne $row)');
          }
        }
      }
    },
  );

  test(
    'proximité : ligne 1 ouverte, ligne 6 même chapitre, ligne 9 resserrée',
    () async {
      final q1 = (await _firstQuestion(gen, 1))!;
      final q6 = (await _firstQuestion(gen, 6))!;
      final q9 = (await _firstQuestion(gen, 9))!;
      expect(_maxChapterDelta(q1, pool), greaterThanOrEqualTo(0));
      expect(_maxChapterDelta(q6, pool), 0);
      // Ligne 9 : distracteurs très proches — au moins une partie partage
      // l'initiale ou une petite distance d'édition avec la bonne réponse.
      final key = q9.answerKey as ChoiceAnswerKey;
      final correct = key.choices[key.correctIndex].parts;
      var tight = 0;
      for (var i = 0; i < key.choices.length; i++) {
        if (i == key.correctIndex) continue;
        final parts = key.choices[i].parts;
        for (var p = 0; p < parts.length; p++) {
          final d = parts[p];
          final c = correct[p];
          if (d.isNotEmpty &&
              c.isNotEmpty &&
              d[0].toLowerCase() == c[0].toLowerCase()) {
            tight++;
          } else if (editDistance(normaliser(d), normaliser(c), limit: 3) <=
              3) {
            tight++;
          }
        }
      }
      expect(
        tight,
        greaterThan(0),
        reason: 'ligne 9 sans distracteur resserré',
      );
    },
  );

  test(
    'propriété : pour 1 000 graines, la bonne réponse apparaît une seule fois',
    () async {
      final verseId = await _verseWithEnoughWords(corpus, minWords: 3);
      var generated = 0;
      for (var seed = 0; seed < 1000; seed++) {
        final q = await gen(verseId, 1, seed);
        if (q == null) continue;
        generated++;
        final key = q.answerKey as ChoiceAnswerKey;
        final correct = key.choices[key.correctIndex].label;
        final count = key.choices.where((c) => c.label == correct).length;
        expect(count, 1, reason: 'seed=$seed');
        expect(questionProblems(q, verses: verses), isEmpty);
      }
      expect(generated, greaterThan(100));
    },
  );

  test(
    'InMemoryCorpus.markSample : Mark.4.40 produit une question valide',
    () async {
      final mem = InMemoryCorpus.markSample();
      final verse = (await mem.verse('Mark.4.40'))!;
      final ann = (await mem.annotation('Mark.4.40'))!;
      final marc = (await mem.book('Mark'))!;
      final memPool = await buildDistractorPool(mem, 'Mark');
      final q = generateFillBlankChoice(
        verse: verse,
        annotation: ann,
        book: marc,
        gridRow: 1,
        seed: 7,
        corpusVersion: markSampleCorpusVersion,
        bookCandidates: memPool,
        contextVerseIds: const ['Mark.4.39', 'Mark.4.41'],
      );
      expect(q, isNotNull);
      expect(
        questionProblems(q!, verses: {for (final v in mem.allVerses) v.id: v}),
        isEmpty,
      );
    },
  );
}

Future<Question?> _firstQuestion(
  Future<Question?> Function(String, int, int) gen,
  int row,
) async {
  for (var c = 1; c <= 4; c++) {
    for (var n = 1; n <= 45; n++) {
      final q = await gen('Mark.$c.$n', row, 1000 + row * 100 + n);
      if (q != null) return q;
    }
  }
  return null;
}

Future<String> _verseWithEnoughWords(
  CorpusRepository corpus, {
  required int minWords,
}) async {
  for (var c = 1; c <= 4; c++) {
    for (final v in await corpus.chapterVerses('Mark', c)) {
      final ann = await corpus.annotation(v.id);
      if (ann != null && ann.maskableWords.length >= minWords) {
        return v.id;
      }
    }
  }
  fail('aucun verset avec $minWords mots masquables');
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

List<MaskableWord> _blankWords(Verse verse, VerseAnnotation ann, Question q) {
  // Retrouve les mots masqués via la bonne réponse et les positions.
  final key = q.answerKey as ChoiceAnswerKey;
  final parts = key.choices[key.correctIndex].parts;
  final found = <MaskableWord>[];
  for (final part in parts) {
    final w = ann.maskableWords.firstWhere(
      (m) => verse.text.substring(m.start, m.end + 1) == part,
    );
    found.add(w);
  }
  found.sort((a, b) => a.start.compareTo(b.start));
  return found;
}

int _maxChapterDelta(Question q, List<DistractorCandidate> pool) {
  final key = q.answerKey as ChoiceAnswerKey;
  final correct = key.choices[key.correctIndex].parts;
  final supportChapter = int.parse(q.passageVerseId!.split('.')[1]);
  var maxDelta = 0;
  for (var i = 0; i < key.choices.length; i++) {
    if (i == key.correctIndex) continue;
    for (var p = 0; p < key.choices[i].parts.length; p++) {
      final part = key.choices[i].parts[p];
      if (part == correct[p]) continue;
      final cand = pool.where((c) => c.form == part);
      if (cand.isEmpty) continue;
      final delta = (cand.first.chapter - supportChapter).abs();
      if (delta > maxDelta) maxDelta = delta;
    }
  }
  return maxDelta;
}
