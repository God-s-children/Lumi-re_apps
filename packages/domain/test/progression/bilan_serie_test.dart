// LUM-098 : bilan d'une série (score, seuil, pourcentage avant et après,
// paliers, niveaux ouverts ou terminés), événements de palier et contextes
// d'encouragement de fin de série.
import 'package:domain/domain.dart';
import 'package:domain/testing/testing.dart';
import 'package:test/test.dart';

import '../support/journal_builder.dart';

void main() {
  late JournalBuilder j;
  setUp(() => j = JournalBuilder());

  // 2 niveaux de 20 versets : 40 versets éligibles, ligne de grille 1
  // (seuil 60 %) au niveau 1.
  final livre = facts();

  /// Une série de 10 questions, une par verset de `Mark.1.<from…>`.
  Series serie(String id, {int index = 0}) => Series(
    id: id,
    bookId: 'Mark',
    level: 1,
    kind: SeriesKind.discovery,
    index: index,
    seed: 1,
    questions: List.filled(10, FakeSeriesGenerator.sampleQuestions().first),
  );

  /// Le journal d'une série de 10 questions terminée, [correct] justes.
  List<JournalEvent> jouee(
    String id, {
    required int correct,
    int from = 1,
    int index = 0,
    int day = 0,
  }) => [
    j.series(
      SeriesEventType.started,
      when: at(day),
      seriesId: id,
      index: index,
      questionCount: 10,
    ),
    for (var q = 0; q < 10; q++)
      j.answer(
        ['Mark.1.${from + q}'],
        when: at(day, q + 1),
        seriesId: id,
        correct: q < correct,
      ),
    j.series(SeriesEventType.completed, when: at(day, 11), seriesId: id),
  ];

  group('bilan (section 4.6 a)', () {
    test('série validée : score, seuil, pourcentage avant et après', () {
      final r = seriesReport(
        series: serie('a'),
        facts: livre,
        journal: jouee('a', correct: 7),
      );
      expect(r.score, 7);
      expect(r.total, 10);
      expect(r.thresholdPercent, 60);
      expect(r.state, SeriesState.passed);
      expect(r.passed, isTrue);
      expect(r.percentBefore, 0);
      expect(r.percentAfter, 25);
      expect(r.newMilestones, [10, 25]);
      expect(r.unlockedLevels, isEmpty);
      expect(r.completedLevels, isEmpty);
    });

    test('série non validée sous le seuil', () {
      final r = seriesReport(
        series: serie('a'),
        facts: livre,
        journal: jouee('a', correct: 5),
      );
      expect(r.state, SeriesState.failed);
      expect(r.passed, isFalse);
      // Les versets sont vus même si la série n'est pas validée (PROG-03).
      expect(r.percentAfter, 25);
    });

    test('la deuxième série validée ouvre le niveau 2 et termine le 1', () {
      final journal = [
        ...jouee('a', correct: 8),
        ...jouee('b', correct: 9, from: 11, index: 1, day: 1),
      ];
      final r = seriesReport(
        series: serie('b', index: 1),
        facts: livre,
        journal: journal,
      );
      expect(r.seriesIndex, 1);
      expect(r.percentBefore, 25);
      expect(r.percentAfter, 50);
      expect(r.newMilestones, [50]);
      expect(r.unlockedLevels, [2]);
      expect(r.completedLevels, [1]);
    });
  });

  group('paliers : une seule fois (PROG-04)', () {
    test('un palier déjà enregistré n\'est plus nouveau', () {
      final r = seriesReport(
        series: serie('a'),
        facts: livre,
        journal: [
          j.milestone(10, when: at(0)),
          ...jouee('a', correct: 7, day: 1),
        ],
      );
      expect(r.newMilestones, [25]);
    });

    test('après les MilestoneEvent, le même bilan n\'a plus de palier', () {
      final journal = jouee('a', correct: 7);
      final r = seriesReport(
        series: serie('a'),
        facts: livre,
        journal: journal,
      );
      var n = 0;
      final events = milestoneEvents(r, (
        eventId: 'fin-a',
        profileId: 'profil-1',
        deviceId: 'appareil-1',
        occurredAt: at(0, 12),
        corpusVersion: 'test',
        generatorVersion: 'test',
      ), newEventId: () => 'palier-${n++}');
      expect([for (final e in events) e.threshold], [10, 25]);
      expect([for (final e in events) e.eventId], ['palier-0', 'palier-1']);
      expect(events.every((e) => e.bookId == 'Mark'), isTrue);

      final again = seriesReport(
        series: serie('a'),
        facts: livre,
        journal: [...journal, ...events],
      );
      expect(again.newMilestones, isEmpty);
      expect(again.percentAfter, 25);
    });
  });

  group('encouragements de fin de série', () {
    test('palier le plus haut, niveau ouvert, série, niveau terminé', () {
      final r = seriesReport(
        series: serie('b', index: 1),
        facts: livre,
        journal: [
          ...jouee('a', correct: 8),
          ...jouee('b', correct: 9, from: 11, index: 1, day: 1),
        ],
      );
      final contexts = seriesEncouragementContexts(r, eventId: 'fin-b');
      expect(
        [for (final c in contexts) c.trigger],
        [
          EncouragementTrigger.coverageMilestone,
          EncouragementTrigger.levelUnlocked,
          EncouragementTrigger.seriesPassed,
          EncouragementTrigger.levelCompleted,
        ],
      );
      expect(contexts[0].milestone, 50);
      expect(contexts[1].level, 2);
      expect(contexts[2].score, 9);
      expect(contexts[2].total, 10);
      expect(contexts[2].seriesIndex, 1);
      expect(contexts[3].level, 1);
      // Un identifiant par contexte, pour un choix déterministe.
      expect({for (final c in contexts) c.eventId}, hasLength(4));
    });

    test('série non validée : seriesFailed', () {
      final r = seriesReport(
        series: serie('a'),
        facts: livre,
        journal: [
          j.milestone(10, when: at(0)),
          j.milestone(25, when: at(0)),
          ...jouee('a', correct: 2, day: 1),
        ],
      );
      expect(
        [
          for (final c in seriesEncouragementContexts(r, eventId: 'fin-a'))
            c.trigger,
        ],
        [EncouragementTrigger.seriesFailed],
      );
    });

    test('2 messages au plus, dans l\'ordre de priorité', () {
      EncouragementMessage m(String id, EncouragementTrigger t) =>
          EncouragementMessage(id: id, trigger: t, text: 'Message $id.');
      final engine = BankEncouragementEngine.published([
        for (final t in EncouragementTrigger.values)
          m('${t.name}_01', t).copyWith(active: true),
      ]);
      final r = seriesReport(
        series: serie('b', index: 1),
        facts: livre,
        journal: [
          ...jouee('a', correct: 8),
          ...jouee('b', correct: 9, from: 11, index: 1, day: 1),
        ],
      );
      final shown = engine.selectForEvents(
        seriesEncouragementContexts(r, eventId: 'fin-b'),
        const [],
      );
      expect(
        [for (final e in shown) e.trigger],
        [
          EncouragementTrigger.coverageMilestone,
          EncouragementTrigger.levelUnlocked,
        ],
      );
    });
  });

  group('banque publiée', () {
    test('published garde les messages actifs, même sans relecteur', () {
      final engine = BankEncouragementEngine.published(const [
        EncouragementMessage(
          id: 'question_correct_01',
          trigger: EncouragementTrigger.questionCorrect,
          text: 'Juste !',
          active: true,
        ),
        EncouragementMessage(
          id: 'question_incorrect_01',
          trigger: EncouragementTrigger.questionIncorrect,
          text: 'Brouillon.',
        ),
      ]);
      expect(engine.hasMessagesFor(EncouragementTrigger.questionCorrect), true);
      expect(
        engine.hasMessagesFor(EncouragementTrigger.questionIncorrect),
        isFalse,
      );
    });
  });

  group('faits du livre (loadBookFacts)', () {
    test('niveaux, lignes de grille et versets éligibles du corpus', () async {
      final corpus = InMemoryCorpus.markSample();
      final f = await loadBookFacts(corpus, 'Mark');
      expect(f.bookId, 'Mark');
      expect(f.levelCount, 10);
      expect(f.gridRowByLevel[1], 1);
      expect(f.gridRowByLevel[10], 10);
      final niveau1 = await corpus.levelAnnotations('Mark', 1);
      expect(f.eligibleVerseIdsByLevel[1], [
        for (final a in niveau1)
          if (a.eligible) a.verseId,
      ]);
      expect(f.eligibleVerseIdsByLevel[1], isNotEmpty);
      expect(f.eligibleVerseIdsByLevel[3], isEmpty);
    });

    test('un livre inconnu n\'a aucun niveau', () async {
      final f = await loadBookFacts(InMemoryCorpus.markSample(), 'Luke');
      expect(f.levelCount, 0);
      expect(
        bookProgress(
          projectJournal(const []).book('Luke'),
          f,
        ).displayedPercentage,
        0,
      );
    });
  });
}
