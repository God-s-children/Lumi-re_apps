// LUM-045 : patron CHAPITRE.
library;

import 'package:domain/domain.dart';
import 'package:domain/testing/testing.dart';
import 'package:test/test.dart';

void main() {
  const marc = Book(
    id: 'Mark',
    rank: 41,
    shortName: 'Marc',
    longName: 'Évangile selon Marc',
    nominalForm: "l'Évangile selon Marc",
    genitiveForm: "de l'Évangile selon Marc",
    testament: Testament.newTestament,
    categoryId: 'evangiles',
    chapterCount: 16,
    levelCount: 10,
    hasTierB: true,
  );

  const jude = Book(
    id: 'Jude',
    rank: 65,
    shortName: 'Jude',
    longName: 'Épître de Jude',
    nominalForm: "l'épître de Jude",
    genitiveForm: "de l'épître de Jude",
    testament: Testament.newTestament,
    categoryId: 'epîtres',
    chapterCount: 1,
    levelCount: 1,
    hasTierB: false,
  );

  Verse verse(String id, String text) {
    final parts = id.split('.');
    return Verse(
      id: id,
      bookId: parts[0],
      chapter: int.parse(parts[1]),
      number: int.parse(parts[2]),
      text: text,
      normalizedText: normaliser(text),
    );
  }

  test('Jude (1 chapitre) : patron indisponible', () {
    final q = generateChapter(
      verse: verse('Jude.1.1', 'Jude, serviteur de Jésus-Christ…'),
      book: jude,
      gridRow: 1,
      seed: 1,
      corpusVersion: 't',
    );
    expect(q, isNull);
  });

  test('Marc 16 chapitres : déterminisme et nombre de choix', () {
    final v = verse('Mark.4.39', 'S’étant réveillé, il menaça le vent…');
    final a = generateChapter(
      verse: v,
      book: marc,
      gridRow: 1,
      seed: 42,
      corpusVersion: markSampleCorpusVersion,
    )!;
    final b = generateChapter(
      verse: v,
      book: marc,
      gridRow: 1,
      seed: 42,
      corpusVersion: markSampleCorpusVersion,
    )!;
    expect(a, b);
    expect(a.patternId, PatternId.chapter);
    final key = a.answerKey as ChoiceAnswerKey;
    expect(key.choices, hasLength(3)); // ligne 1
    expect(key.choices[key.correctIndex].parts.single, 'Chapitre 4');
    expect(
      a.prompt,
      "Dans quel chapitre de l'Évangile selon Marc se trouve ce verset ?",
    );
    expect(a.passage.single, isA<TextSegment>());
    expect(questionProblems(a, verses: {v.id: v}), isEmpty);
  });

  test('ligne 1 : distracteurs éloignés (écart ≥ 5)', () {
    final v = verse('Mark.1.1', 'Commencement de l’Évangile…');
    final q = generateChapter(
      verse: v,
      book: marc,
      gridRow: 1,
      seed: 7,
      corpusVersion: 't',
    )!;
    final key = q.answerKey as ChoiceAnswerKey;
    final correct = 1;
    for (var i = 0; i < key.choices.length; i++) {
      if (i == key.correctIndex) continue;
      final n = int.parse(key.choices[i].parts.single.split(' ').last);
      expect(
        (n - correct).abs(),
        greaterThanOrEqualTo(5),
        reason: 'Chapitre $n trop proche en ligne 1',
      );
    }
  });

  test(
    'ligne 9 : distracteurs très proches (adjacents, puis ±2 si besoin)',
    () {
      // 5 choix → 4 distracteurs ; seuls 2 chapitres sont adjacents à 8,
      // donc relâchement vers « voisins » (écart 1–2), section 4.3.
      final v = verse('Mark.8.1', 'En ces jours-là…');
      final q = generateChapter(
        verse: v,
        book: marc,
        gridRow: 9,
        seed: 11,
        corpusVersion: 't',
      )!;
      final key = q.answerKey as ChoiceAnswerKey;
      expect(key.choices, hasLength(5));
      final correct = 8;
      for (var i = 0; i < key.choices.length; i++) {
        if (i == key.correctIndex) continue;
        final n = int.parse(key.choices[i].parts.single.split(' ').last);
        expect(
          (n - correct).abs(),
          lessThanOrEqualTo(2),
          reason: 'Chapitre $n trop loin en ligne 9',
        );
      }
    },
  );

  test('livre court : moins de choix que la grille si besoin', () {
    const short = Book(
      id: 'Ruth',
      rank: 8,
      shortName: 'Ruth',
      longName: 'Ruth',
      nominalForm: 'Ruth',
      genitiveForm: 'de Ruth',
      testament: Testament.oldTestament,
      categoryId: 'historiques',
      chapterCount: 4,
      levelCount: 2,
      hasTierB: false,
    );
    final v = verse('Ruth.2.1', 'Naomi avait un parent…');
    final q = generateChapter(
      verse: v,
      book: short,
      gridRow: 9, // 5 choix demandés, 4 chapitres seulement
      seed: 3,
      corpusVersion: 't',
    )!;
    final key = q.answerKey as ChoiceAnswerKey;
    expect(key.choices.length, lessThanOrEqualTo(4));
    expect(key.choices.length, greaterThanOrEqualTo(2));
  });

  test('InMemoryCorpus.markSample : Mark.1.1', () async {
    final mem = InMemoryCorpus.markSample();
    final v = (await mem.verse('Mark.1.1'))!;
    final book = (await mem.book('Mark'))!;
    // markSample déclare 16 chapitres.
    expect(book.chapterCount, 16);
    final q = generateChapter(
      verse: v,
      book: book,
      gridRow: 2,
      seed: 5,
      corpusVersion: markSampleCorpusVersion,
      contextVerseIds: const ['Mark.1.2', 'Mark.1.3'],
    );
    expect(q, isNotNull);
    expect(
      questionProblems(q!, verses: {for (final x in mem.allVerses) x.id: x}),
      isEmpty,
    );
  });
}
