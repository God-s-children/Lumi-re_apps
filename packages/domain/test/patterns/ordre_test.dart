// LUM-048 : patron ORDRE.
library;

import 'package:domain/domain.dart';
import 'package:domain/testing/testing.dart';
import 'package:test/test.dart';

void main() {
  StoryEvent evt(int rank, String verseId, String label) => StoryEvent(
    id: 'EVT:tempete-$rank',
    bookId: 'Mark',
    sequence: 'tempete-apaisee',
    rank: rank,
    label: label,
    keyVerseId: verseId,
    verseIds: [verseId],
  );

  final sequence = [
    evt(1, 'Mark.4.35', 'Passons à l’autre bord.'),
    evt(2, 'Mark.4.37', 'Il s’éleva un grand tourbillon'),
    evt(3, 'Mark.4.38', 'Ils le réveillèrent'),
    evt(4, 'Mark.4.39', 'Silence! Tais-toi!'),
    evt(
      5,
      'Mark.4.41',
      'Quel est donc celui-ci, à qui obéissent même le vent et la mer?',
    ),
  ];

  test('sans palier B : patron indisponible', () {
    expect(
      generateOrder(
        bookEvents: sequence,
        hasTierB: false,
        gridRow: 4,
        seed: 1,
        corpusVersion: 't',
      ),
      isNull,
    );
  });

  test('trop peu d’événements : patron indisponible', () {
    expect(
      generateOrder(
        bookEvents: sequence.take(2).toList(),
        hasTierB: true,
        gridRow: 4,
        seed: 1,
        corpusVersion: 't',
      ),
      isNull,
    );
  });

  test('ligne 4 : 3 événements, ordre = rangs, mélange non identité', () {
    final q = generateOrder(
      bookEvents: sequence,
      hasTierB: true,
      gridRow: 4,
      seed: 42,
      corpusVersion: 't',
    )!;
    expect(q.patternId, PatternId.order);
    expect(q.passage, isEmpty);
    expect(q.passageVerseId, isNull);
    final key = q.answerKey as OrderingAnswerKey;
    expect(key.items, hasLength(3));
    expect(key.correctOrder, hasLength(3));
    expect(q.supportVerseIds, hasLength(3));

    // L'ordre attendu suit les rangs annotés.
    final labelToRank = {for (final e in sequence) e.label: e.rank};
    final ranksInStoryOrder = [
      for (final i in key.correctOrder) labelToRank[key.items[i]]!,
    ];
    expect(ranksInStoryOrder, orderedEquals([...ranksInStoryOrder]..sort()));

    // Mélange ≠ identité pour n ≥ 3.
    expect(
      key.correctOrder,
      isNot(equals([for (var i = 0; i < key.items.length; i++) i])),
    );

    expect(questionProblems(q), isEmpty);
    expect(
      generateOrder(
        bookEvents: sequence,
        hasTierB: true,
        gridRow: 4,
        seed: 42,
        corpusVersion: 't',
      ),
      q,
    );
  });

  test('ligne 10 : 5 événements consécutifs', () {
    final q = generateOrder(
      bookEvents: sequence,
      hasTierB: true,
      gridRow: 10,
      seed: 7,
      corpusVersion: 't',
    )!;
    final key = q.answerKey as OrderingAnswerKey;
    expect(key.items, hasLength(5));
    expect(q.supportVerseIds, hasLength(5));
    expect(key.correctOrder, isNot(equals([0, 1, 2, 3, 4])));
    final labelToRank = {for (final e in sequence) e.label: e.rank};
    final ranks = [
      for (final i in key.correctOrder) labelToRank[key.items[i]]!,
    ];
    expect(ranks, [1, 2, 3, 4, 5]);
    expect(questionProblems(q), isEmpty);
  });

  test('versets clés déjà vus exclus', () {
    final q = generateOrder(
      bookEvents: sequence,
      hasTierB: true,
      gridRow: 4,
      seed: 3,
      corpusVersion: 't',
      seenKeyVerseIds: {'Mark.4.35', 'Mark.4.37', 'Mark.4.38'},
    );
    // Il reste 2 événements → pas assez pour 3.
    expect(q, isNull);
  });

  test('un seul événement du niveau : complété par la même séquence, sans '
      'le marquer vu (#229)', () {
    for (var seed = 0; seed < 60; seed++) {
      for (final row in [4, 8, 10]) {
        final q = generateOrder(
          bookEvents: sequence,
          hasTierB: true,
          gridRow: row,
          seed: seed,
          corpusVersion: 't',
          allowedKeyVerseIds: {'Mark.4.38', 'Mark.9.1'},
        )!;
        final items = (q.answerKey as OrderingAnswerKey).items;
        expect(q.supportVerseIds, ['Mark.4.38']);
        expect(items, contains('Ils le réveillèrent'));
        expect(q.contextVerseIds, hasLength(items.length - 1));
        expect(q.contextVerseIds, isNot(contains('Mark.4.38')));
        expect(questionProblems(q), isEmpty);
        // Le client d'une partie ne reçoit pas les versets clés.
        expect(questionPublique(q), isNot(contains('contextVerseIds')));
      }
    }
  });

  test('aucun événement du niveau : pas de question', () {
    expect(
      generateOrder(
        bookEvents: sequence,
        hasTierB: true,
        gridRow: 4,
        seed: 1,
        corpusVersion: 't',
        allowedKeyVerseIds: {'Mark.9.1'},
      ),
      isNull,
    );
  });

  test('libellés en double : dédupliqués ou indisponible (D24)', () {
    final withDupes = [
      evt(1, 'Mark.4.35', 'Voici le maison et'),
      evt(2, 'Mark.4.36', 'Voici le nuage et'),
      evt(3, 'Mark.4.37', 'Voici le maison et'),
      evt(4, 'Mark.4.38', 'Voici le vent et'),
      evt(5, 'Mark.4.39', 'Voici le maison et'),
    ];
    // 3 libellés distincts seulement → assez pour la ligne 4 (need=3).
    final q = generateOrder(
      bookEvents: withDupes,
      hasTierB: true,
      gridRow: 4,
      seed: 1,
      corpusVersion: 't',
    );
    expect(q, isNotNull);
    final key = q!.answerKey as OrderingAnswerKey;
    expect(key.items.toSet(), hasLength(key.items.length));
    expect(questionProblems(q), isEmpty);

    // 2 libellés distincts seulement → null.
    expect(
      generateOrder(
        bookEvents: [
          evt(1, 'Mark.4.35', 'Même libellé'),
          evt(2, 'Mark.4.36', 'Autre'),
          evt(3, 'Mark.4.37', 'Même libellé'),
          evt(4, 'Mark.4.38', 'Même libellé'),
        ],
        hasTierB: true,
        gridRow: 4,
        seed: 1,
        corpusVersion: 't',
      ),
      isNull,
    );
  });

  test('InMemoryCorpus.markSample : séquence tempête', () async {
    final mem = InMemoryCorpus.markSample();
    final events = await mem.storyEvents('Mark');
    expect(events, hasLength(5));
    final q = generateOrder(
      bookEvents: events,
      hasTierB: true,
      gridRow: 4,
      seed: 11,
      corpusVersion: markSampleCorpusVersion,
    );
    expect(q, isNotNull);
    expect(questionProblems(q!), isEmpty);
    expect(q.supportVerseIds.every((id) => id.startsWith('Mark.4.')), isTrue);
  });
}
