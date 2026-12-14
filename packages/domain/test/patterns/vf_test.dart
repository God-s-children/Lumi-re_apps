// LUM-049 : patron VF (vrai ou faux).
library;

import 'package:domain/domain.dart';
import 'package:domain/testing/testing.dart';
import 'package:test/test.dart';

void main() {
  const pierre = Entity(
    id: 'PERS:simon-pierre',
    type: 'PERS',
    displayName: 'Simon Pierre',
  );
  const jesus = Entity(id: 'PERS:jesus', type: 'PERS', displayName: 'Jésus');
  const jeanBaptiste = Entity(
    id: 'PERS:jean-baptiste',
    type: 'PERS',
    displayName: 'Jean-Baptiste',
  );
  const jeanApotre = Entity(
    id: 'PERS:jean-apotre',
    type: 'PERS',
    displayName: 'Jean, fils de Zébédée',
  );
  const herode = Entity(
    id: 'PERS:herode-antipas',
    type: 'PERS',
    displayName: 'Hérode Antipas',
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

  WhoEntityOccurrence occ(Entity e, String verseId, int ordinal) {
    final parts = verseId.split('.');
    return WhoEntityOccurrence(
      entity: e,
      verseId: verseId,
      chapter: int.parse(parts[1]),
      ordinal: ordinal,
    );
  }

  final occurrences = [
    occ(jesus, 'Mark.4.39', 40),
    occ(pierre, 'Mark.8.29', 100),
    occ(jeanBaptiste, 'Mark.1.4', 4),
    occ(jeanApotre, 'Mark.1.19', 19),
    occ(herode, 'Mark.6.14', 80),
  ];

  const pericopes = [
    Pericope(
      id: 'PER:mark-036',
      bookId: 'Mark',
      title: 'La tempête apaisée',
      firstVerseId: 'Mark.4.35',
      lastVerseId: 'Mark.4.41',
    ),
  ];

  test('verset sensible : patron indisponible', () {
    final v = verse('Mark.3.22', 'Il a Béelzébul…');
    expect(
      generateTrueFalse(
        verse: v,
        sensitiveOutOfContext: true,
        subject: TrueFalseSubject.speaker,
        correct: jesus,
        bookOccurrences: occurrences,
        gridRow: 5,
        seed: 1,
        corpusVersion: 't',
        start: 0,
        end: v.text.length - 1,
      ),
      isNull,
    );
  });

  test('passage = texte exact du verset', () {
    final v = verse(
      'Mark.4.39',
      'S’étant réveillé, il menaça le vent, et dit à la mer: '
          'Silence! Tais-toi!',
    );
    final q = generateTrueFalse(
      verse: v,
      sensitiveOutOfContext: false,
      subject: TrueFalseSubject.speaker,
      correct: jesus,
      bookOccurrences: occurrences,
      gridRow: 5,
      seed: 7,
      corpusVersion: 't',
      pericopes: pericopes,
      sameRoleEntityIds: {pierre.id, jeanBaptiste.id, herode.id},
      start: v.text.indexOf('Silence'),
      end: v.text.length - 1,
    )!;
    expect(q.patternId, PatternId.trueFalse);
    expect(q.passage.single, isA<TextSegment>());
    expect((q.passage.single as TextSegment).text, v.text);
    expect(questionProblems(q, verses: {v.id: v}), isEmpty);
  });

  test('affirmation fausse : pas d’homonyme d’affichage', () {
    final v = verse('Mark.1.4', 'Jean parut dans le désert…');
    // Graines jusqu’à obtenir un faux.
    Question? falseQ;
    for (var seed = 0; seed < 200; seed++) {
      final q = generateTrueFalse(
        verse: v,
        sensitiveOutOfContext: false,
        subject: TrueFalseSubject.mention,
        correct: jeanBaptiste,
        bookOccurrences: [
          ...occurrences,
          // Homonyme volontaire : même nom affiché → doit être exclu.
          occ(
            const Entity(
              id: 'PERS:autre-jb',
              type: 'PERS',
              displayName: 'Jean-Baptiste',
            ),
            'Mark.1.5',
            5,
          ),
        ],
        gridRow: 5,
        seed: seed,
        corpusVersion: 't',
        start: 0,
        end: 3,
      );
      if (q == null) continue;
      final key = q.answerKey as TrueFalseAnswerKey;
      if (!key.isTrue) {
        falseQ = q;
        break;
      }
    }
    expect(falseQ, isNotNull);
    expect(falseQ!.prompt, isNot(contains('Jean-Baptiste')));
    // Le faux nomme une autre entité (Pierre, Jésus, Jean apôtre, Hérode…).
    expect(
      falseQ.prompt.contains('Jean, fils de Zébédée') ||
          falseQ.prompt.contains('Jésus') ||
          falseQ.prompt.contains('Simon Pierre') ||
          falseQ.prompt.contains('Hérode Antipas'),
      isTrue,
    );
  });

  test('sur 1 000 tirages : 45–55 % de vrai, passage exact', () {
    final v = verse(
      'Mark.4.39',
      'S’étant réveillé, il menaça le vent, et dit à la mer: '
          'Silence! Tais-toi!',
    );
    var generated = 0;
    var trues = 0;
    for (var seed = 0; seed < 1000; seed++) {
      final q = generateTrueFalse(
        verse: v,
        sensitiveOutOfContext: false,
        subject: TrueFalseSubject.speaker,
        correct: jesus,
        bookOccurrences: occurrences,
        gridRow: 5,
        seed: seed,
        corpusVersion: 't',
        pericopes: pericopes,
        sameRoleEntityIds: {pierre.id, herode.id, jeanBaptiste.id},
        start: v.text.indexOf('Silence'),
        end: v.text.length - 1,
      );
      if (q == null) continue;
      generated++;
      expect(questionProblems(q, verses: {v.id: v}), isEmpty);
      expect((q.passage.single as TextSegment).text, v.text);
      if ((q.answerKey as TrueFalseAnswerKey).isTrue) trues++;
    }
    expect(generated, greaterThan(900));
    final ratio = trues / generated;
    expect(ratio, greaterThanOrEqualTo(0.45));
    expect(ratio, lessThanOrEqualTo(0.55));
  });

  test('InMemoryCorpus.markSample : parole Mark.4.39', () async {
    final mem = InMemoryCorpus.markSample();
    final v = (await mem.verse('Mark.4.39'))!;
    final ann = (await mem.annotation('Mark.4.39'))!;
    expect(ann.sensitiveOutOfContext, isFalse);
    final entities = {for (final e in await mem.entities('Mark')) e.id: e};
    final speakers = await mem.speakers('Mark');
    final speech = speakers.singleWhere((s) => s.verseId == 'Mark.4.39');
    final correct = entities[speech.entityId]!;
    final verses = mem.allVerses;
    final ordinals = {for (var i = 0; i < verses.length; i++) verses[i].id: i};
    final occs = [
      for (final s in speakers)
        if (entities[s.entityId] != null)
          WhoEntityOccurrence(
            entity: entities[s.entityId]!,
            verseId: s.verseId,
            chapter: int.parse(s.verseId.split('.')[1]),
            ordinal: ordinals[s.verseId]!,
          ),
      occ(pierre, 'Mark.8.29', 200),
      occ(herode, 'Mark.6.14', 150),
      occ(jeanApotre, 'Mark.1.19', 10),
    ];
    final q = generateTrueFalse(
      verse: v,
      sensitiveOutOfContext: ann.sensitiveOutOfContext,
      subject: TrueFalseSubject.speaker,
      correct: correct,
      bookOccurrences: occs,
      gridRow: 5,
      seed: 11,
      corpusVersion: markSampleCorpusVersion,
      pericopes: await mem.pericopes('Mark'),
      sameRoleEntityIds: {
        for (final s in speakers)
          if (s.entityId != correct.id) s.entityId,
      },
      start: speech.start,
      end: speech.end,
    );
    expect(q, isNotNull);
    expect(
      questionProblems(q!, verses: {for (final x in verses) x.id: x}),
      isEmpty,
    );
  });
}
