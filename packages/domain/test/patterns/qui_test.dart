// LUM-047 : patron QUI.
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
  const foule = Entity(
    id: 'GROUPE:foule',
    type: 'GROUPE',
    displayName: 'La foule',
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

  (int, int) span(String text, String needle) {
    final start = text.indexOf(needle);
    expect(start, greaterThanOrEqualTo(0), reason: '« $needle » absent');
    return (start, start + needle.length - 1);
  }

  test('parole dont le nom est visible : pas de question (D26)', () {
    const text = 'Pierre lui répondit: Tu es le Christ.';
    const sansNom = 'Il lui répondit: Tu es le Christ.';
    Question? poser(String t, List<String> contexte) {
      final (start, end) = span(t, 'Tu es le Christ.');
      return generateWho(
        verse: verse('Mark.8.29', t),
        kind: WhoKind.speaker,
        correct: pierre,
        bookOccurrences: [
          occ(pierre, 'Mark.8.29', 100),
          occ(jesus, 'Mark.8.27', 98),
          occ(jeanBaptiste, 'Mark.8.28', 99),
          occ(herode, 'Mark.6.14', 50),
          occ(jeanApotre, 'Mark.9.2', 110),
        ],
        gridRow: 2,
        seed: 42,
        corpusVersion: 't',
        contextTexts: contexte,
        start: start,
        end: end,
      );
    }

    expect(poser(text, const []), isNull);
    expect(poser(sansNom, const ['Pierre le suivait.']), isNull);
    expect(poser(sansNom, const ['Jésus le suivait.']), isNotNull);
  });

  test('la précision après la virgule ne compte pas comme le nom', () {
    expect(nameVisible(jeanApotre, ['le fils de Zébédée dit']), isFalse);
    expect(nameVisible(jeanApotre, ['Jean lui dit']), isTrue);
  });

  test('Marc 8:29 : Qui a dit… ?, réponse Simon Pierre', () {
    const text =
        'Il leur demanda: Et vous, qui dites-vous que je suis? '
        'Il lui répondit: Tu es le Christ.';
    final v = verse('Mark.8.29', text);
    final quote = 'Tu es le Christ.';
    final (start, end) = span(text, quote);
    final occurrences = [
      occ(pierre, 'Mark.8.29', 100),
      occ(jesus, 'Mark.8.27', 98),
      occ(jeanBaptiste, 'Mark.8.28', 99),
      occ(herode, 'Mark.6.14', 50),
      occ(jeanApotre, 'Mark.9.2', 110),
    ];
    final q = generateWho(
      verse: v,
      kind: WhoKind.speaker,
      correct: pierre,
      bookOccurrences: occurrences,
      gridRow: 2,
      seed: 42,
      corpusVersion: 't',
      start: start,
      end: end,
    )!;
    expect(q.patternId, PatternId.who);
    expect(q.prompt, 'Qui a dit cela ?');
    expect(
      (q.passage.single as TextSegment).text,
      'Tu es le Christ.',
    );
    final key = q.answerKey as ChoiceAnswerKey;
    expect(key.choices, hasLength(4));
    expect(key.choices[key.correctIndex].parts.single, 'Simon Pierre');
    expect(key.choices.map((c) => c.parts.single), isNot(contains('La foule')));
    expect(questionProblems(q, verses: {v.id: v}), isEmpty);
    expect(
      generateWho(
        verse: v,
        kind: WhoKind.speaker,
        correct: pierre,
        bookOccurrences: occurrences,
        gridRow: 2,
        seed: 42,
        corpusVersion: 't',
        start: start,
        end: end,
      ),
      q,
    );
  });

  test('exclu_qui : patron indisponible', () {
    const text = 'La foule criait: Crucifie-le!';
    final v = verse('Mark.15.13', text);
    final (start, end) = span(text, 'Crucifie-le!');
    expect(
      generateWho(
        verse: v,
        kind: WhoKind.speaker,
        correct: foule,
        bookOccurrences: [
          occ(foule, 'Mark.15.13', 1),
          occ(jesus, 'Mark.15.1', 0),
        ],
        gridRow: 1,
        seed: 1,
        corpusVersion: 't',
        start: start,
        end: end,
        excludedFromWho: true,
      ),
      isNull,
    );
  });

  test(
    'Jean-Baptiste : ne propose pas Jean l’apôtre sous le seul nom « Jean »',
    () {
      const text =
          'Jean parut dans le désert, baptisant et prêchant le baptême.';
      final v = verse('Mark.1.4', text);
      final (start, end) = span(text, 'Jean');
      final occurrences = [
        occ(jeanBaptiste, 'Mark.1.4', 4),
        occ(jeanApotre, 'Mark.1.19', 19),
        occ(jesus, 'Mark.1.9', 9),
        occ(pierre, 'Mark.1.16', 16),
        occ(herode, 'Mark.6.14', 80),
      ];
      final q = generateWho(
        verse: v,
        kind: WhoKind.mention,
        correct: jeanBaptiste,
        bookOccurrences: occurrences,
        gridRow: 1,
        seed: 7,
        corpusVersion: 't',
        start: start,
        end: end,
      )!;
      final key = q.answerKey as ChoiceAnswerKey;
      expect(key.choices[key.correctIndex].parts.single, 'Jean-Baptiste');
      for (final c in key.choices) {
        expect(
          c.parts.single,
          isNot(equals('Jean')),
          reason: 'choix ambigu « ${c.parts.single} »',
        );
      }
      final labels = key.choices.map((c) => c.parts.single).toSet();
      // Les deux Jean peuvent coexister : noms affichés distincts.
      expect(
        labels.intersection({'Jean-Baptiste', 'Jean, fils de Zébédée'}).length,
        lessThanOrEqualTo(2),
      );
      expect(questionProblems(q, verses: {v.id: v}), isEmpty);
    },
  );

  test('noms affichés identiques exclus des distracteurs', () {
    const ambigu = Entity(
      id: 'PERS:autre-jean',
      type: 'PERS',
      displayName: 'Jean-Baptiste', // même libellé → exclu
    );
    const text = 'Jean baptisait.';
    final v = verse('Mark.1.4', text);
    final (start, end) = span(text, 'Jean');
    final q = generateWho(
      verse: v,
      kind: WhoKind.mention,
      correct: jeanBaptiste,
      bookOccurrences: [
        occ(jeanBaptiste, 'Mark.1.4', 1),
        occ(ambigu, 'Mark.1.5', 2),
        // L'homonyme qui rend la question possible (#229).
        occ(jeanApotre, 'Mark.1.19', 6),
        occ(jesus, 'Mark.1.9', 3),
        occ(pierre, 'Mark.1.16', 4),
        occ(herode, 'Mark.6.14', 5),
      ],
      gridRow: 1,
      seed: 3,
      corpusVersion: 't',
      start: start,
      end: end,
    )!;
    final labels = (q.answerKey as ChoiceAnswerKey).choices
        .map((c) => c.parts.single)
        .toList();
    expect(labels.where((l) => l == 'Jean-Baptiste'), hasLength(1));
  });

  test('InMemoryCorpus.markSample : parole de Jésus en Mark.4.39', () async {
    final mem = InMemoryCorpus.markSample();
    final v = (await mem.verse('Mark.4.39'))!;
    final speakers = await mem.speakers('Mark');
    final speech = speakers.singleWhere((s) => s.verseId == 'Mark.4.39');
    final entities = {for (final e in await mem.entities('Mark')) e.id: e};
    final correct = entities[speech.entityId]!;
    final verses = mem.allVerses;
    final ordinals = {for (var i = 0; i < verses.length; i++) verses[i].id: i};
    final occurrences = [
      for (final s in speakers)
        if (entities.containsKey(s.entityId))
          WhoEntityOccurrence(
            entity: entities[s.entityId]!,
            verseId: s.verseId,
            chapter: int.parse(s.verseId.split('.')[1]),
            ordinal: ordinals[s.verseId]!,
          ),
      for (final m in await mem.mentions('Mark'))
        if (entities.containsKey(m.entityId))
          WhoEntityOccurrence(
            entity: entities[m.entityId]!,
            verseId: m.verseId,
            chapter: int.parse(m.verseId.split('.')[1]),
            ordinal: ordinals[m.verseId]!,
          ),
    ];
    // Ajoute des PERS hors sample pour atteindre 4 choix (ligne 2).
    final enriched = [
      ...occurrences,
      occ(pierre, 'Mark.8.29', 200),
      occ(jeanApotre, 'Mark.1.19', 10),
      occ(herode, 'Mark.6.14', 90),
    ];
    final q = generateWho(
      verse: v,
      kind: WhoKind.speaker,
      correct: correct,
      bookOccurrences: enriched,
      gridRow: 2,
      seed: 11,
      corpusVersion: markSampleCorpusVersion,
      start: speech.start,
      end: speech.end,
      contextVerseIds: const [
        'Mark.4.37',
        'Mark.4.38',
        'Mark.4.40',
        'Mark.4.41',
      ],
    );
    expect(q, isNotNull);
    expect(
      questionProblems(q!, verses: {for (final x in verses) x.id: x}),
      isEmpty,
    );
    final key = q.answerKey as ChoiceAnswerKey;
    expect(key.choices[key.correctIndex].parts.single, 'Jésus');
  });
}
