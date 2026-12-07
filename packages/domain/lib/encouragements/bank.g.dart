// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'bank.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_EncouragementConditions _$EncouragementConditionsFromJson(
  Map<String, dynamic> json,
) => _EncouragementConditions(
  scoreMin: (json['score_min'] as num?)?.toDouble(),
  scoreMax: (json['score_max'] as num?)?.toDouble(),
  category: json['category'] as String?,
  levelMin: (json['level_min'] as num?)?.toInt(),
  levelMax: (json['level_max'] as num?)?.toInt(),
  milestone: (json['milestone'] as num?)?.toInt(),
  revisionsMin: (json['revisions_min'] as num?)?.toInt(),
);

Map<String, dynamic> _$EncouragementConditionsToJson(
  _EncouragementConditions instance,
) => <String, dynamic>{
  'score_min': ?instance.scoreMin,
  'score_max': ?instance.scoreMax,
  'category': ?instance.category,
  'level_min': ?instance.levelMin,
  'level_max': ?instance.levelMax,
  'milestone': ?instance.milestone,
  'revisions_min': ?instance.revisionsMin,
};

_EncouragementMessage _$EncouragementMessageFromJson(
  Map<String, dynamic> json,
) => _EncouragementMessage(
  id: json['id'] as String,
  trigger: $enumDecode(_$EncouragementTriggerEnumMap, json['trigger']),
  conditions: json['conditions'] == null
      ? const EncouragementConditions()
      : EncouragementConditions.fromJson(
          json['conditions'] as Map<String, dynamic>,
        ),
  text: json['text'] as String,
  reviewedBy: json['reviewed_by'] as String? ?? '',
  reviewedOn: json['reviewed_on'] as String? ?? '',
  active: json['active'] as bool? ?? false,
);

Map<String, dynamic> _$EncouragementMessageToJson(
  _EncouragementMessage instance,
) => <String, dynamic>{
  'id': instance.id,
  'trigger': _$EncouragementTriggerEnumMap[instance.trigger]!,
  'conditions': instance.conditions.toJson(),
  'text': instance.text,
  'reviewed_by': instance.reviewedBy,
  'reviewed_on': instance.reviewedOn,
  'active': instance.active,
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
