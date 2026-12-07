// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tier_b.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Entity _$EntityFromJson(Map<String, dynamic> json) => _Entity(
  id: json['id'] as String,
  type: json['type'] as String,
  displayName: json['display_name'] as String,
  description: json['description'] as String?,
);

Map<String, dynamic> _$EntityToJson(_Entity instance) => <String, dynamic>{
  'id': instance.id,
  'type': instance.type,
  'display_name': instance.displayName,
  'description': instance.description,
};

_Mention _$MentionFromJson(Map<String, dynamic> json) => _Mention(
  verseId: json['verse_id'] as String,
  start: (json['start'] as num).toInt(),
  end: (json['end'] as num).toInt(),
  form: json['form'] as String,
  entityId: json['entity_id'] as String,
);

Map<String, dynamic> _$MentionToJson(_Mention instance) => <String, dynamic>{
  'verse_id': instance.verseId,
  'start': instance.start,
  'end': instance.end,
  'form': instance.form,
  'entity_id': instance.entityId,
};

_SpeakerAnnotation _$SpeakerAnnotationFromJson(Map<String, dynamic> json) =>
    _SpeakerAnnotation(
      verseId: json['verse_id'] as String,
      start: (json['start'] as num).toInt(),
      end: (json['end'] as num).toInt(),
      entityId: json['entity_id'] as String,
    );

Map<String, dynamic> _$SpeakerAnnotationToJson(_SpeakerAnnotation instance) =>
    <String, dynamic>{
      'verse_id': instance.verseId,
      'start': instance.start,
      'end': instance.end,
      'entity_id': instance.entityId,
    };

_StoryEvent _$StoryEventFromJson(Map<String, dynamic> json) => _StoryEvent(
  id: json['id'] as String,
  bookId: json['book_id'] as String,
  sequence: json['sequence'] as String,
  rank: (json['rank'] as num).toInt(),
  label: json['label'] as String,
  keyVerseId: json['key_verse_id'] as String,
  verseIds:
      (json['verse_ids'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const <String>[],
);

Map<String, dynamic> _$StoryEventToJson(_StoryEvent instance) =>
    <String, dynamic>{
      'id': instance.id,
      'book_id': instance.bookId,
      'sequence': instance.sequence,
      'rank': instance.rank,
      'label': instance.label,
      'key_verse_id': instance.keyVerseId,
      'verse_ids': instance.verseIds,
    };

_Pericope _$PericopeFromJson(Map<String, dynamic> json) => _Pericope(
  id: json['id'] as String,
  bookId: json['book_id'] as String,
  title: json['title'] as String,
  firstVerseId: json['first_verse_id'] as String,
  lastVerseId: json['last_verse_id'] as String,
);

Map<String, dynamic> _$PericopeToJson(_Pericope instance) => <String, dynamic>{
  'id': instance.id,
  'book_id': instance.bookId,
  'title': instance.title,
  'first_verse_id': instance.firstVerseId,
  'last_verse_id': instance.lastVerseId,
};
