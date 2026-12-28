// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'projections.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_SeenVerse _$SeenVerseFromJson(Map<String, dynamic> json) => _SeenVerse(
  profileId: json['profile_id'] as String,
  bookId: json['book_id'] as String,
  verseId: json['verse_id'] as String,
  firstSeenAt: const UtcDateTimeConverter().fromJson(
    json['first_seen_at'] as String,
  ),
  firstSeenLevel: (json['first_seen_level'] as num).toInt(),
);

Map<String, dynamic> _$SeenVerseToJson(
  _SeenVerse instance,
) => <String, dynamic>{
  'profile_id': instance.profileId,
  'book_id': instance.bookId,
  'verse_id': instance.verseId,
  'first_seen_at': const UtcDateTimeConverter().toJson(instance.firstSeenAt),
  'first_seen_level': instance.firstSeenLevel,
};

_BookFacts _$BookFactsFromJson(Map<String, dynamic> json) => _BookFacts(
  bookId: json['book_id'] as String,
  levelCount: (json['level_count'] as num).toInt(),
  gridRowByLevel: (json['grid_row_by_level'] as Map<String, dynamic>).map(
    (k, e) => MapEntry(int.parse(k), (e as num).toInt()),
  ),
  eligibleVerseIdsByLevel:
      (json['eligible_verse_ids_by_level'] as Map<String, dynamic>).map(
        (k, e) => MapEntry(
          int.parse(k),
          (e as List<dynamic>).map((e) => e as String).toList(),
        ),
      ),
);

Map<String, dynamic> _$BookFactsToJson(_BookFacts instance) =>
    <String, dynamic>{
      'book_id': instance.bookId,
      'level_count': instance.levelCount,
      'grid_row_by_level': instance.gridRowByLevel.map(
        (k, e) => MapEntry(k.toString(), e),
      ),
      'eligible_verse_ids_by_level': instance.eligibleVerseIdsByLevel.map(
        (k, e) => MapEntry(k.toString(), e),
      ),
    };

_BookProgress _$BookProgressFromJson(Map<String, dynamic> json) =>
    _BookProgress(
      bookId: json['book_id'] as String,
      seenEligibleCount: (json['seen_eligible_count'] as num).toInt(),
      eligibleCount: (json['eligible_count'] as num).toInt(),
      unlockedLevels:
          (json['unlocked_levels'] as List<dynamic>?)
              ?.map((e) => (e as num).toInt())
              .toList() ??
          const <int>[1],
      exhaustedLevels:
          (json['exhausted_levels'] as List<dynamic>?)
              ?.map((e) => (e as num).toInt())
              .toList() ??
          const <int>[],
      passedSeriesByLevel:
          (json['passed_series_by_level'] as Map<String, dynamic>?)?.map(
            (k, e) => MapEntry(int.parse(k), (e as num).toInt()),
          ) ??
          const <int, int>{},
      state:
          $enumDecodeNullable(_$BookProgressStateEnumMap, json['state']) ??
          BookProgressState.notStarted,
    );

Map<String, dynamic> _$BookProgressToJson(_BookProgress instance) =>
    <String, dynamic>{
      'book_id': instance.bookId,
      'seen_eligible_count': instance.seenEligibleCount,
      'eligible_count': instance.eligibleCount,
      'unlocked_levels': instance.unlockedLevels,
      'exhausted_levels': instance.exhaustedLevels,
      'passed_series_by_level': instance.passedSeriesByLevel.map(
        (k, e) => MapEntry(k.toString(), e),
      ),
      'state': _$BookProgressStateEnumMap[instance.state]!,
    };

const _$BookProgressStateEnumMap = {
  BookProgressState.notStarted: 'not_started',
  BookProgressState.inProgress: 'in_progress',
  BookProgressState.covered: 'covered',
};

_RevisionItem _$RevisionItemFromJson(Map<String, dynamic> json) =>
    _RevisionItem(
      verseId: json['verse_id'] as String,
      bookId: json['book_id'] as String,
      box: (json['box'] as num).toInt(),
      dueAt: const UtcDateTimeConverter().fromJson(json['due_at'] as String),
      lastPatternId: $enumDecode(_$PatternIdEnumMap, json['last_pattern_id']),
      lastFingerprint: json['last_fingerprint'] as String,
    );

Map<String, dynamic> _$RevisionItemToJson(_RevisionItem instance) =>
    <String, dynamic>{
      'verse_id': instance.verseId,
      'book_id': instance.bookId,
      'box': instance.box,
      'due_at': const UtcDateTimeConverter().toJson(instance.dueAt),
      'last_pattern_id': _$PatternIdEnumMap[instance.lastPatternId]!,
      'last_fingerprint': instance.lastFingerprint,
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
