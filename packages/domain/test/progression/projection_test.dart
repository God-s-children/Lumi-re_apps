// LUM-071 : pourcentage, palier franchi une seule fois, réinitialisation,
// contexte non marqué.
import 'package:domain/domain.dart';
import 'package:test/test.dart';

import '../support/journal_builder.dart';

void main() {
  final livre = facts(levels: 2, perLevel: 100); // 200 versets éligibles
  late JournalBuilder j;
  setUp(() => j = JournalBuilder());

  /// Une réponse par verset, sur [n] versets du niveau 1, du jour [day].
  List<JournalEvent> repondre(int n, {int from = 1, int day = 0}) => [
    for (var v = from; v < from + n; v++)
      j.answer(['Mark.1.$v'], when: at(day, v)),
  ];

  group('marquage (PROG-02, D12)', () {
    test('tous les versets supports sont vus, juste ou faux', () {
      final etat = projectJournal([
        j.answer(['Mark.1.1'], when: at(0), correct: true),
        j.answer(['Mark.1.2', 'Mark.1.3'], when: at(0, 1), correct: false),
      ]).book('Mark');
      expect(etat.seen.keys, {'Mark.1.1', 'Mark.1.2', 'Mark.1.3'});
    });

    test('les versets de contexte ne sont jamais marqués', () async {
      // La question montre Mark.1.4 en contexte, mais seul son verset
      // support est dans l'événement de réponse.
      final etat = projectJournal([
        j.answer(['Mark.1.5'], when: at(0)),
      ]).book('Mark');
      expect(etat.seen.keys, ['Mark.1.5']);
      expect(etat.seen.containsKey('Mark.1.4'), isFalse);
    });

    test('la première réponse donne la date et le niveau', () {
      final etat = projectJournal([
        j.answer(['Mark.1.1'], when: at(3), level: 2),
        j.answer(['Mark.1.1'], when: at(1), level: 1),
      ]).book('Mark');
      expect(etat.seen['Mark.1.1']!.firstSeenAt, at(1));
      expect(etat.seen['Mark.1.1']!.firstSeenLevel, 1);
    });
  });

  group('pourcentage (PROG-03)', () {
    test('versets éligibles vus ÷ éligibles du livre', () {
      final etat = projectJournal(repondre(50)).book('Mark');
      final p = coverageProgress(etat, livre);
      expect(p.seenEligibleCount, 50);
      expect(p.eligibleCount, 200);
      expect(p.displayedPercentage, 25);
      expect(exactPercentage(etat, livre), 25.0);
    });

    test('99,5 % s\'affiche 99 % : jamais 100 % trop tôt', () {
      final etat = projectJournal([
        ...repondre(100),
        for (var v = 1; v <= 99; v++) j.answer(['Mark.2.$v'], when: at(1, v)),
      ]).book('Mark');
      final p = coverageProgress(etat, livre);
      expect(exactPercentage(etat, livre), 99.5);
      expect(p.displayedPercentage, 99);
      expect(p.state, BookProgressState.inProgress);
    });

    test('un verset non éligible ne compte pas', () {
      final etat = projectJournal([
        j.answer(['Mark.9.99'], when: at(0)),
      ]).book('Mark');
      expect(coverageProgress(etat, livre).seenEligibleCount, 0);
    });

    test('états : non commencé, en cours, couvert (PROG-08)', () {
      expect(
        coverageProgress(projectJournal([]).book('Mark'), livre).state,
        BookProgressState.notStarted,
      );
      final petit = facts(levels: 1, perLevel: 3);
      final etat = projectJournal(repondre(3)).book('Mark');
      expect(coverageProgress(etat, petit).state, BookProgressState.covered);
      expect(coverageProgress(etat, petit).displayedPercentage, 100);
    });
  });

  group('paliers (PROG-04)', () {
    test('franchis à 10, 25… et affichés une seule fois', () {
      var etat = projectJournal(repondre(19)).book('Mark');
      expect(pendingMilestones(etat, livre), isEmpty); // 9,5 %
      etat = projectJournal(repondre(20)).book('Mark');
      expect(pendingMilestones(etat, livre), [10]);
      etat = projectJournal([...repondre(55), j.milestone(10, when: at(5))])
          .book('Mark');
      expect(pendingMilestones(etat, livre), [25]);
    });

    test('100 % seulement quand tout est vu', () {
      final petit = facts(levels: 1, perLevel: 3);
      expect(
        pendingMilestones(projectJournal(repondre(2)).book('Mark'), petit),
        [10, 25, 50],
      );
      expect(
        pendingMilestones(projectJournal(repondre(3)).book('Mark'), petit),
        [10, 25, 50, 75, 100],
      );
    });
  });

  group('remise à zéro (PROG-12)', () {
    test('les événements antérieurs sont ignorés pour ce livre', () {
      final avant = repondre(40);
      final etat = projectJournal([
        ...avant,
        j.milestone(10, when: at(0, 50)),
        j.reset(when: at(1)),
        j.answer(['Mark.1.1'], when: at(2)),
      ]).book('Mark');
      expect(etat.seen.keys, ['Mark.1.1']);
      expect(etat.shownMilestones, isEmpty);
      // Le journal, lui, n'est pas effacé.
      expect(etat.events, hasLength(43));
    });

    test('n\'affecte pas les autres livres', () {
      final gen = JournalBuilder(bookId: 'Gen');
      final etat = projectJournal([
        gen.answer(['Gen.1.1'], when: at(0)),
        j.reset(when: at(1)),
      ]);
      expect(etat.book('Gen').seen.keys, ['Gen.1.1']);
    });
  });

  group('version incrémentale', () {
    test('donne le même état que la projection complète', () {
      final journal = [
        ...repondre(30),
        j.milestone(10, when: at(1)),
        j.reset(when: at(2)),
        ...repondre(5, day: 3),
      ];
      final incremental = journal.fold(const UserState(), applyEvent);
      expect(incremental, projectJournal(journal));
    });

    test('un événement en retard fait rejouer le livre', () {
      final tardif = j.reset(when: at(0, 30));
      final journal = [...repondre(40), tardif];
      final etat = journal.fold(const UserState(), applyEvent);
      expect(etat, projectJournal(journal));
      // Même minute que la réponse 30 : l'identifiant départage, et celui de la
      // remise à zéro, créée en premier, est le plus petit.
      expect(etat.book('Mark').seen, hasLength(11)); // versets 30 à 40
    });

    test('un événement déjà connu ne change rien', () {
      final e = j.answer(['Mark.1.1'], when: at(0));
      final etat = applyEvent(const UserState(), e);
      expect(applyEvent(etat, e), same(etat));
    });

    test('les encouragements affichés ne concernent aucun livre', () {
      final e = JournalEvent.encouragementShown(
        eventId: 'x',
        profileId: 'profil-1',
        deviceId: 'appareil-1',
        occurredAt: at(0),
        corpusVersion: 'test',
        generatorVersion: 'test',
        messageId: 'm',
        trigger: EncouragementTrigger.questionCorrect,
      );
      expect(applyEvent(const UserState(), e), const UserState());
    });
  });
}
