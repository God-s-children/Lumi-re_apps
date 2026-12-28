// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'journal.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AnswerEvent _$AnswerEventFromJson(Map<String, dynamic> json) => AnswerEvent(
  eventId: json['event_id'] as String,
  profileId: json['profile_id'] as String,
  deviceId: json['device_id'] as String,
  occurredAt: const UtcDateTimeConverter().fromJson(
    json['occurred_at'] as String,
  ),
  corpusVersion: json['corpus_version'] as String,
  generatorVersion: json['generator_version'] as String,
  seriesId: json['series_id'] as String,
  seriesKind: $enumDecode(_$SeriesKindEnumMap, json['series_kind']),
  bookId: json['book_id'] as String,
  level: (json['level'] as num).toInt(),
  fingerprint: json['fingerprint'] as String,
  patternId: $enumDecode(_$PatternIdEnumMap, json['pattern_id']),
  supportVerseIds: (json['support_verse_ids'] as List<dynamic>)
      .map((e) => e as String)
      .toList(),
  status: $enumDecode(_$AnswerStatusEnumMap, json['status']),
  $type: json['type'] as String?,
);

Map<String, dynamic> _$AnswerEventToJson(AnswerEvent instance) =>
    <String, dynamic>{
      'event_id': instance.eventId,
      'profile_id': instance.profileId,
      'device_id': instance.deviceId,
      'occurred_at': const UtcDateTimeConverter().toJson(instance.occurredAt),
      'corpus_version': instance.corpusVersion,
      'generator_version': instance.generatorVersion,
      'series_id': instance.seriesId,
      'series_kind': _$SeriesKindEnumMap[instance.seriesKind]!,
      'book_id': instance.bookId,
      'level': instance.level,
      'fingerprint': instance.fingerprint,
      'pattern_id': _$PatternIdEnumMap[instance.patternId]!,
      'support_verse_ids': instance.supportVerseIds,
      'status': _$AnswerStatusEnumMap[instance.status]!,
      'type': instance.$type,
    };

const _$SeriesKindEnumMap = {
  SeriesKind.discovery: 'discovery',
  SeriesKind.review: 'review',
};

const _$PatternIdEnumMap = {
  PatternId.fillBlankChoice: 'fill_blank_choice',
  PatternId.fillBlankTyped: 'fill_blank_typed',
  PatternId.chapter: 'chapter',
  PatternId.episode: 'episode',
  PatternId.order: 'order',
  PatternId.who: 'who',
  PatternId.trueFalse: 'true_false',
  PatternId.verseEnding: 'verse_ending',
  PatternId.nextVerse: 'next_verse',
  PatternId.intruder: 'intruder',
  PatternId.bankMcq: 'bank_mcq',
  PatternId.bankTrueFalse: 'bank_true_false',
  PatternId.bankMatch: 'bank_match',
  PatternId.bankOrder: 'bank_order',
  PatternId.bankFillFact: 'bank_fill_fact',
};

const _$AnswerStatusEnumMap = {
  AnswerStatus.correct: 'correct',
  AnswerStatus.incorrect: 'incorrect',
};

SeriesEvent _$SeriesEventFromJson(Map<String, dynamic> json) => SeriesEvent(
  eventId: json['event_id'] as String,
  profileId: json['profile_id'] as String,
  deviceId: json['device_id'] as String,
  occurredAt: const UtcDateTimeConverter().fromJson(
    json['occurred_at'] as String,
  ),
  corpusVersion: json['corpus_version'] as String,
  generatorVersion: json['generator_version'] as String,
  seriesId: json['series_id'] as String,
  seriesEventType: $enumDecode(
    _$SeriesEventTypeEnumMap,
    json['series_event_type'],
  ),
  bookId: json['book_id'] as String,
  level: (json['level'] as num).toInt(),
  seriesKind: $enumDecode(_$SeriesKindEnumMap, json['series_kind']),
  seriesIndex: (json['series_index'] as num).toInt(),
  seed: (json['seed'] as num?)?.toInt(),
  questionCount: (json['question_count'] as num?)?.toInt(),
  $type: json['type'] as String?,
);

Map<String, dynamic> _$SeriesEventToJson(SeriesEvent instance) =>
    <String, dynamic>{
      'event_id': instance.eventId,
      'profile_id': instance.profileId,
      'device_id': instance.deviceId,
      'occurred_at': const UtcDateTimeConverter().toJson(instance.occurredAt),
      'corpus_version': instance.corpusVersion,
      'generator_version': instance.generatorVersion,
      'series_id': instance.seriesId,
      'series_event_type': _$SeriesEventTypeEnumMap[instance.seriesEventType]!,
      'book_id': instance.bookId,
      'level': instance.level,
      'series_kind': _$SeriesKindEnumMap[instance.seriesKind]!,
      'series_index': instance.seriesIndex,
      'seed': instance.seed,
      'question_count': instance.questionCount,
      'type': instance.$type,
    };

const _$SeriesEventTypeEnumMap = {
  SeriesEventType.started: 'started',
  SeriesEventType.completed: 'completed',
  SeriesEventType.abandoned: 'abandoned',
};

MilestoneEvent _$MilestoneEventFromJson(Map<String, dynamic> json) =>
    MilestoneEvent(
      eventId: json['event_id'] as String,
      profileId: json['profile_id'] as String,
      deviceId: json['device_id'] as String,
      occurredAt: const UtcDateTimeConverter().fromJson(
        json['occurred_at'] as String,
      ),
      corpusVersion: json['corpus_version'] as String,
      generatorVersion: json['generator_version'] as String,
      bookId: json['book_id'] as String,
      threshold: (json['threshold'] as num).toInt(),
      $type: json['type'] as String?,
    );

Map<String, dynamic> _$MilestoneEventToJson(MilestoneEvent instance) =>
    <String, dynamic>{
      'event_id': instance.eventId,
      'profile_id': instance.profileId,
      'device_id': instance.deviceId,
      'occurred_at': const UtcDateTimeConverter().toJson(instance.occurredAt),
      'corpus_version': instance.corpusVersion,
      'generator_version': instance.generatorVersion,
      'book_id': instance.bookId,
      'threshold': instance.threshold,
      'type': instance.$type,
    };

EncouragementShownEvent _$EncouragementShownEventFromJson(
  Map<String, dynamic> json,
) => EncouragementShownEvent(
  eventId: json['event_id'] as String,
  profileId: json['profile_id'] as String,
  deviceId: json['device_id'] as String,
  occurredAt: const UtcDateTimeConverter().fromJson(
    json['occurred_at'] as String,
  ),
  corpusVersion: json['corpus_version'] as String,
  generatorVersion: json['generator_version'] as String,
  messageId: json['message_id'] as String,
  trigger: $enumDecode(_$EncouragementTriggerEnumMap, json['trigger']),
  $type: json['type'] as String?,
);

Map<String, dynamic> _$EncouragementShownEventToJson(
  EncouragementShownEvent instance,
) => <String, dynamic>{
  'event_id': instance.eventId,
  'profile_id': instance.profileId,
  'device_id': instance.deviceId,
  'occurred_at': const UtcDateTimeConverter().toJson(instance.occurredAt),
  'corpus_version': instance.corpusVersion,
  'generator_version': instance.generatorVersion,
  'message_id': instance.messageId,
  'trigger': _$EncouragementTriggerEnumMap[instance.trigger]!,
  'type': instance.$type,
};

const _$EncouragementTriggerEnumMap = {
  EncouragementTrigger.questionCorrect: 'question_correct',
  EncouragementTrigger.questionIncorrect: 'question_incorrect',
  EncouragementTrigger.seriesPassed: 'series_passed',
  EncouragementTrigger.seriesFailed: 'series_failed',
  EncouragementTrigger.levelUnlocked: 'level_unlocked',
  EncouragementTrigger.levelCompleted: 'level_completed',
  EncouragementTrigger.coverageMilestone: 'coverage_milestone',
  EncouragementTrigger.reviewCompleted: 'review_completed',
  EncouragementTrigger.returnAfterAbsence: 'return_after_absence',
};

BookResetEvent _$BookResetEventFromJson(Map<String, dynamic> json) =>
    BookResetEvent(
      eventId: json['event_id'] as String,
      profileId: json['profile_id'] as String,
      deviceId: json['device_id'] as String,
      occurredAt: const UtcDateTimeConverter().fromJson(
        json['occurred_at'] as String,
      ),
      corpusVersion: json['corpus_version'] as String,
      generatorVersion: json['generator_version'] as String,
      bookId: json['book_id'] as String,
      $type: json['type'] as String?,
    );

Map<String, dynamic> _$BookResetEventToJson(BookResetEvent instance) =>
    <String, dynamic>{
      'event_id': instance.eventId,
      'profile_id': instance.profileId,
      'device_id': instance.deviceId,
      'occurred_at': const UtcDateTimeConverter().toJson(instance.occurredAt),
      'corpus_version': instance.corpusVersion,
      'generator_version': instance.generatorVersion,
      'book_id': instance.bookId,
      'type': instance.$type,
    };
