/// Le journal : la source de vérité de l'utilisateur (section 8,
/// « Journal », décision D2). On n'y fait qu'ajouter des événements ; tout
/// le reste se recalcule à partir de lui.
///
/// Les dates sont toujours enregistrées en UTC ([UtcDateTimeConverter]).
library;

import 'package:freezed_annotation/freezed_annotation.dart';

import 'answer.dart';
import 'question.dart';
import 'series.dart';
import 'utc_date_time.dart';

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

/// Un événement du journal. Chaque variante a un identifiant (UUID v4), le
/// profil, l'appareil, la date (UTC) et les versions du corpus et du
/// générateur en usage à ce moment (LUM-070).
@Freezed(unionKey: 'type', unionValueCase: FreezedUnionCase.snake)
sealed class JournalEvent with _$JournalEvent {
  /// Une réponse à une question.
  const factory JournalEvent.answer({
    required String eventId,
    required String profileId,
    required String deviceId,
    @UtcDateTimeConverter() required DateTime occurredAt,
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
  const factory JournalEvent.series({
    required String eventId,
    required String profileId,
    required String deviceId,
    @UtcDateTimeConverter() required DateTime occurredAt,
    required String corpusVersion,
    required String generatorVersion,
    required String seriesId,
    required SeriesEventType seriesEventType,
    required String bookId,
    required int level,
    required SeriesKind seriesKind,
    required int seriesIndex,

    /// La graine, pour `started` seulement.
    int? seed,

    /// Le nombre de questions de la série, pour `started` seulement : une
    /// série n'est validée que si toutes ont reçu une réponse, et son score
    /// est divisé par ce nombre (PROG-06, LUM-072).
    int? questionCount,
  }) = SeriesEvent;

  /// Un palier de couverture franchi (PROG-04).
  const factory JournalEvent.milestone({
    required String eventId,
    required String profileId,
    required String deviceId,
    @UtcDateTimeConverter() required DateTime occurredAt,
    required String corpusVersion,
    required String generatorVersion,
    required String bookId,

    /// Le seuil, en pourcentage : 10, 25, 50, 75 ou 100.
    required int threshold,
  }) = MilestoneEvent;

  /// Un encouragement affiché (ENC-05, pour ne pas le répéter).
  const factory JournalEvent.encouragementShown({
    required String eventId,
    required String profileId,
    required String deviceId,
    @UtcDateTimeConverter() required DateTime occurredAt,
    required String corpusVersion,
    required String generatorVersion,
    required String messageId,
    required EncouragementTrigger trigger,
  }) = EncouragementShownEvent;

  /// Un livre remis à zéro (PROG-12).
  const factory JournalEvent.bookReset({
    required String eventId,
    required String profileId,
    required String deviceId,
    @UtcDateTimeConverter() required DateTime occurredAt,
    required String corpusVersion,
    required String generatorVersion,
    required String bookId,
  }) = BookResetEvent;

  factory JournalEvent.fromJson(Map<String, dynamic> json) =>
      _$JournalEventFromJson(json);
}
