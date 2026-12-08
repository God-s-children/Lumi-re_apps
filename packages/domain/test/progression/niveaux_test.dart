// LUM-072 : validation des séries, ouverture et épuisement des niveaux,
// livre couvert, états. Chaque transition d'état a son test.
import 'package:domain/domain.dart';
import 'package:test/test.dart';

import '../support/journal_builder.dart';

void main() {
  late JournalBuilder j;
  setUp(() => j = JournalBuilder());

  /// Une série de découverte complète : [correct] justes sur [total], sur
  /// les versets [from] à [from] + [total] - 1 du niveau [level].
  List<JournalEvent> serie(
    String id, {
    required int correct,
    required int total,
    int level = 1,
    int from = 1,
    int day = 0,
    bool complete = true,
    int? questions,
  }) => [
    j.series(
      SeriesEventType.started,
      when: at(day),
      seriesId: id,
      level: level,
      questionCount: questions ?? total,
    ),
    for (var q = 0; q < total; q++)
      j.answer(
        ['Mark.$level.${from + q}'],
        when: at(day, q + 1),
        seriesId: id,
        level: level,
        correct: q < correct,
      ),
    if (complete)
      j.series(
        SeriesEventType.completed,
        when: at(day, total + 1),
        seriesId: id,
        level: level,
      ),
  ];

  BookState etat(List<JournalEvent> journal) =>
      projectJournal(journal).book('Mark');

  group('validation d\'une série (PROG-06, Q7)', () {
    test('ligne 4 : 69 % n\'est pas validé, 70 % l\'est', () {
      final niveau4 = facts(levels: 4, perLevel: 200);
      final s69 = etat(serie('a', correct: 69, total: 100, level: 4));
      final s70 = etat(serie('b', correct: 7, total: 10, level: 4));
      expect(passedDiscoverySeries(s69, niveau4, 4), 0);
      expect(passedDiscoverySeries(s70, niveau4, 4), 1);
      expect(
        seriesStateOf(s69.series['a']!, gridRow: 4, questionCount: 100),
        SeriesState.failed,
      );
      expect(
        seriesStateOf(s70.series['b']!, gridRow: 4, questionCount: 10),
        SeriesState.passed,
      );
    });

    test('seuils 60 % (lignes 1 à 3) et 75 % (lignes 7 à 10)', () {
      final s = etat(serie('a', correct: 6, total: 10)).series['a']!;
      expect(reachesThreshold(s, 1), isTrue);
      expect(reachesThreshold(s, 4), isFalse);
      final t = etat(serie('b', correct: 15, total: 20)).series['b']!;
      expect(reachesThreshold(t, 7), isTrue);
      expect(seriesScore(t), 0.75);
    });

    test('en cours, abandonnée, ou incomplète : jamais validée', () {
      final enCours = etat(serie('a', correct: 10, total: 10, complete: false));
      expect(
        seriesStateOf(enCours.series['a']!, gridRow: 1, questionCount: 10),
        SeriesState.inProgress,
      );
      final abandon = etat([
        ...serie('b', correct: 3, total: 3, complete: false),
        j.series(SeriesEventType.abandoned, when: at(1), seriesId: 'b'),
      ]);
      expect(
        seriesStateOf(abandon.series['b']!, gridRow: 1, questionCount: 10),
        SeriesState.abandoned,
      );
      // 5 réponses justes sur une série de 10 questions.
      final incomplete = etat(serie('c', correct: 5, total: 5, questions: 10));
      expect(
        seriesStateOf(incomplete.series['c']!, gridRow: 1, questionCount: 10),
        SeriesState.failed,
      );
    });

    test("relecture d'Elie : une série incomplète ne valide rien", () {
      // Deux séries « terminées » de 10 questions, avec seulement 2
      // réponses, justes, chacune.
      final livre = facts(levels: 2, perLevel: 100);
      final e = etat([
        ...serie('a', correct: 2, total: 2, questions: 10),
        ...serie('b', correct: 2, total: 2, questions: 10, from: 11, day: 1),
      ]);
      expect(passedDiscoverySeries(e, livre, 1), 0);
      expect(bookProgress(e, livre).unlockedLevels, [1]);
      expect(seriesScore(e.series['a']!), 0.2); // 2 sur 10 questions
    });

    test('score divisé par le nombre de questions, pas de réponses', () {
      final s = etat(serie('a', correct: 7, total: 8, questions: 10));
      expect(seriesScore(s.series['a']!), 0.7);
      expect(reachesThreshold(s.series['a']!, 4), isFalse); // incomplète
      final sansNombre = etat([
        j.series(SeriesEventType.started, when: at(0), seriesId: 'x'),
        j.answer(['Mark.1.1'], when: at(0, 1), seriesId: 'x'),
        j.series(SeriesEventType.completed, when: at(0, 2), seriesId: 'x'),
      ]).series['x']!;
      expect(seriesScore(sansNombre), 0);
      expect(reachesThreshold(sansNombre, 1), isFalse);
    });

    test('seule la première réponse à une question compte', () {
      final s = etat([
        j.series(SeriesEventType.started, when: at(0)),
        j.answer(
          ['Mark.1.1'],
          when: at(0, 1),
          fingerprint: 'q1',
          correct: false,
        ),
        j.answer(['Mark.1.1'], when: at(0, 2), fingerprint: 'q1'),
      ]).series['s1']!;
      expect(s.answers, {'q1': false});
    });

    test('une série terminée ne change plus', () {
      final s = etat([
        ...serie('a', correct: 0, total: 2),
        j.series(SeriesEventType.abandoned, when: at(1), seriesId: 'a'),
        j.answer(['Mark.1.9'], when: at(1, 1), seriesId: 'a'),
      ]).series['a']!;
      expect(s.outcome, SeriesEventType.completed);
      expect(s.answers, hasLength(2));
    });
  });

  group('ouverture des niveaux (PROG-05)', () {
    final livre = facts(levels: 3, perLevel: 100);

    test('le niveau 1 est ouvert d\'office, les autres verrouillés', () {
      final etats = levelStates(etat([]), livre);
      expect(etats, {
        1: LevelState.open,
        2: LevelState.locked,
        3: LevelState.locked,
      });
    });

    test('une série commencée met le niveau « en cours »', () {
      final e = etat(serie('a', correct: 1, total: 10, complete: false));
      expect(levelStates(e, livre)[1], LevelState.inProgress);
    });

    test('deux séries validées ouvrent le niveau suivant', () {
      final une = etat(serie('a', correct: 10, total: 10));
      expect(bookProgress(une, livre).unlockedLevels, [1]);
      final deux = etat([
        ...serie('a', correct: 10, total: 10),
        ...serie('b', correct: 8, total: 10, from: 11, day: 1),
      ]);
      expect(bookProgress(deux, livre).unlockedLevels, [1, 2]);
      expect(bookProgress(deux, livre).passedSeriesByLevel, {1: 2});
      expect(levelStates(deux, livre)[2], LevelState.open);
    });

    test('une série non validée ne compte pas', () {
      final e = etat([
        ...serie('a', correct: 10, total: 10),
        ...serie('b', correct: 5, total: 10, from: 11, day: 1),
      ]);
      expect(bookProgress(e, livre).unlockedLevels, [1]);
    });

    test('les séries de révision ne comptent pas', () {
      final e = etat([
        for (final id in ['r1', 'r2']) ...[
          j.series(
            SeriesEventType.started,
            when: at(0),
            seriesId: id,
            kind: SeriesKind.review,
          ),
          j.answer(
            ['Mark.1.1'],
            when: at(0, 1),
            seriesId: id,
            kind: SeriesKind.review,
          ),
          j.series(
            SeriesEventType.completed,
            when: at(0, 2),
            seriesId: id,
            kind: SeriesKind.review,
          ),
        ],
      ]);
      expect(bookProgress(e, livre).unlockedLevels, [1]);
    });

    test('un niveau épuisé ouvre le suivant, même sans validation', () {
      final petit = facts(levels: 3, perLevel: 12);
      // 3 versets vus sur 12 : il en reste 9, moins que 10.
      final e = etat(serie('a', correct: 0, total: 3));
      final p = bookProgress(e, petit);
      expect(p.exhaustedLevels, [1]);
      expect(p.unlockedLevels, [1, 2]);
      expect(levelStates(e, petit)[1], LevelState.completed);
    });
  });

  group('livre couvert (PROG-08)', () {
    test('un livre d\'un seul niveau peut atteindre 100 %', () {
      final court = facts(levels: 1, perLevel: 12);
      final e = etat(serie('a', correct: 12, total: 12));
      final p = bookProgress(e, court);
      expect(p.displayedPercentage, 100);
      expect(p.state, BookProgressState.covered);
      expect(levelStates(e, court), {1: LevelState.completed});
    });

    test('états du livre : non commencé, en cours, couvert', () {
      final court = facts(levels: 1, perLevel: 12);
      expect(bookProgress(etat([]), court).state, BookProgressState.notStarted);
      expect(
        bookProgress(etat(serie('a', correct: 5, total: 6)), court).state,
        BookProgressState.inProgress,
      );
    });

    test('livre à un seul niveau : 5 versets suffisent pour une série', () {
      final court = facts(levels: 1, perLevel: 12);
      final e = etat(serie('a', correct: 7, total: 7));
      expect(minimumSeriesLength(court), 5);
      expect(isExhausted(e, court, 1), isFalse); // il en reste 5
    });
  });

  group('une seule série de découverte en cours par niveau', () {
    final livre = facts(levels: 2, perLevel: 100);

    test('on reprend la série en cours au lieu d\'en commencer une autre', () {
      final e = etat(serie('a', correct: 2, total: 3, complete: false));
      expect(discoverySeriesInProgress(e, 1)?.seriesId, 'a');
      expect(canStartDiscoverySeries(e, livre, 1), isFalse);
    });

    test('après la fin ou l\'abandon, une nouvelle série est possible', () {
      final fin = etat(serie('a', correct: 2, total: 3));
      expect(canStartDiscoverySeries(fin, livre, 1), isTrue);
      final abandon = etat([
        ...serie('a', correct: 2, total: 3, complete: false),
        j.series(SeriesEventType.abandoned, when: at(1), seriesId: 'a'),
      ]);
      expect(canStartDiscoverySeries(abandon, livre, 1), isTrue);
    });

    test('pas de série sur un niveau verrouillé ou épuisé', () {
      expect(canStartDiscoverySeries(etat([]), livre, 2), isFalse);
      final petit = facts(levels: 2, perLevel: 9);
      expect(canStartDiscoverySeries(etat([]), petit, 1), isFalse);
    });

    test('une série de révision ne bloque pas la découverte', () {
      final e = etat([
        j.series(
          SeriesEventType.started,
          when: at(0),
          seriesId: 'r',
          kind: SeriesKind.review,
        ),
      ]);
      expect(canStartDiscoverySeries(e, livre, 1), isTrue);
    });
  });
}
