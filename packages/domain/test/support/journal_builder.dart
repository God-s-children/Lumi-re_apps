// Fabrique d'événements pour les tests de progression.
import 'package:domain/domain.dart';

/// Une date de test : le jour [day] (à partir du 1er janvier 2027, UTC),
/// plus [minute] minutes.
DateTime at(int day, [int minute = 0]) =>
    DateTime.utc(2027).add(Duration(days: day, minutes: minute));

/// Fabrique des événements numérotés, pour un livre et un profil.
class JournalBuilder {
  JournalBuilder({this.bookId = 'Mark'});

  final String bookId;
  int _n = 0;

  String _id() => 'evt-${(_n++).toString().padLeft(5, '0')}';

  JournalEvent answer(
    List<String> verses, {
    required DateTime when,
    bool correct = true,
    String seriesId = 's1',
    SeriesKind kind = SeriesKind.discovery,
    int level = 1,
    PatternId pattern = PatternId.fillBlankChoice,
    String? fingerprint,
  }) => JournalEvent.answer(
    eventId: _id(),
    profileId: 'profil-1',
    deviceId: 'appareil-1',
    occurredAt: when,
    corpusVersion: 'test',
    generatorVersion: 'test',
    seriesId: seriesId,
    seriesKind: kind,
    bookId: bookId,
    level: level,
    fingerprint: fingerprint ?? 'f-${verses.join('+')}-$_n',
    patternId: pattern,
    supportVerseIds: verses,
    status: correct ? AnswerStatus.correct : AnswerStatus.incorrect,
  );

  JournalEvent series(
    SeriesEventType type, {
    required DateTime when,
    String seriesId = 's1',
    SeriesKind kind = SeriesKind.discovery,
    int level = 1,
    int index = 0,
    int? questionCount,
  }) => JournalEvent.series(
    eventId: _id(),
    profileId: 'profil-1',
    deviceId: 'appareil-1',
    occurredAt: when,
    corpusVersion: 'test',
    generatorVersion: 'test',
    seriesId: seriesId,
    seriesEventType: type,
    bookId: bookId,
    level: level,
    seriesKind: kind,
    seriesIndex: index,
    seed: type == SeriesEventType.started ? 1 : null,
    questionCount: questionCount,
  );

  JournalEvent milestone(int threshold, {required DateTime when}) =>
      JournalEvent.milestone(
        eventId: _id(),
        profileId: 'profil-1',
        deviceId: 'appareil-1',
        occurredAt: when,
        corpusVersion: 'test',
        generatorVersion: 'test',
        bookId: bookId,
        threshold: threshold,
      );

  JournalEvent reset({required DateTime when}) => JournalEvent.bookReset(
    eventId: _id(),
    profileId: 'profil-1',
    deviceId: 'appareil-1',
    occurredAt: when,
    corpusVersion: 'test',
    generatorVersion: 'test',
    bookId: bookId,
  );
}

/// Un livre fictif : [levels] niveaux de [perLevel] versets éligibles
/// (`Mark.<niveau>.<n>`), ligne de grille = niveau.
BookFacts facts({int levels = 2, int perLevel = 20, String bookId = 'Mark'}) =>
    BookFacts(
      bookId: bookId,
      levelCount: levels,
      gridRowByLevel: {for (var l = 1; l <= levels; l++) l: l},
      eligibleVerseIdsByLevel: {
        for (var l = 1; l <= levels; l++)
          l: [for (var v = 1; v <= perLevel; v++) '$bookId.$l.$v'],
      },
    );
