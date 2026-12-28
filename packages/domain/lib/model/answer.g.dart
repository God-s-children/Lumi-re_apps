// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'answer.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ChoiceUserAnswer _$ChoiceUserAnswerFromJson(Map<String, dynamic> json) =>
    ChoiceUserAnswer(
      choiceIndex: (json['choice_index'] as num).toInt(),
      $type: json['mode'] as String?,
    );

Map<String, dynamic> _$ChoiceUserAnswerToJson(ChoiceUserAnswer instance) =>
    <String, dynamic>{
      'choice_index': instance.choiceIndex,
      'mode': instance.$type,
    };

TypingUserAnswer _$TypingUserAnswerFromJson(Map<String, dynamic> json) =>
    TypingUserAnswer(
      blanks: (json['blanks'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
      $type: json['mode'] as String?,
    );

Map<String, dynamic> _$TypingUserAnswerToJson(TypingUserAnswer instance) =>
    <String, dynamic>{'blanks': instance.blanks, 'mode': instance.$type};

OrderingUserAnswer _$OrderingUserAnswerFromJson(Map<String, dynamic> json) =>
    OrderingUserAnswer(
      order: (json['order'] as List<dynamic>)
          .map((e) => (e as num).toInt())
          .toList(),
      $type: json['mode'] as String?,
    );

Map<String, dynamic> _$OrderingUserAnswerToJson(OrderingUserAnswer instance) =>
    <String, dynamic>{'order': instance.order, 'mode': instance.$type};

TrueFalseUserAnswer _$TrueFalseUserAnswerFromJson(Map<String, dynamic> json) =>
    TrueFalseUserAnswer(
      value: json['value'] as bool,
      $type: json['mode'] as String?,
    );

Map<String, dynamic> _$TrueFalseUserAnswerToJson(
  TrueFalseUserAnswer instance,
) => <String, dynamic>{'value': instance.value, 'mode': instance.$type};

MatchingUserAnswer _$MatchingUserAnswerFromJson(Map<String, dynamic> json) =>
    MatchingUserAnswer(
      rightIndices: (json['right_indices'] as List<dynamic>)
          .map((e) => (e as num).toInt())
          .toList(),
      $type: json['mode'] as String?,
    );

Map<String, dynamic> _$MatchingUserAnswerToJson(MatchingUserAnswer instance) =>
    <String, dynamic>{
      'right_indices': instance.rightIndices,
      'mode': instance.$type,
    };

_ValidationResult _$ValidationResultFromJson(Map<String, dynamic> json) =>
    _ValidationResult(
      status: $enumDecode(_$AnswerStatusEnumMap, json['status']),
      expectedAnswer: json['expected_answer'] as String,
      correctBlanks:
          (json['correct_blanks'] as List<dynamic>?)
              ?.map((e) => e as bool)
              .toList() ??
          const <bool>[],
      missingWords:
          (json['missing_words'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const <String>[],
      extraWords:
          (json['extra_words'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const <String>[],
      referenceVerseIds: (json['reference_verse_ids'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
    );

Map<String, dynamic> _$ValidationResultToJson(_ValidationResult instance) =>
    <String, dynamic>{
      'status': _$AnswerStatusEnumMap[instance.status]!,
      'expected_answer': instance.expectedAnswer,
      'correct_blanks': instance.correctBlanks,
      'missing_words': instance.missingWords,
      'extra_words': instance.extraWords,
      'reference_verse_ids': instance.referenceVerseIds,
    };

const _$AnswerStatusEnumMap = {
  AnswerStatus.correct: 'correct',
  AnswerStatus.incorrect: 'incorrect',
};
