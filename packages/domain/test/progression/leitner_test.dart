// LUM-073 : révision Leitner — simulation sur 60 jours avec une horloge
// factice, échec en boîte 4, aucun effet sur la couverture.
import 'package:domain/domain.dart';
import 'package:domain/testing/testing.dart';
import 'package:test/test.dart';

import '../support/journal_builder.dart';

void main() {
  late JournalBuilder j;
  setUp(() => j = JournalBuilder());

  JournalEvent revoir(String verse, int day, {bool correct = true}) => j.answer(
    [verse],
    when: at(day),
    kind: SeriesKind.review,
    seriesId: 'r$day',
    correct: correct,
  );

  test('simulation sur 60 jours : réussi à chaque fois, sort au jour 55', () {
    // Faux en découverte au jour 0, puis juste à chaque échéance.
    final journal = <JournalEvent>[
      j.answer(['Mark.1.1'], when: at(0), correct: false),
    ];
    final echeances = <int>[];
    for (var jour = 0; jour <= 60; jour++) {
      final etat = projectJournal(journal).book('Mark');
      final dus = dueItems(etat, at(jour, 12 * 60));
      if (dus.isNotEmpty) {
        echeances.add(jour);
        journal.add(revoir('Mark.1.1', jour));
      }
    }
    // Boîtes 1 à 5 : 1, 3, 7, 14 et 30 jours (1, 4, 11, 25, 55).
    expect(echeances, [1, 4, 11, 25, 55]);
    expect(projectJournal(journal).book('Mark').revision, isEmpty);
  });

  test('boîtes et échéances pas à pas', () {
    final journal = [
      j.answer(['Mark.1.1'], when: at(0), correct: false),
      revoir('Mark.1.1', 1),
      revoir('Mark.1.1', 4),
    ];
    final item = projectJournal(journal).book('Mark').revision['Mark.1.1']!;
    expect(item.box, 3);
    expect(item.dueAt, at(11));
    expect(item.lastPatternId, PatternId.fillBlankChoice);
  });

  test('un échec en boîte 4 renvoie en boîte 1', () {
    final journal = [
      j.answer(['Mark.1.1'], when: at(0), correct: false),
      revoir('Mark.1.1', 1),
      revoir('Mark.1.1', 4),
      revoir('Mark.1.1', 11), // passe en boîte 4
      revoir('Mark.1.1', 25, correct: false),
    ];
    final item = projectJournal(journal).book('Mark').revision['Mark.1.1']!;
    expect(item.box, 1);
    expect(item.dueAt, at(26));
  });

  test('une réponse après la fin de série ne touche ni Leitner ni seen', () {
    final journal = [
      j.series(SeriesEventType.started, when: at(0), seriesId: 's1'),
      j.answer(['Mark.1.1'], when: at(0, 1), seriesId: 's1', correct: false),
      j.series(
        SeriesEventType.completed,
        when: at(0, 2),
        seriesId: 's1',
        questionCount: 1,
      ),
      j.answer(['Mark.1.2'], when: at(0, 3), seriesId: 's1', correct: false),
    ];
    final etat = projectJournal(journal).book('Mark');
    expect(etat.seen.keys, {'Mark.1.1'});
    expect(etat.revision.keys, {'Mark.1.1'});
    expect(etat.series['s1']!.answers, hasLength(1));
  });

  test('une réponse juste en découverte n\'entre pas en révision', () {
    final etat = projectJournal([
      j.answer(['Mark.1.1'], when: at(0)),
    ]).book('Mark');
    expect(etat.revision, isEmpty);
  });

  test('une question à plusieurs versets met chacun en révision', () {
    final etat = projectJournal([
      j.answer(['Mark.1.1', 'Mark.1.2'], when: at(0), correct: false),
    ]).book('Mark');
    expect(etat.revision.keys, {'Mark.1.1', 'Mark.1.2'});
  });

  test('versets dus et proposition de révision à partir de 5', () {
    final journal = [
      for (var v = 1; v <= 5; v++)
        j.answer(['Mark.1.$v'], when: at(0, v), correct: false),
    ];
    final etat = projectJournal(journal).book('Mark');
    expect(dueItems(etat, at(0, 30)), isEmpty);
    expect(dueItems(etat, at(1, 3)), hasLength(3)); // échéances à +1 jour
    expect(isReviewAvailable(etat, at(1, 3)), isFalse);
    expect(isReviewAvailable(etat, at(1, 5)), isTrue);
    expect(dueItems(etat, at(2)).map((i) => i.verseId), [
      'Mark.1.1',
      'Mark.1.2',
      'Mark.1.3',
      'Mark.1.4',
      'Mark.1.5',
    ]);
  });

  test(
    'l\'heure de l\'appareil ne bloque rien : échéances depuis occurredAt',
    () {
      final etat = projectJournal([
        j.answer(['Mark.1.1'], when: at(10), correct: false),
      ]).book('Mark');
      // L'appareil est revenu au jour 3 : l'échéance (jour 11) attend, sans
      // erreur ni blocage ; elle arrive normalement le jour 11.
      expect(dueItems(etat, at(3)), isEmpty);
      expect(dueItems(etat, at(11)), hasLength(1));
    },
  );

  test('la révision ne change ni le pourcentage ni les niveaux', () {
    final livre = facts(levels: 2, perLevel: 20);
    final decouverte = [
      for (var v = 1; v <= 10; v++)
        j.answer(['Mark.1.$v'], when: at(0, v), correct: false),
    ];
    final avant = bookProgress(projectJournal(decouverte).book('Mark'), livre);
    final apres = bookProgress(
      projectJournal([
        ...decouverte,
        for (var v = 1; v <= 10; v++) revoir('Mark.1.$v', 1),
      ]).book('Mark'),
      livre,
    );
    expect(apres, avant);
  });

  test('une remise à zéro vide la file de révision', () {
    final etat = projectJournal([
      j.answer(['Mark.1.1'], when: at(0), correct: false),
      j.reset(when: at(1)),
    ]).book('Mark');
    expect(etat.revision, isEmpty);
  });

  group('JournalProgressTracker (interface ProgressTracker)', () {
    const tracker = JournalProgressTracker();
    final livre = facts(levels: 1, perLevel: 20);

    test('versets vus, progression, révision', () {
      final journal = [
        j.answer(['Mark.1.1'], when: at(0)),
        j.answer(['Mark.1.2'], when: at(0, 1), correct: false),
      ];
      expect(tracker.seenVerseIds('Mark', journal), {'Mark.1.1', 'Mark.1.2'});
      expect(tracker.bookProgress(livre, journal).seenEligibleCount, 2);
      expect(tracker.revisionItems('Mark', journal).single.verseId, 'Mark.1.2');
      expect(tracker.dueRevisionItems('Mark', journal, at(0, 2)), isEmpty);
      expect(tracker.dueRevisionItems('Mark', journal, at(2)), hasLength(1));
    });

    test('état d\'une série d\'après le journal', () async {
      final serie = (await const FakeSeriesGenerator().buildSeries(
        const SeriesRequest(
          seriesId: 's1',
          profileId: 'profil-1',
          bookId: 'Mark',
          level: 1,
          kind: SeriesKind.discovery,
          index: 0,
        ),
      ))!;
      expect(tracker.seriesState(serie, []), SeriesState.inProgress);
      final journal = [
        j.series(SeriesEventType.started, when: at(0)),
        for (final (i, q) in serie.questions.indexed)
          j.answer(
            q.supportVerseIds,
            when: at(0, i + 1),
            fingerprint: q.fingerprint,
            correct: i > 0, // 6 sur 7, au-dessus de 60 % (ligne 3)
          ),
        j.series(SeriesEventType.completed, when: at(0, 30)),
      ];
      expect(tracker.seriesState(serie, journal), SeriesState.passed);
      expect(
        tracker.seriesState(serie, journal.take(4).toList()),
        SeriesState.inProgress,
      );
    });

    test('nouveaux paliers : franchis et pas encore affichés', () {
      const avant = BookProgress(
        bookId: 'Mark',
        seenEligibleCount: 1,
        eligibleCount: 20,
      );
      const apres = BookProgress(
        bookId: 'Mark',
        seenEligibleCount: 6,
        eligibleCount: 20,
      );
      expect(tracker.newMilestones(avant, apres, []), [10, 25]);
      expect(
        tracker.newMilestones(avant, apres, [j.milestone(10, when: at(0))]),
        [25],
      );
    });
  });
}
