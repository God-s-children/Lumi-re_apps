// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'corpus.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Category _$CategoryFromJson(Map<String, dynamic> json) => _Category(
  id: json['id'] as String,
  name: json['name'] as String,
  testament: $enumDecode(_$TestamentEnumMap, json['testament']),
  rank: (json['rank'] as num).toInt(),
);

Map<String, dynamic> _$CategoryToJson(_Category instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'testament': _$TestamentEnumMap[instance.testament]!,
  'rank': instance.rank,
};

const _$TestamentEnumMap = {
  Testament.oldTestament: 'old_testament',
  Testament.newTestament: 'new_testament',
};

_Book _$BookFromJson(Map<String, dynamic> json) => _Book(
  id: json['id'] as String,
  rank: (json['rank'] as num).toInt(),
  shortName: json['short_name'] as String,
  longName: json['long_name'] as String,
  nominalForm: json['nominal_form'] as String,
  genitiveForm: json['genitive_form'] as String,
  testament: $enumDecode(_$TestamentEnumMap, json['testament']),
  categoryId: json['category_id'] as String,
  chapterCount: (json['chapter_count'] as num).toInt(),
  levelCount: (json['level_count'] as num).toInt(),
  hasTierB: json['has_tier_b'] as bool? ?? false,
);

Map<String, dynamic> _$BookToJson(_Book instance) => <String, dynamic>{
  'id': instance.id,
  'rank': instance.rank,
  'short_name': instance.shortName,
  'long_name': instance.longName,
  'nominal_form': instance.nominalForm,
  'genitive_form': instance.genitiveForm,
  'testament': _$TestamentEnumMap[instance.testament]!,
  'category_id': instance.categoryId,
  'chapter_count': instance.chapterCount,
  'level_count': instance.levelCount,
  'has_tier_b': instance.hasTierB,
};

_Chapter _$ChapterFromJson(Map<String, dynamic> json) => _Chapter(
  bookId: json['book_id'] as String,
  number: (json['number'] as num).toInt(),
  verseCount: (json['verse_count'] as num).toInt(),
);

Map<String, dynamic> _$ChapterToJson(_Chapter instance) => <String, dynamic>{
  'book_id': instance.bookId,
  'number': instance.number,
  'verse_count': instance.verseCount,
};

_Verse _$VerseFromJson(Map<String, dynamic> json) => _Verse(
  id: json['id'] as String,
  bookId: json['book_id'] as String,
  chapter: (json['chapter'] as num).toInt(),
  number: (json['number'] as num).toInt(),
  text: json['text'] as String,
  normalizedText: json['normalized_text'] as String,
);

Map<String, dynamic> _$VerseToJson(_Verse instance) => <String, dynamic>{
  'id': instance.id,
  'book_id': instance.bookId,
  'chapter': instance.chapter,
  'number': instance.number,
  'text': instance.text,
  'normalized_text': instance.normalizedText,
};

_MaskableWord _$MaskableWordFromJson(Map<String, dynamic> json) =>
    _MaskableWord(
      start: (json['start'] as num).toInt(),
      end: (json['end'] as num).toInt(),
      category: $enumDecode(_$MaskableCategoryEnumMap, json['category']),
      score: (json['score'] as num).toDouble(),
    );

Map<String, dynamic> _$MaskableWordToJson(_MaskableWord instance) =>
    <String, dynamic>{
      'start': instance.start,
      'end': instance.end,
      'category': _$MaskableCategoryEnumMap[instance.category]!,
      'score': instance.score,
    };

const _$MaskableCategoryEnumMap = {
  MaskableCategory.properName: 'proper_name',
  MaskableCategory.divineTitle: 'divine_title',
  MaskableCategory.other: 'other',
  MaskableCategory.number: 'number',
};

_VerseAnnotation _$VerseAnnotationFromJson(Map<String, dynamic> json) =>
    _VerseAnnotation(
      verseId: json['verse_id'] as String,
      eligible: json['eligible'] as bool,
      exclusionReason: json['exclusion_reason'] as String?,
      maskableWords:
          (json['maskable_words'] as List<dynamic>?)
              ?.map((e) => MaskableWord.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <MaskableWord>[],
      notoriety: (json['notoriety'] as num).toDouble(),
      difficulty: (json['difficulty'] as num).toDouble(),
      level: (json['level'] as num?)?.toInt(),
      sensitiveOutOfContext: json['sensitive_out_of_context'] as bool? ?? false,
      excludedFromEpisode: json['excluded_from_episode'] as bool? ?? false,
    );

Map<String, dynamic> _$VerseAnnotationToJson(_VerseAnnotation instance) =>
    <String, dynamic>{
      'verse_id': instance.verseId,
      'eligible': instance.eligible,
      'exclusion_reason': instance.exclusionReason,
      'maskable_words': instance.maskableWords.map((e) => e.toJson()).toList(),
      'notoriety': instance.notoriety,
      'difficulty': instance.difficulty,
      'level': instance.level,
      'sensitive_out_of_context': instance.sensitiveOutOfContext,
      'excluded_from_episode': instance.excludedFromEpisode,
    };

_LevelAllocation _$LevelAllocationFromJson(Map<String, dynamic> json) =>
    _LevelAllocation(
      bookId: json['book_id'] as String,
      level: (json['level'] as num).toInt(),
      gridRow: (json['grid_row'] as num).toInt(),
      verseCount: (json['verse_count'] as num).toInt(),
    );

Map<String, dynamic> _$LevelAllocationToJson(_LevelAllocation instance) =>
    <String, dynamic>{
      'book_id': instance.bookId,
      'level': instance.level,
      'grid_row': instance.gridRow,
      'verse_count': instance.verseCount,
    };

_ProperName _$ProperNameFromJson(Map<String, dynamic> json) => _ProperName(
  normalizedForm: json['normalized_form'] as String,
  canonicalForm: json['canonical_form'] as String,
  type: json['type'] as String,
);

Map<String, dynamic> _$ProperNameToJson(_ProperName instance) =>
    <String, dynamic>{
      'normalized_form': instance.normalizedForm,
      'canonical_form': instance.canonicalForm,
      'type': instance.type,
    };

_CorpusManifest _$CorpusManifestFromJson(Map<String, dynamic> json) =>
    _CorpusManifest(
      corpusVersion: json['corpus_version'] as String,
      checksum: json['checksum'] as String,
      allocationVersion: json['allocation_version'] as String,
    );

Map<String, dynamic> _$CorpusManifestToJson(_CorpusManifest instance) =>
    <String, dynamic>{
      'corpus_version': instance.corpusVersion,
      'checksum': instance.checksum,
      'allocation_version': instance.allocationVersion,
    };
