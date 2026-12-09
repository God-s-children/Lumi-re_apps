// LUM-070 : journal en ajout seul — idempotence, ordre de lecture,
// sérialisation JSON de chaque type d'événement.
import 'dart:convert';
import 'dart:math';

import 'package:domain/domain.dart';
import 'package:domain/testing/testing.dart';
import 'package:test/test.dart';

/// Les 5 types d'événements, à des dates différentes.
List<JournalEvent> exemples() {
  DateTime t(int minute) => DateTime.utc(2026, 12, 7, 20, minute);
  const commun = (
    profileId: 'profil-1',
    deviceId: 'appareil-1',
    corpusVersion: markSampleCorpusVersion,
    generatorVersion: FakeSeriesGenerator.generatorVersion,
  );
  return [
    JournalEvent.series(
      eventId: 'a-serie',
      profileId: commun.profileId,
      deviceId: commun.deviceId,
      occurredAt: t(0),
      corpusVersion: commun.corpusVersion,
      generatorVersion: commun.generatorVersion,
      seriesId: 's1',
      seriesEventType: SeriesEventType.started,
      bookId: 'Mark',
      level: 1,
      seriesKind: SeriesKind.discovery,
      seriesIndex: 0,
      seed: 42,
    ),
    JournalEvent.answer(
      eventId: 'b-reponse',
      profileId: commun.profileId,
      deviceId: commun.deviceId,
      occurredAt: t(1),
      corpusVersion: commun.corpusVersion,
      generatorVersion: commun.generatorVersion,
      seriesId: 's1',
      seriesKind: SeriesKind.discovery,
      bookId: 'Mark',
      level: 1,
      fingerprint: '0123456789abcdef0123456789abcdef',
      patternId: PatternId.fillBlankChoice,
      supportVerseIds: const ['Mark.4.40'],
      status: AnswerStatus.correct,
    ),
    JournalEvent.encouragementShown(
      eventId: 'c-encouragement',
      profileId: commun.profileId,
      deviceId: commun.deviceId,
      occurredAt: t(2),
      corpusVersion: commun.corpusVersion,
      generatorVersion: commun.generatorVersion,
      messageId: 'question_correct.001',
      trigger: EncouragementTrigger.questionCorrect,
    ),
    JournalEvent.milestone(
      eventId: 'd-palier',
      profileId: commun.profileId,
      deviceId: commun.deviceId,
      occurredAt: t(3),
      corpusVersion: commun.corpusVersion,
      generatorVersion: commun.generatorVersion,
      bookId: 'Mark',
      threshold: 10,
    ),
    JournalEvent.bookReset(
      eventId: 'e-remise-a-zero',
      profileId: commun.profileId,
      deviceId: commun.deviceId,
      occurredAt: t(4),
      corpusVersion: commun.corpusVersion,
      generatorVersion: commun.generatorVersion,
      bookId: 'Gen',
    ),
  ];
}

void main() {
  final events = exemples();

  group('idempotence', () {
    test(
      'ajouter deux fois le même événement ne crée pas de doublon',
      () async {
        final store = InMemoryEventStore();
        expect(await store.append(events[1]), isTrue);
        expect(await store.append(events[1]), isFalse);
        expect(await store.all(), [events[1]]);
      },
    );

    test('un autre contenu avec le même eventId est ignoré', () async {
      final store = InMemoryEventStore([events[1]]);
      final modifie = (events[1] as AnswerEvent).copyWith(
        status: AnswerStatus.incorrect,
      );
      expect(await store.append(modifie), isFalse);
      expect((await store.all()).single, events[1]);
    });

    test(
      'appendAll ignore les doublons, dans la liste et dans le journal',
      () async {
        final store = InMemoryEventStore([events[0]]);
        final ajoutes = await store.appendAll([...events, ...events]);
        expect(ajoutes, events.length - 1);
        expect(await store.all(), hasLength(events.length));
      },
    );

    test('importer une sauvegarde donne l\'union des deux journaux', () async {
      final telephone = InMemoryEventStore(events.take(3));
      final sauvegarde = InMemoryEventStore(events.skip(2));
      await telephone.appendAll(await sauvegarde.all());
      expect(await telephone.all(), events);
    });
  });

  group('ordre de lecture', () {
    test('par date, quel que soit l\'ordre d\'arrivée', () async {
      for (final graine in [1, 2, 3]) {
        final melange = [...events]..shuffle(Random(graine));
        final store = InMemoryEventStore();
        await store.appendAll(melange);
        expect(await store.all(), events);
      }
    });

    test('à date égale, par eventId', () async {
      final date = DateTime.utc(2026, 12, 7);
      final a = (events[3] as MilestoneEvent).copyWith(
        eventId: 'z',
        occurredAt: date,
      );
      final b = (events[3] as MilestoneEvent).copyWith(
        eventId: 'm',
        occurredAt: date,
      );
      final store = InMemoryEventStore([a, b]);
      expect((await store.all()).map((e) => e.eventId), ['m', 'z']);
    });

    test('byBook : seulement les événements du livre', () async {
      final store = InMemoryEventStore(events);
      expect((await store.byBook('Mark')).map((e) => e.eventId), [
        'a-serie',
        'b-reponse',
        'd-palier',
      ]);
      expect((await store.byBook('Gen')).single, isA<BookResetEvent>());
      expect(await store.byBook('Luke'), isEmpty);
    });
  });

  group('aucune modification possible', () {
    test('les listes lues ne se modifient pas', () async {
      final store = InMemoryEventStore(events);
      final lus = await store.all();
      expect(() => lus.clear(), throwsUnsupportedError);
      expect(() => lus[0] = events[1], throwsUnsupportedError);
      final duLivre = await store.byBook('Mark');
      expect(() => duLivre.removeLast(), throwsUnsupportedError);
      expect(await store.all(), events);
    });
  });

  test('sérialisation JSON de chaque type, versions comprises', () {
    expect(events.map((e) => e.runtimeType).toSet(), hasLength(5));
    for (final e in events) {
      final json = jsonDecode(jsonEncode(e.toJson())) as Map<String, dynamic>;
      expect(json['corpus_version'], markSampleCorpusVersion);
      expect(json['generator_version'], FakeSeriesGenerator.generatorVersion);
      expect(json['occurred_at'], endsWith('Z'));
      expect(JournalEvent.fromJson(json), e);
    }
  });

  group('identifiants', () {
    test('UUID v4 bien formés et distincts', () {
      final ids = {for (var i = 0; i < 1000; i++) newEventId()};
      expect(ids, hasLength(1000));
      for (final id in ids.take(50)) {
        expect(id, matches(uuidV4Pattern));
      }
    });

    test('reproductibles avec une graine (tests seulement)', () {
      expect(newEventId(random: Random(7)), newEventId(random: Random(7)));
    });
  });
}
