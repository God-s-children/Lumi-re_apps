// LUM-144 : le JSON produit par l'application est celui que le serveur
// relit avec JournalEvent.fromJson.
import 'package:domain/domain.dart';
import 'package:test/test.dart';

void main() {
  final quand = DateTime.utc(2026, 12, 13, 10);

  final evenements = <JournalEvent>[
    JournalEvent.answer(
      eventId: '11111111-1111-4111-8111-111111111111',
      profileId: 'profil',
      deviceId: 'appareil',
      occurredAt: quand,
      corpusVersion: '0.2.1',
      generatorVersion: '4',
      seriesId: 'serie',
      seriesKind: SeriesKind.discovery,
      bookId: 'Mark',
      level: 1,
      fingerprint: 'fp',
      patternId: PatternId.fillBlankChoice,
      supportVerseIds: const ['Mark.1.1'],
      status: AnswerStatus.correct,
    ),
    JournalEvent.series(
      eventId: '22222222-2222-4222-8222-222222222222',
      profileId: 'profil',
      deviceId: 'appareil',
      occurredAt: quand,
      corpusVersion: '0.2.1',
      generatorVersion: '4',
      seriesId: 'serie',
      seriesEventType: SeriesEventType.started,
      bookId: 'Mark',
      level: 1,
      seriesKind: SeriesKind.discovery,
      seriesIndex: 0,
      seed: 1,
    ),
    JournalEvent.milestone(
      eventId: '33333333-3333-4333-8333-333333333333',
      profileId: 'profil',
      deviceId: 'appareil',
      occurredAt: quand,
      corpusVersion: '0.2.1',
      generatorVersion: '4',
      bookId: 'Mark',
      threshold: 25,
    ),
    JournalEvent.encouragementShown(
      eventId: '44444444-4444-4444-8444-444444444444',
      profileId: 'profil',
      deviceId: 'appareil',
      occurredAt: quand,
      corpusVersion: '0.2.1',
      generatorVersion: '4',
      messageId: 'question_correct.001',
      trigger: EncouragementTrigger.questionCorrect,
    ),
    JournalEvent.bookReset(
      eventId: '55555555-5555-4555-8555-555555555555',
      profileId: 'profil',
      deviceId: 'appareil',
      occurredAt: quand,
      corpusVersion: '0.2.1',
      generatorVersion: '4',
      bookId: 'Mark',
    ),
  ];

  test('chaque type d\'événement fait l\'aller-retour JSON du serveur', () {
    for (final evenement in evenements) {
      final json = evenement.toJson();
      expect(json['event_id'], evenement.eventId);
      expect(json['type'], isNotEmpty);
      expect(json['occurred_at'], isNotEmpty);
      expect(JournalEvent.fromJson(json), evenement);
    }
  });
}
