/// Le journal : la source de vérité de l'utilisateur (section 8,
/// « Journal », décision D2). On n'y fait qu'ajouter des événements ; tout
/// le reste se recalcule à partir de lui.
///
/// Les dates sont toujours en UTC.
library;

import 'package:freezed_annotation/freezed_annotation.dart';

import 'answer.dart';
import 'question.dart';
import 'series.dart';

part 'journal.freezed.dart';
part 'journal.g.dart';

/// Type d'un événement de série.
@JsonEnum(fieldRename: FieldRename.snake)
enum SeriesEventType { started, completed, abandoned }

/// Ce qui déclenche un encouragement (ENC-01). Il n'y a pas de « question
/// partielle » : une réponse est juste ou fausse (décision D24).
@JsonEnum(fieldRename: FieldRename.snake)
enum EncouragementTrigger {
  questionCorrect,
  questionIncorrect,
  seriesPassed,
  seriesFailed,
  levelUnlocked,
  levelCompleted,
  coverageMilestone,
  reviewCompleted,
  returnAfterAbsence,
}

/// Un événement du journal. Chaque variante a un identifiant (UUID), le
/// profil, l'appareil et la date (UTC).
@Freezed(unionKey: 'type', unionValueCase: FreezedUnionCase.snake)
sealed class JournalEvent with _$JournalEvent {
  /// Une réponse à une question.
  @Assert('occurredAt.isUtc', 'occurredAt doit être en UTC')
  const factory JournalEvent.answer({
    required String eventId,
    required String profileId,
    required String deviceId,
    required DateTime occurredAt,
    required String corpusVersion,
    required String generatorVersion,
    required String seriesId,
    required SeriesKind seriesKind,
    required String bookId,
    required int level,
    required String fingerprint,
    required PatternId patternId,
    required List<String> supportVerseIds,
    required AnswerStatus status,
  }) = AnswerEvent;

  /// Début, fin ou abandon d'une série. Le livre, le niveau, le type et le
  /// rang sont répétés dans chaque événement, pour que les projections
  /// n'aient pas à les chercher.
  @Assert('occurredAt.isUtc', 'occurredAt doit être en UTC')
  const factory JournalEvent.series({
    required String eventId,
    required String profileId,
    required String deviceId,
    required DateTime occurredAt,
    required String seriesId,
    required SeriesEventType seriesEventType,
    required String bookId,
    required int level,
    required SeriesKind seriesKind,
    required int seriesIndex,

    /// La graine, pour `started` seulement.
    int? seed,
  }) = SeriesEvent;

  /// Un palier de couverture franchi (PROG-04).
  @Assert('occurredAt.isUtc', 'occurredAt doit être en UTC')
  const factory JournalEvent.milestone({
    required String eventId,
    required String profileId,
    required String deviceId,
    required DateTime occurredAt,
    required String bookId,

    /// Le seuil, en pourcentage : 10, 25, 50, 75 ou 100.
    required int threshold,
  }) = MilestoneEvent;

  /// Un encouragement affiché (ENC-05, pour ne pas le répéter).
  @Assert('occurredAt.isUtc', 'occurredAt doit être en UTC')
  const factory JournalEvent.encouragementShown({
    required String eventId,
    required String profileId,
    required String deviceId,
    required DateTime occurredAt,
    required String messageId,
    required EncouragementTrigger trigger,
  }) = EncouragementShownEvent;

  /// Un livre remis à zéro (PROG-12).
  @Assert('occurredAt.isUtc', 'occurredAt doit être en UTC')
  const factory JournalEvent.bookReset({
    required String eventId,
    required String profileId,
    required String deviceId,
    required DateTime occurredAt,
    required String bookId,
  }) = BookResetEvent;

  factory JournalEvent.fromJson(Map<String, dynamic> json) =>
      _$JournalEventFromJson(json);
}
