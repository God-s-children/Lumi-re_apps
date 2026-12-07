// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'series.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Series _$SeriesFromJson(Map<String, dynamic> json) => _Series(
  id: json['id'] as String,
  bookId: json['book_id'] as String,
  level: (json['level'] as num).toInt(),
  kind: $enumDecode(_$SeriesKindEnumMap, json['kind']),
  index: (json['index'] as num).toInt(),
  seed: (json['seed'] as num).toInt(),
  questions: (json['questions'] as List<dynamic>)
      .map((e) => Question.fromJson(e as Map<String, dynamic>))
      .toList(),
  state:
      $enumDecodeNullable(_$SeriesStateEnumMap, json['state']) ??
      SeriesState.inProgress,
);

Map<String, dynamic> _$SeriesToJson(_Series instance) => <String, dynamic>{
  'id': instance.id,
  'book_id': instance.bookId,
  'level': instance.level,
  'kind': _$SeriesKindEnumMap[instance.kind]!,
  'index': instance.index,
  'seed': instance.seed,
  'questions': instance.questions.map((e) => e.toJson()).toList(),
  'state': _$SeriesStateEnumMap[instance.state]!,
};

const _$SeriesKindEnumMap = {
  SeriesKind.discovery: 'discovery',
  SeriesKind.review: 'review',
};

const _$SeriesStateEnumMap = {
  SeriesState.inProgress: 'in_progress',
  SeriesState.passed: 'passed',
  SeriesState.failed: 'failed',
  SeriesState.abandoned: 'abandoned',
};

_SeriesRequest _$SeriesRequestFromJson(Map<String, dynamic> json) =>
    _SeriesRequest(
      seriesId: json['series_id'] as String,
      profileId: json['profile_id'] as String,
      bookId: json['book_id'] as String,
      level: (json['level'] as num).toInt(),
      kind: $enumDecode(_$SeriesKindEnumMap, json['kind']),
      index: (json['index'] as num).toInt(),
      seenVerseIds:
          (json['seen_verse_ids'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const <String>[],
      dueItems:
          (json['due_items'] as List<dynamic>?)
              ?.map((e) => RevisionItem.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <RevisionItem>[],
      servedFingerprints:
          (json['served_fingerprints'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const <String>[],
    );

Map<String, dynamic> _$SeriesRequestToJson(_SeriesRequest instance) =>
    <String, dynamic>{
      'series_id': instance.seriesId,
      'profile_id': instance.profileId,
      'book_id': instance.bookId,
      'level': instance.level,
      'kind': _$SeriesKindEnumMap[instance.kind]!,
      'index': instance.index,
      'seen_verse_ids': instance.seenVerseIds,
      'due_items': instance.dueItems.map((e) => e.toJson()).toList(),
      'served_fingerprints': instance.servedFingerprints,
    };
