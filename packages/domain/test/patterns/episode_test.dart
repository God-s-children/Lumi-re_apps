// LUM-046 : patron EPISODE.
library;

import 'package:domain/domain.dart';
import 'package:domain/testing/testing.dart';
import 'package:test/test.dart';

void main() {
  const pericopes = [
    Pericope(
      id: 'PER:mark-001',
      bookId: 'Mark',
      title: 'Prédication de Jean-Baptiste',
      firstVerseId: 'Mark.1.1',
      lastVerseId: 'Mark.1.8',
    ),
    Pericope(
      id: 'PER:mark-004',
      bookId: 'Mark',
      title: 'Vocation de quatre disciples',
      firstVerseId: 'Mark.1.16',
      lastVerseId: 'Mark.1.20',
    ),
    Pericope(
      id: 'PER:mark-036',
      bookId: 'Mark',
      title: 'La tempête apaisée',
      firstVerseId: 'Mark.4.35',
      lastVerseId: 'Mark.4.41',
    ),
    Pericope(
      id: 'PER:mark-040',
      bookId: 'Mark',
      title: 'Jésus à Nazareth. Incrédulité des habitants',
      firstVerseId: 'Mark.6.1',
      lastVerseId: 'Mark.6.6',
    ),
  ];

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

  test('sans péricopes : patron indisponible', () {
    final v = verse('Mark.1.1', 'Commencement de l’Évangile…');
    expect(
      generateEpisode(
        verse: v,
        bookPericopes: const [],
        gridRow: 3,
        seed: 1,
        corpusVersion: 't',
      ),
      isNull,
    );
  });

  test('verset hors péricope : patron indisponible', () {
    final v = verse('Mark.2.1', 'Quelques jours après…');
    expect(
      generateEpisode(
        verse: v,
        bookPericopes: pericopes,
        gridRow: 3,
        seed: 1,
        corpusVersion: 't',
      ),
      isNull,
    );
  });

  test('Mark.1.2 : épisode Jean-Baptiste, déterminisme', () {
    final v = verse(
      'Mark.1.2',
      'Selon ce qui est écrit dans Ésaïe le prophète…',
    );
    final a = generateEpisode(
      verse: v,
      bookPericopes: pericopes,
      gridRow: 3,
      seed: 4,
      corpusVersion: 't',
      contextVerseIds: const ['Mark.1.1', 'Mark.1.3'],
    )!;
    final b = generateEpisode(
      verse: v,
      bookPericopes: pericopes,
      gridRow: 3,
      seed: 4,
      corpusVersion: 't',
      contextVerseIds: const ['Mark.1.1', 'Mark.1.3'],
    )!;
    expect(a, b);
    expect(a.patternId, PatternId.episode);
    expect(a.prompt, 'De quel épisode ce verset est-il tiré ?');
    final key = a.answerKey as ChoiceAnswerKey;
    expect(key.choices, hasLength(4));
    expect(
      key.choices[key.correctIndex].parts.single,
      'Prédication de Jean-Baptiste',
    );
    expect(
      questionProblems(
        a,
        verses: {
          v.id: v,
          'Mark.1.1': verse('Mark.1.1', 'Commencement…'),
          'Mark.1.3': verse('Mark.1.3', 'voix de celui…'),
        },
      ),
      isEmpty,
    );
  });

  test('ligne 1 : distracteurs d’autres chapitres', () {
    final v = verse('Mark.1.1', 'Commencement de l’Évangile de Jésus-Christ…');
    final q = generateEpisode(
      verse: v,
      bookPericopes: pericopes,
      gridRow: 1,
      seed: 9,
      corpusVersion: 't',
    )!;
    final key = q.answerKey as ChoiceAnswerKey;
    expect(key.choices, hasLength(3));
    for (var i = 0; i < key.choices.length; i++) {
      if (i == key.correctIndex) continue;
      final title = key.choices[i].parts.single;
      final p = pericopes.singleWhere((x) => x.title == title);
      expect(
        p.firstVerseId.startsWith('Mark.1.'),
        isFalse,
        reason: '« $title » même chapitre en ligne 1',
      );
    }
  });

  test('InMemoryCorpus.markSample : tempête apaisée', () async {
    final mem = InMemoryCorpus.markSample();
    final v = (await mem.verse('Mark.4.39'))!;
    final pericopes = await mem.pericopes('Mark');
    final q = generateEpisode(
      verse: v,
      bookPericopes: pericopes,
      gridRow: 3,
      seed: 5,
      corpusVersion: markSampleCorpusVersion,
    );
    expect(q, isNotNull);
    final key = q!.answerKey as ChoiceAnswerKey;
    expect(key.choices[key.correctIndex].parts.single, 'La tempête apaisée');
    expect(
      questionProblems(q, verses: {for (final x in mem.allVerses) x.id: x}),
      isEmpty,
    );
  });
}
