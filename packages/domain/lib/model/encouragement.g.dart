// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'encouragement.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_EncouragementContext _$EncouragementContextFromJson(
  Map<String, dynamic> json,
) => _EncouragementContext(
  trigger: $enumDecode(_$EncouragementTriggerEnumMap, json['trigger']),
  eventId: json['event_id'] as String,
  book: json['book'] == null
      ? null
      : Book.fromJson(json['book'] as Map<String, dynamic>),
  categoryName: json['category_name'] as String?,
  score: (json['score'] as num?)?.toInt(),
  total: (json['total'] as num?)?.toInt(),
  level: (json['level'] as num?)?.toInt(),
  seriesIndex: (json['series_index'] as num?)?.toInt(),
  percentage: (json['percentage'] as num?)?.toInt(),
  milestone: (json['milestone'] as num?)?.toInt(),
  revisionsDue: (json['revisions_due'] as num?)?.toInt(),
  absenceDays: (json['absence_days'] as num?)?.toInt(),
);

Map<String, dynamic> _$EncouragementContextToJson(
  _EncouragementContext instance,
) => <String, dynamic>{
  'trigger': _$EncouragementTriggerEnumMap[instance.trigger]!,
  'event_id': instance.eventId,
  'book': instance.book?.toJson(),
  'category_name': instance.categoryName,
  'score': instance.score,
  'total': instance.total,
  'level': instance.level,
  'series_index': instance.seriesIndex,
  'percentage': instance.percentage,
  'milestone': instance.milestone,
  'revisions_due': instance.revisionsDue,
  'absence_days': instance.absenceDays,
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

_Encouragement _$EncouragementFromJson(Map<String, dynamic> json) =>
    _Encouragement(
      messageId: json['message_id'] as String,
      trigger: $enumDecode(_$EncouragementTriggerEnumMap, json['trigger']),
      text: json['text'] as String,
    );

Map<String, dynamic> _$EncouragementToJson(_Encouragement instance) =>
    <String, dynamic>{
      'message_id': instance.messageId,
      'trigger': _$EncouragementTriggerEnumMap[instance.trigger]!,
      'text': instance.text,
    };
