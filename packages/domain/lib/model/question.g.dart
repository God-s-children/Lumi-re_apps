// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'question.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TextSegment _$TextSegmentFromJson(Map<String, dynamic> json) =>
    TextSegment(json['text'] as String, $type: json['kind'] as String?);

Map<String, dynamic> _$TextSegmentToJson(TextSegment instance) =>
    <String, dynamic>{'text': instance.text, 'kind': instance.$type};

BlankSegment _$BlankSegmentFromJson(Map<String, dynamic> json) => BlankSegment(
  (json['blank_index'] as num).toInt(),
  $type: json['kind'] as String?,
);

Map<String, dynamic> _$BlankSegmentToJson(BlankSegment instance) =>
    <String, dynamic>{
      'blank_index': instance.blankIndex,
      'kind': instance.$type,
    };

_Choice _$ChoiceFromJson(Map<String, dynamic> json) => _Choice(
  parts: (json['parts'] as List<dynamic>).map((e) => e as String).toList(),
);

Map<String, dynamic> _$ChoiceToJson(_Choice instance) => <String, dynamic>{
  'parts': instance.parts,
};

_Blank _$BlankFromJson(Map<String, dynamic> json) => _Blank(
  acceptedForms: (json['accepted_forms'] as List<dynamic>)
      .map((e) => e as String)
      .toList(),
);

Map<String, dynamic> _$BlankToJson(_Blank instance) => <String, dynamic>{
  'accepted_forms': instance.acceptedForms,
};

ChoiceAnswerKey _$ChoiceAnswerKeyFromJson(Map<String, dynamic> json) =>
    ChoiceAnswerKey(
      choices: (json['choices'] as List<dynamic>)
          .map((e) => Choice.fromJson(e as Map<String, dynamic>))
          .toList(),
      correctIndex: (json['correct_index'] as num).toInt(),
      $type: json['mode'] as String?,
    );

Map<String, dynamic> _$ChoiceAnswerKeyToJson(ChoiceAnswerKey instance) =>
    <String, dynamic>{
      'choices': instance.choices.map((e) => e.toJson()).toList(),
      'correct_index': instance.correctIndex,
      'mode': instance.$type,
    };

TypingAnswerKey _$TypingAnswerKeyFromJson(Map<String, dynamic> json) =>
    TypingAnswerKey(
      blanks: (json['blanks'] as List<dynamic>)
          .map((e) => Blank.fromJson(e as Map<String, dynamic>))
          .toList(),
      severity: $enumDecode(_$SeverityEnumMap, json['severity']),
      $type: json['mode'] as String?,
    );

Map<String, dynamic> _$TypingAnswerKeyToJson(TypingAnswerKey instance) =>
    <String, dynamic>{
      'blanks': instance.blanks.map((e) => e.toJson()).toList(),
      'severity': _$SeverityEnumMap[instance.severity]!,
      'mode': instance.$type,
    };

const _$SeverityEnumMap = {
  Severity.lenient: 'lenient',
  Severity.normal: 'normal',
  Severity.strict: 'strict',
};

OrderingAnswerKey _$OrderingAnswerKeyFromJson(Map<String, dynamic> json) =>
    OrderingAnswerKey(
      items: (json['items'] as List<dynamic>).map((e) => e as String).toList(),
      correctOrder: (json['correct_order'] as List<dynamic>)
          .map((e) => (e as num).toInt())
          .toList(),
      $type: json['mode'] as String?,
    );

Map<String, dynamic> _$OrderingAnswerKeyToJson(OrderingAnswerKey instance) =>
    <String, dynamic>{
      'items': instance.items,
      'correct_order': instance.correctOrder,
      'mode': instance.$type,
    };

TrueFalseAnswerKey _$TrueFalseAnswerKeyFromJson(Map<String, dynamic> json) =>
    TrueFalseAnswerKey(
      isTrue: json['is_true'] as bool,
      $type: json['mode'] as String?,
    );

Map<String, dynamic> _$TrueFalseAnswerKeyToJson(TrueFalseAnswerKey instance) =>
    <String, dynamic>{'is_true': instance.isTrue, 'mode': instance.$type};

MatchingAnswerKey _$MatchingAnswerKeyFromJson(Map<String, dynamic> json) =>
    MatchingAnswerKey(
      left: (json['left'] as List<dynamic>).map((e) => e as String).toList(),
      right: (json['right'] as List<dynamic>).map((e) => e as String).toList(),
      correctRightIndices: (json['correct_right_indices'] as List<dynamic>)
          .map((e) => (e as num).toInt())
          .toList(),
      $type: json['mode'] as String?,
    );

Map<String, dynamic> _$MatchingAnswerKeyToJson(MatchingAnswerKey instance) =>
    <String, dynamic>{
      'left': instance.left,
      'right': instance.right,
      'correct_right_indices': instance.correctRightIndices,
      'mode': instance.$type,
    };

_Question _$QuestionFromJson(Map<String, dynamic> json) => _Question(
  fingerprint: json['fingerprint'] as String,
  patternId: $enumDecode(_$PatternIdEnumMap, json['pattern_id']),
  gridRow: (json['grid_row'] as num).toInt(),
  prompt: json['prompt'] as String,
  passage:
      (json['passage'] as List<dynamic>?)
          ?.map((e) => PassageSegment.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <PassageSegment>[],
  passageVerseId: json['passage_verse_id'] as String?,
  contextVerseIds:
      (json['context_verse_ids'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const <String>[],
  supportVerseIds: (json['support_verse_ids'] as List<dynamic>)
      .map((e) => e as String)
      .toList(),
  answerKey: AnswerKey.fromJson(json['answer_key'] as Map<String, dynamic>),
  seed: (json['seed'] as num).toInt(),
  generatorVersion: json['generator_version'] as String,
  corpusVersion: json['corpus_version'] as String,
  explanation: json['explanation'] as String?,
);

Map<String, dynamic> _$QuestionToJson(_Question instance) => <String, dynamic>{
  'fingerprint': instance.fingerprint,
  'pattern_id': _$PatternIdEnumMap[instance.patternId]!,
  'grid_row': instance.gridRow,
  'prompt': instance.prompt,
  'passage': instance.passage.map((e) => e.toJson()).toList(),
  'passage_verse_id': instance.passageVerseId,
  'context_verse_ids': instance.contextVerseIds,
  'support_verse_ids': instance.supportVerseIds,
  'answer_key': instance.answerKey.toJson(),
  'seed': instance.seed,
  'generator_version': instance.generatorVersion,
  'corpus_version': instance.corpusVersion,
  'explanation': instance.explanation,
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
