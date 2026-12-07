// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'projections.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$SeenVerse {

 String get profileId; String get bookId; String get verseId;@UtcDateTimeConverter() DateTime get firstSeenAt;/// Niveau de la première question, à titre d'information.
 int get firstSeenLevel;
/// Create a copy of SeenVerse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SeenVerseCopyWith<SeenVerse> get copyWith => _$SeenVerseCopyWithImpl<SeenVerse>(this as SeenVerse, _$identity);

  /// Serializes this SeenVerse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SeenVerse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SeenVerse&&(identical(other.profileId, _this.profileId) || other.profileId == _this.profileId)&&(identical(other.bookId, _this.bookId) || other.bookId == _this.bookId)&&(identical(other.verseId, _this.verseId) || other.verseId == _this.verseId)&&(identical(other.firstSeenAt, _this.firstSeenAt) || other.firstSeenAt == _this.firstSeenAt)&&(identical(other.firstSeenLevel, _this.firstSeenLevel) || other.firstSeenLevel == _this.firstSeenLevel));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SeenVerse;
  return Object.hash(runtimeType,_this.profileId,_this.bookId,_this.verseId,_this.firstSeenAt,_this.firstSeenLevel);
}

@override
String toString() {
  final _this = this as SeenVerse;
  return 'SeenVerse(profileId: ${_this.profileId}, bookId: ${_this.bookId}, verseId: ${_this.verseId}, firstSeenAt: ${_this.firstSeenAt}, firstSeenLevel: ${_this.firstSeenLevel})';
}


}

/// @nodoc
abstract mixin class $SeenVerseCopyWith<$Res>  {
  factory $SeenVerseCopyWith(SeenVerse value, $Res Function(SeenVerse) _then) = _$SeenVerseCopyWithImpl;
@useResult
$Res call({
 String profileId, String bookId, String verseId,@UtcDateTimeConverter() DateTime firstSeenAt, int firstSeenLevel
});




}
/// @nodoc
class _$SeenVerseCopyWithImpl<$Res>
    implements $SeenVerseCopyWith<$Res> {
  _$SeenVerseCopyWithImpl(this._self, this._then);

  final SeenVerse _self;
  final $Res Function(SeenVerse) _then;

/// Create a copy of SeenVerse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? profileId = null,Object? bookId = null,Object? verseId = null,Object? firstSeenAt = null,Object? firstSeenLevel = null,}) {
  return _then(SeenVerse(
profileId: null == profileId ? _self.profileId : profileId // ignore: cast_nullable_to_non_nullable
as String,bookId: null == bookId ? _self.bookId : bookId // ignore: cast_nullable_to_non_nullable
as String,verseId: null == verseId ? _self.verseId : verseId // ignore: cast_nullable_to_non_nullable
as String,firstSeenAt: null == firstSeenAt ? _self.firstSeenAt : firstSeenAt // ignore: cast_nullable_to_non_nullable
as DateTime,firstSeenLevel: null == firstSeenLevel ? _self.firstSeenLevel : firstSeenLevel // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [SeenVerse].
extension SeenVersePatterns on SeenVerse {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SeenVerse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SeenVerse() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SeenVerse value)  $default,){
final _that = this;
switch (_that) {
case _SeenVerse():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SeenVerse value)?  $default,){
final _that = this;
switch (_that) {
case _SeenVerse() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String profileId,  String bookId,  String verseId, @UtcDateTimeConverter()  DateTime firstSeenAt,  int firstSeenLevel)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SeenVerse() when $default != null:
return $default(_that.profileId,_that.bookId,_that.verseId,_that.firstSeenAt,_that.firstSeenLevel);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String profileId,  String bookId,  String verseId, @UtcDateTimeConverter()  DateTime firstSeenAt,  int firstSeenLevel)  $default,) {final _that = this;
switch (_that) {
case _SeenVerse():
return $default(_that.profileId,_that.bookId,_that.verseId,_that.firstSeenAt,_that.firstSeenLevel);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String profileId,  String bookId,  String verseId, @UtcDateTimeConverter()  DateTime firstSeenAt,  int firstSeenLevel)?  $default,) {final _that = this;
switch (_that) {
case _SeenVerse() when $default != null:
return $default(_that.profileId,_that.bookId,_that.verseId,_that.firstSeenAt,_that.firstSeenLevel);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SeenVerse implements SeenVerse {
  const _SeenVerse({required this.profileId, required this.bookId, required this.verseId, @UtcDateTimeConverter() required this.firstSeenAt, required this.firstSeenLevel});
  factory _SeenVerse.fromJson(Map<String, dynamic> json) => _$SeenVerseFromJson(json);

@override final  String profileId;
@override final  String bookId;
@override final  String verseId;
@override@UtcDateTimeConverter() final  DateTime firstSeenAt;
/// Niveau de la première question, à titre d'information.
@override final  int firstSeenLevel;

/// Create a copy of SeenVerse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SeenVerseCopyWith<_SeenVerse> get copyWith => __$SeenVerseCopyWithImpl<_SeenVerse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SeenVerseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SeenVerse&&(identical(other.profileId, profileId) || other.profileId == profileId)&&(identical(other.bookId, bookId) || other.bookId == bookId)&&(identical(other.verseId, verseId) || other.verseId == verseId)&&(identical(other.firstSeenAt, firstSeenAt) || other.firstSeenAt == firstSeenAt)&&(identical(other.firstSeenLevel, firstSeenLevel) || other.firstSeenLevel == firstSeenLevel));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,profileId,bookId,verseId,firstSeenAt,firstSeenLevel);
}

@override
String toString() {
    return 'SeenVerse(profileId: $profileId, bookId: $bookId, verseId: $verseId, firstSeenAt: $firstSeenAt, firstSeenLevel: $firstSeenLevel)';
}


}

/// @nodoc
abstract mixin class _$SeenVerseCopyWith<$Res> implements $SeenVerseCopyWith<$Res> {
  factory _$SeenVerseCopyWith(_SeenVerse value, $Res Function(_SeenVerse) _then) = __$SeenVerseCopyWithImpl;
@override @useResult
$Res call({
 String profileId, String bookId, String verseId,@UtcDateTimeConverter() DateTime firstSeenAt, int firstSeenLevel
});




}
/// @nodoc
class __$SeenVerseCopyWithImpl<$Res>
    implements _$SeenVerseCopyWith<$Res> {
  __$SeenVerseCopyWithImpl(this._self, this._then);

  final _SeenVerse _self;
  final $Res Function(_SeenVerse) _then;

/// Create a copy of SeenVerse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? profileId = null,Object? bookId = null,Object? verseId = null,Object? firstSeenAt = null,Object? firstSeenLevel = null,}) {
  return _then(_SeenVerse(
profileId: null == profileId ? _self.profileId : profileId // ignore: cast_nullable_to_non_nullable
as String,bookId: null == bookId ? _self.bookId : bookId // ignore: cast_nullable_to_non_nullable
as String,verseId: null == verseId ? _self.verseId : verseId // ignore: cast_nullable_to_non_nullable
as String,firstSeenAt: null == firstSeenAt ? _self.firstSeenAt : firstSeenAt // ignore: cast_nullable_to_non_nullable
as DateTime,firstSeenLevel: null == firstSeenLevel ? _self.firstSeenLevel : firstSeenLevel // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$BookFacts {

 String get bookId; int get levelCount;/// Ligne de grille de chaque niveau.
 Map<int, int> get gridRowByLevel;/// Versets éligibles de chaque niveau (leur budget, D5).
 Map<int, List<String>> get eligibleVerseIdsByLevel;
/// Create a copy of BookFacts
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BookFactsCopyWith<BookFacts> get copyWith => _$BookFactsCopyWithImpl<BookFacts>(this as BookFacts, _$identity);

  /// Serializes this BookFacts to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as BookFacts;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BookFacts&&(identical(other.bookId, _this.bookId) || other.bookId == _this.bookId)&&(identical(other.levelCount, _this.levelCount) || other.levelCount == _this.levelCount)&&const DeepCollectionEquality().equals(other.gridRowByLevel, _this.gridRowByLevel)&&const DeepCollectionEquality().equals(other.eligibleVerseIdsByLevel, _this.eligibleVerseIdsByLevel));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as BookFacts;
  return Object.hash(runtimeType,_this.bookId,_this.levelCount,const DeepCollectionEquality().hash(_this.gridRowByLevel),const DeepCollectionEquality().hash(_this.eligibleVerseIdsByLevel));
}

@override
String toString() {
  final _this = this as BookFacts;
  return 'BookFacts(bookId: ${_this.bookId}, levelCount: ${_this.levelCount}, gridRowByLevel: ${_this.gridRowByLevel}, eligibleVerseIdsByLevel: ${_this.eligibleVerseIdsByLevel})';
}


}

/// @nodoc
abstract mixin class $BookFactsCopyWith<$Res>  {
  factory $BookFactsCopyWith(BookFacts value, $Res Function(BookFacts) _then) = _$BookFactsCopyWithImpl;
@useResult
$Res call({
 String bookId, int levelCount, Map<int, int> gridRowByLevel, Map<int, List<String>> eligibleVerseIdsByLevel
});




}
/// @nodoc
class _$BookFactsCopyWithImpl<$Res>
    implements $BookFactsCopyWith<$Res> {
  _$BookFactsCopyWithImpl(this._self, this._then);

  final BookFacts _self;
  final $Res Function(BookFacts) _then;

/// Create a copy of BookFacts
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? bookId = null,Object? levelCount = null,Object? gridRowByLevel = null,Object? eligibleVerseIdsByLevel = null,}) {
  return _then(BookFacts(
bookId: null == bookId ? _self.bookId : bookId // ignore: cast_nullable_to_non_nullable
as String,levelCount: null == levelCount ? _self.levelCount : levelCount // ignore: cast_nullable_to_non_nullable
as int,gridRowByLevel: null == gridRowByLevel ? _self.gridRowByLevel : gridRowByLevel // ignore: cast_nullable_to_non_nullable
as Map<int, int>,eligibleVerseIdsByLevel: null == eligibleVerseIdsByLevel ? _self.eligibleVerseIdsByLevel : eligibleVerseIdsByLevel // ignore: cast_nullable_to_non_nullable
as Map<int, List<String>>,
  ));
}

}


/// Adds pattern-matching-related methods to [BookFacts].
extension BookFactsPatterns on BookFacts {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BookFacts value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BookFacts() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BookFacts value)  $default,){
final _that = this;
switch (_that) {
case _BookFacts():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BookFacts value)?  $default,){
final _that = this;
switch (_that) {
case _BookFacts() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String bookId,  int levelCount,  Map<int, int> gridRowByLevel,  Map<int, List<String>> eligibleVerseIdsByLevel)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BookFacts() when $default != null:
return $default(_that.bookId,_that.levelCount,_that.gridRowByLevel,_that.eligibleVerseIdsByLevel);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String bookId,  int levelCount,  Map<int, int> gridRowByLevel,  Map<int, List<String>> eligibleVerseIdsByLevel)  $default,) {final _that = this;
switch (_that) {
case _BookFacts():
return $default(_that.bookId,_that.levelCount,_that.gridRowByLevel,_that.eligibleVerseIdsByLevel);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String bookId,  int levelCount,  Map<int, int> gridRowByLevel,  Map<int, List<String>> eligibleVerseIdsByLevel)?  $default,) {final _that = this;
switch (_that) {
case _BookFacts() when $default != null:
return $default(_that.bookId,_that.levelCount,_that.gridRowByLevel,_that.eligibleVerseIdsByLevel);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _BookFacts implements BookFacts {
  const _BookFacts({required this.bookId, required this.levelCount, required  Map<int, int> gridRowByLevel, required  Map<int, List<String>> eligibleVerseIdsByLevel}): _gridRowByLevel = gridRowByLevel,_eligibleVerseIdsByLevel = eligibleVerseIdsByLevel;
  factory _BookFacts.fromJson(Map<String, dynamic> json) => _$BookFactsFromJson(json);

@override final  String bookId;
@override final  int levelCount;
/// Ligne de grille de chaque niveau.
 final  Map<int, int> _gridRowByLevel;
/// Ligne de grille de chaque niveau.
@override Map<int, int> get gridRowByLevel {
  if (_gridRowByLevel is EqualUnmodifiableMapView) return _gridRowByLevel;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_gridRowByLevel);
}

/// Versets éligibles de chaque niveau (leur budget, D5).
 final  Map<int, List<String>> _eligibleVerseIdsByLevel;
/// Versets éligibles de chaque niveau (leur budget, D5).
@override Map<int, List<String>> get eligibleVerseIdsByLevel {
  if (_eligibleVerseIdsByLevel is EqualUnmodifiableMapView) return _eligibleVerseIdsByLevel;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_eligibleVerseIdsByLevel);
}


/// Create a copy of BookFacts
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BookFactsCopyWith<_BookFacts> get copyWith => __$BookFactsCopyWithImpl<_BookFacts>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BookFactsToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BookFacts&&(identical(other.bookId, bookId) || other.bookId == bookId)&&(identical(other.levelCount, levelCount) || other.levelCount == levelCount)&&const DeepCollectionEquality().equals(other.gridRowByLevel, _gridRowByLevel)&&const DeepCollectionEquality().equals(other.eligibleVerseIdsByLevel, _eligibleVerseIdsByLevel));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,bookId,levelCount,const DeepCollectionEquality().hash(_gridRowByLevel),const DeepCollectionEquality().hash(_eligibleVerseIdsByLevel));
}

@override
String toString() {
    return 'BookFacts(bookId: $bookId, levelCount: $levelCount, gridRowByLevel: $gridRowByLevel, eligibleVerseIdsByLevel: $eligibleVerseIdsByLevel)';
}


}

/// @nodoc
abstract mixin class _$BookFactsCopyWith<$Res> implements $BookFactsCopyWith<$Res> {
  factory _$BookFactsCopyWith(_BookFacts value, $Res Function(_BookFacts) _then) = __$BookFactsCopyWithImpl;
@override @useResult
$Res call({
 String bookId, int levelCount, Map<int, int> gridRowByLevel, Map<int, List<String>> eligibleVerseIdsByLevel
});




}
/// @nodoc
class __$BookFactsCopyWithImpl<$Res>
    implements _$BookFactsCopyWith<$Res> {
  __$BookFactsCopyWithImpl(this._self, this._then);

  final _BookFacts _self;
  final $Res Function(_BookFacts) _then;

/// Create a copy of BookFacts
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? bookId = null,Object? levelCount = null,Object? gridRowByLevel = null,Object? eligibleVerseIdsByLevel = null,}) {
  return _then(_BookFacts(
bookId: null == bookId ? _self.bookId : bookId // ignore: cast_nullable_to_non_nullable
as String,levelCount: null == levelCount ? _self.levelCount : levelCount // ignore: cast_nullable_to_non_nullable
as int,gridRowByLevel: null == gridRowByLevel ? _self._gridRowByLevel : gridRowByLevel // ignore: cast_nullable_to_non_nullable
as Map<int, int>,eligibleVerseIdsByLevel: null == eligibleVerseIdsByLevel ? _self._eligibleVerseIdsByLevel : eligibleVerseIdsByLevel // ignore: cast_nullable_to_non_nullable
as Map<int, List<String>>,
  ));
}


}


/// @nodoc
mixin _$BookProgress {

 String get bookId;/// Versets éligibles déjà vus.
 int get seenEligibleCount;/// Total des versets éligibles du livre (D4).
 int get eligibleCount; List<int> get unlockedLevels;/// Niveaux sans assez de versets nouveaux pour une série (PROG-07).
 List<int> get exhaustedLevels;/// Nombre de séries de découverte validées, par niveau.
 Map<int, int> get passedSeriesByLevel; BookProgressState get state;
/// Create a copy of BookProgress
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BookProgressCopyWith<BookProgress> get copyWith => _$BookProgressCopyWithImpl<BookProgress>(this as BookProgress, _$identity);

  /// Serializes this BookProgress to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as BookProgress;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BookProgress&&(identical(other.bookId, _this.bookId) || other.bookId == _this.bookId)&&(identical(other.seenEligibleCount, _this.seenEligibleCount) || other.seenEligibleCount == _this.seenEligibleCount)&&(identical(other.eligibleCount, _this.eligibleCount) || other.eligibleCount == _this.eligibleCount)&&const DeepCollectionEquality().equals(other.unlockedLevels, _this.unlockedLevels)&&const DeepCollectionEquality().equals(other.exhaustedLevels, _this.exhaustedLevels)&&const DeepCollectionEquality().equals(other.passedSeriesByLevel, _this.passedSeriesByLevel)&&(identical(other.state, _this.state) || other.state == _this.state));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as BookProgress;
  return Object.hash(runtimeType,_this.bookId,_this.seenEligibleCount,_this.eligibleCount,const DeepCollectionEquality().hash(_this.unlockedLevels),const DeepCollectionEquality().hash(_this.exhaustedLevels),const DeepCollectionEquality().hash(_this.passedSeriesByLevel),_this.state);
}

@override
String toString() {
  final _this = this as BookProgress;
  return 'BookProgress(bookId: ${_this.bookId}, seenEligibleCount: ${_this.seenEligibleCount}, eligibleCount: ${_this.eligibleCount}, unlockedLevels: ${_this.unlockedLevels}, exhaustedLevels: ${_this.exhaustedLevels}, passedSeriesByLevel: ${_this.passedSeriesByLevel}, state: ${_this.state})';
}


}

/// @nodoc
abstract mixin class $BookProgressCopyWith<$Res>  {
  factory $BookProgressCopyWith(BookProgress value, $Res Function(BookProgress) _then) = _$BookProgressCopyWithImpl;
@useResult
$Res call({
 String bookId, int seenEligibleCount, int eligibleCount, List<int> unlockedLevels, List<int> exhaustedLevels, Map<int, int> passedSeriesByLevel, BookProgressState state
});




}
/// @nodoc
class _$BookProgressCopyWithImpl<$Res>
    implements $BookProgressCopyWith<$Res> {
  _$BookProgressCopyWithImpl(this._self, this._then);

  final BookProgress _self;
  final $Res Function(BookProgress) _then;

/// Create a copy of BookProgress
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? bookId = null,Object? seenEligibleCount = null,Object? eligibleCount = null,Object? unlockedLevels = null,Object? exhaustedLevels = null,Object? passedSeriesByLevel = null,Object? state = null,}) {
  return _then(BookProgress(
bookId: null == bookId ? _self.bookId : bookId // ignore: cast_nullable_to_non_nullable
as String,seenEligibleCount: null == seenEligibleCount ? _self.seenEligibleCount : seenEligibleCount // ignore: cast_nullable_to_non_nullable
as int,eligibleCount: null == eligibleCount ? _self.eligibleCount : eligibleCount // ignore: cast_nullable_to_non_nullable
as int,unlockedLevels: null == unlockedLevels ? _self.unlockedLevels : unlockedLevels // ignore: cast_nullable_to_non_nullable
as List<int>,exhaustedLevels: null == exhaustedLevels ? _self.exhaustedLevels : exhaustedLevels // ignore: cast_nullable_to_non_nullable
as List<int>,passedSeriesByLevel: null == passedSeriesByLevel ? _self.passedSeriesByLevel : passedSeriesByLevel // ignore: cast_nullable_to_non_nullable
as Map<int, int>,state: null == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as BookProgressState,
  ));
}

}


/// Adds pattern-matching-related methods to [BookProgress].
extension BookProgressPatterns on BookProgress {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BookProgress value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BookProgress() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BookProgress value)  $default,){
final _that = this;
switch (_that) {
case _BookProgress():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BookProgress value)?  $default,){
final _that = this;
switch (_that) {
case _BookProgress() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String bookId,  int seenEligibleCount,  int eligibleCount,  List<int> unlockedLevels,  List<int> exhaustedLevels,  Map<int, int> passedSeriesByLevel,  BookProgressState state)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BookProgress() when $default != null:
return $default(_that.bookId,_that.seenEligibleCount,_that.eligibleCount,_that.unlockedLevels,_that.exhaustedLevels,_that.passedSeriesByLevel,_that.state);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String bookId,  int seenEligibleCount,  int eligibleCount,  List<int> unlockedLevels,  List<int> exhaustedLevels,  Map<int, int> passedSeriesByLevel,  BookProgressState state)  $default,) {final _that = this;
switch (_that) {
case _BookProgress():
return $default(_that.bookId,_that.seenEligibleCount,_that.eligibleCount,_that.unlockedLevels,_that.exhaustedLevels,_that.passedSeriesByLevel,_that.state);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String bookId,  int seenEligibleCount,  int eligibleCount,  List<int> unlockedLevels,  List<int> exhaustedLevels,  Map<int, int> passedSeriesByLevel,  BookProgressState state)?  $default,) {final _that = this;
switch (_that) {
case _BookProgress() when $default != null:
return $default(_that.bookId,_that.seenEligibleCount,_that.eligibleCount,_that.unlockedLevels,_that.exhaustedLevels,_that.passedSeriesByLevel,_that.state);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _BookProgress extends BookProgress {
  const _BookProgress({required this.bookId, required this.seenEligibleCount, required this.eligibleCount,  List<int> unlockedLevels = const <int>[1],  List<int> exhaustedLevels = const <int>[],  Map<int, int> passedSeriesByLevel = const <int, int>{}, this.state = BookProgressState.notStarted}): _unlockedLevels = unlockedLevels,_exhaustedLevels = exhaustedLevels,_passedSeriesByLevel = passedSeriesByLevel,super._();
  factory _BookProgress.fromJson(Map<String, dynamic> json) => _$BookProgressFromJson(json);

@override final  String bookId;
/// Versets éligibles déjà vus.
@override final  int seenEligibleCount;
/// Total des versets éligibles du livre (D4).
@override final  int eligibleCount;
 final  List<int> _unlockedLevels;
@override@JsonKey() List<int> get unlockedLevels {
  if (_unlockedLevels is EqualUnmodifiableListView) return _unlockedLevels;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_unlockedLevels);
}

/// Niveaux sans assez de versets nouveaux pour une série (PROG-07).
 final  List<int> _exhaustedLevels;
/// Niveaux sans assez de versets nouveaux pour une série (PROG-07).
@override@JsonKey() List<int> get exhaustedLevels {
  if (_exhaustedLevels is EqualUnmodifiableListView) return _exhaustedLevels;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_exhaustedLevels);
}

/// Nombre de séries de découverte validées, par niveau.
 final  Map<int, int> _passedSeriesByLevel;
/// Nombre de séries de découverte validées, par niveau.
@override@JsonKey() Map<int, int> get passedSeriesByLevel {
  if (_passedSeriesByLevel is EqualUnmodifiableMapView) return _passedSeriesByLevel;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_passedSeriesByLevel);
}

@override@JsonKey() final  BookProgressState state;

/// Create a copy of BookProgress
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BookProgressCopyWith<_BookProgress> get copyWith => __$BookProgressCopyWithImpl<_BookProgress>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BookProgressToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BookProgress&&(identical(other.bookId, bookId) || other.bookId == bookId)&&(identical(other.seenEligibleCount, seenEligibleCount) || other.seenEligibleCount == seenEligibleCount)&&(identical(other.eligibleCount, eligibleCount) || other.eligibleCount == eligibleCount)&&const DeepCollectionEquality().equals(other.unlockedLevels, _unlockedLevels)&&const DeepCollectionEquality().equals(other.exhaustedLevels, _exhaustedLevels)&&const DeepCollectionEquality().equals(other.passedSeriesByLevel, _passedSeriesByLevel)&&(identical(other.state, state) || other.state == state));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,bookId,seenEligibleCount,eligibleCount,const DeepCollectionEquality().hash(_unlockedLevels),const DeepCollectionEquality().hash(_exhaustedLevels),const DeepCollectionEquality().hash(_passedSeriesByLevel),state);
}

@override
String toString() {
    return 'BookProgress(bookId: $bookId, seenEligibleCount: $seenEligibleCount, eligibleCount: $eligibleCount, unlockedLevels: $unlockedLevels, exhaustedLevels: $exhaustedLevels, passedSeriesByLevel: $passedSeriesByLevel, state: $state)';
}


}

/// @nodoc
abstract mixin class _$BookProgressCopyWith<$Res> implements $BookProgressCopyWith<$Res> {
  factory _$BookProgressCopyWith(_BookProgress value, $Res Function(_BookProgress) _then) = __$BookProgressCopyWithImpl;
@override @useResult
$Res call({
 String bookId, int seenEligibleCount, int eligibleCount, List<int> unlockedLevels, List<int> exhaustedLevels, Map<int, int> passedSeriesByLevel, BookProgressState state
});




}
/// @nodoc
class __$BookProgressCopyWithImpl<$Res>
    implements _$BookProgressCopyWith<$Res> {
  __$BookProgressCopyWithImpl(this._self, this._then);

  final _BookProgress _self;
  final $Res Function(_BookProgress) _then;

/// Create a copy of BookProgress
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? bookId = null,Object? seenEligibleCount = null,Object? eligibleCount = null,Object? unlockedLevels = null,Object? exhaustedLevels = null,Object? passedSeriesByLevel = null,Object? state = null,}) {
  return _then(_BookProgress(
bookId: null == bookId ? _self.bookId : bookId // ignore: cast_nullable_to_non_nullable
as String,seenEligibleCount: null == seenEligibleCount ? _self.seenEligibleCount : seenEligibleCount // ignore: cast_nullable_to_non_nullable
as int,eligibleCount: null == eligibleCount ? _self.eligibleCount : eligibleCount // ignore: cast_nullable_to_non_nullable
as int,unlockedLevels: null == unlockedLevels ? _self._unlockedLevels : unlockedLevels // ignore: cast_nullable_to_non_nullable
as List<int>,exhaustedLevels: null == exhaustedLevels ? _self._exhaustedLevels : exhaustedLevels // ignore: cast_nullable_to_non_nullable
as List<int>,passedSeriesByLevel: null == passedSeriesByLevel ? _self._passedSeriesByLevel : passedSeriesByLevel // ignore: cast_nullable_to_non_nullable
as Map<int, int>,state: null == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as BookProgressState,
  ));
}


}


/// @nodoc
mixin _$RevisionItem {

 String get verseId; String get bookId;/// Boîte de Leitner, de 1 à 5.
 int get box;/// Date à partir de laquelle le verset revient (UTC).
@UtcDateTimeConverter() DateTime get dueAt;/// Dernier patron utilisé sur ce verset : la révision en prend un autre
/// si possible (GEN-09).
 PatternId get lastPatternId; String get lastFingerprint;
/// Create a copy of RevisionItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RevisionItemCopyWith<RevisionItem> get copyWith => _$RevisionItemCopyWithImpl<RevisionItem>(this as RevisionItem, _$identity);

  /// Serializes this RevisionItem to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as RevisionItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RevisionItem&&(identical(other.verseId, _this.verseId) || other.verseId == _this.verseId)&&(identical(other.bookId, _this.bookId) || other.bookId == _this.bookId)&&(identical(other.box, _this.box) || other.box == _this.box)&&(identical(other.dueAt, _this.dueAt) || other.dueAt == _this.dueAt)&&(identical(other.lastPatternId, _this.lastPatternId) || other.lastPatternId == _this.lastPatternId)&&(identical(other.lastFingerprint, _this.lastFingerprint) || other.lastFingerprint == _this.lastFingerprint));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as RevisionItem;
  return Object.hash(runtimeType,_this.verseId,_this.bookId,_this.box,_this.dueAt,_this.lastPatternId,_this.lastFingerprint);
}

@override
String toString() {
  final _this = this as RevisionItem;
  return 'RevisionItem(verseId: ${_this.verseId}, bookId: ${_this.bookId}, box: ${_this.box}, dueAt: ${_this.dueAt}, lastPatternId: ${_this.lastPatternId}, lastFingerprint: ${_this.lastFingerprint})';
}


}

/// @nodoc
abstract mixin class $RevisionItemCopyWith<$Res>  {
  factory $RevisionItemCopyWith(RevisionItem value, $Res Function(RevisionItem) _then) = _$RevisionItemCopyWithImpl;
@useResult
$Res call({
 String verseId, String bookId, int box,@UtcDateTimeConverter() DateTime dueAt, PatternId lastPatternId, String lastFingerprint
});




}
/// @nodoc
class _$RevisionItemCopyWithImpl<$Res>
    implements $RevisionItemCopyWith<$Res> {
  _$RevisionItemCopyWithImpl(this._self, this._then);

  final RevisionItem _self;
  final $Res Function(RevisionItem) _then;

/// Create a copy of RevisionItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? verseId = null,Object? bookId = null,Object? box = null,Object? dueAt = null,Object? lastPatternId = null,Object? lastFingerprint = null,}) {
  return _then(RevisionItem(
verseId: null == verseId ? _self.verseId : verseId // ignore: cast_nullable_to_non_nullable
as String,bookId: null == bookId ? _self.bookId : bookId // ignore: cast_nullable_to_non_nullable
as String,box: null == box ? _self.box : box // ignore: cast_nullable_to_non_nullable
as int,dueAt: null == dueAt ? _self.dueAt : dueAt // ignore: cast_nullable_to_non_nullable
as DateTime,lastPatternId: null == lastPatternId ? _self.lastPatternId : lastPatternId // ignore: cast_nullable_to_non_nullable
as PatternId,lastFingerprint: null == lastFingerprint ? _self.lastFingerprint : lastFingerprint // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [RevisionItem].
extension RevisionItemPatterns on RevisionItem {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RevisionItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RevisionItem() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RevisionItem value)  $default,){
final _that = this;
switch (_that) {
case _RevisionItem():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RevisionItem value)?  $default,){
final _that = this;
switch (_that) {
case _RevisionItem() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String verseId,  String bookId,  int box, @UtcDateTimeConverter()  DateTime dueAt,  PatternId lastPatternId,  String lastFingerprint)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RevisionItem() when $default != null:
return $default(_that.verseId,_that.bookId,_that.box,_that.dueAt,_that.lastPatternId,_that.lastFingerprint);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String verseId,  String bookId,  int box, @UtcDateTimeConverter()  DateTime dueAt,  PatternId lastPatternId,  String lastFingerprint)  $default,) {final _that = this;
switch (_that) {
case _RevisionItem():
return $default(_that.verseId,_that.bookId,_that.box,_that.dueAt,_that.lastPatternId,_that.lastFingerprint);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String verseId,  String bookId,  int box, @UtcDateTimeConverter()  DateTime dueAt,  PatternId lastPatternId,  String lastFingerprint)?  $default,) {final _that = this;
switch (_that) {
case _RevisionItem() when $default != null:
return $default(_that.verseId,_that.bookId,_that.box,_that.dueAt,_that.lastPatternId,_that.lastFingerprint);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RevisionItem implements RevisionItem {
  const _RevisionItem({required this.verseId, required this.bookId, required this.box, @UtcDateTimeConverter() required this.dueAt, required this.lastPatternId, required this.lastFingerprint});
  factory _RevisionItem.fromJson(Map<String, dynamic> json) => _$RevisionItemFromJson(json);

@override final  String verseId;
@override final  String bookId;
/// Boîte de Leitner, de 1 à 5.
@override final  int box;
/// Date à partir de laquelle le verset revient (UTC).
@override@UtcDateTimeConverter() final  DateTime dueAt;
/// Dernier patron utilisé sur ce verset : la révision en prend un autre
/// si possible (GEN-09).
@override final  PatternId lastPatternId;
@override final  String lastFingerprint;

/// Create a copy of RevisionItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RevisionItemCopyWith<_RevisionItem> get copyWith => __$RevisionItemCopyWithImpl<_RevisionItem>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RevisionItemToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RevisionItem&&(identical(other.verseId, verseId) || other.verseId == verseId)&&(identical(other.bookId, bookId) || other.bookId == bookId)&&(identical(other.box, box) || other.box == box)&&(identical(other.dueAt, dueAt) || other.dueAt == dueAt)&&(identical(other.lastPatternId, lastPatternId) || other.lastPatternId == lastPatternId)&&(identical(other.lastFingerprint, lastFingerprint) || other.lastFingerprint == lastFingerprint));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,verseId,bookId,box,dueAt,lastPatternId,lastFingerprint);
}

@override
String toString() {
    return 'RevisionItem(verseId: $verseId, bookId: $bookId, box: $box, dueAt: $dueAt, lastPatternId: $lastPatternId, lastFingerprint: $lastFingerprint)';
}


}

/// @nodoc
abstract mixin class _$RevisionItemCopyWith<$Res> implements $RevisionItemCopyWith<$Res> {
  factory _$RevisionItemCopyWith(_RevisionItem value, $Res Function(_RevisionItem) _then) = __$RevisionItemCopyWithImpl;
@override @useResult
$Res call({
 String verseId, String bookId, int box,@UtcDateTimeConverter() DateTime dueAt, PatternId lastPatternId, String lastFingerprint
});




}
/// @nodoc
class __$RevisionItemCopyWithImpl<$Res>
    implements _$RevisionItemCopyWith<$Res> {
  __$RevisionItemCopyWithImpl(this._self, this._then);

  final _RevisionItem _self;
  final $Res Function(_RevisionItem) _then;

/// Create a copy of RevisionItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? verseId = null,Object? bookId = null,Object? box = null,Object? dueAt = null,Object? lastPatternId = null,Object? lastFingerprint = null,}) {
  return _then(_RevisionItem(
verseId: null == verseId ? _self.verseId : verseId // ignore: cast_nullable_to_non_nullable
as String,bookId: null == bookId ? _self.bookId : bookId // ignore: cast_nullable_to_non_nullable
as String,box: null == box ? _self.box : box // ignore: cast_nullable_to_non_nullable
as int,dueAt: null == dueAt ? _self.dueAt : dueAt // ignore: cast_nullable_to_non_nullable
as DateTime,lastPatternId: null == lastPatternId ? _self.lastPatternId : lastPatternId // ignore: cast_nullable_to_non_nullable
as PatternId,lastFingerprint: null == lastFingerprint ? _self.lastFingerprint : lastFingerprint // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
