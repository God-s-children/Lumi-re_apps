// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'series.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Series {

/// UUID, fourni par l'application à la demande de série.
 String get id; String get bookId; int get level; SeriesKind get kind;/// Rang de la série pour ce livre, ce niveau et ce type, à partir de 0.
 int get index;/// Graine de la série (GEN-02).
 int get seed; List<Question> get questions; SeriesState get state;
/// Create a copy of Series
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SeriesCopyWith<Series> get copyWith => _$SeriesCopyWithImpl<Series>(this as Series, _$identity);

  /// Serializes this Series to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Series;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Series&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.bookId, _this.bookId) || other.bookId == _this.bookId)&&(identical(other.level, _this.level) || other.level == _this.level)&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.index, _this.index) || other.index == _this.index)&&(identical(other.seed, _this.seed) || other.seed == _this.seed)&&const DeepCollectionEquality().equals(other.questions, _this.questions)&&(identical(other.state, _this.state) || other.state == _this.state));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Series;
  return Object.hash(runtimeType,_this.id,_this.bookId,_this.level,_this.kind,_this.index,_this.seed,const DeepCollectionEquality().hash(_this.questions),_this.state);
}

@override
String toString() {
  final _this = this as Series;
  return 'Series(id: ${_this.id}, bookId: ${_this.bookId}, level: ${_this.level}, kind: ${_this.kind}, index: ${_this.index}, seed: ${_this.seed}, questions: ${_this.questions}, state: ${_this.state})';
}


}

/// @nodoc
abstract mixin class $SeriesCopyWith<$Res>  {
  factory $SeriesCopyWith(Series value, $Res Function(Series) _then) = _$SeriesCopyWithImpl;
@useResult
$Res call({
 String id, String bookId, int level, SeriesKind kind, int index, int seed, List<Question> questions, SeriesState state
});




}
/// @nodoc
class _$SeriesCopyWithImpl<$Res>
    implements $SeriesCopyWith<$Res> {
  _$SeriesCopyWithImpl(this._self, this._then);

  final Series _self;
  final $Res Function(Series) _then;

/// Create a copy of Series
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? bookId = null,Object? level = null,Object? kind = null,Object? index = null,Object? seed = null,Object? questions = null,Object? state = null,}) {
  return _then(Series(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,bookId: null == bookId ? _self.bookId : bookId // ignore: cast_nullable_to_non_nullable
as String,level: null == level ? _self.level : level // ignore: cast_nullable_to_non_nullable
as int,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as SeriesKind,index: null == index ? _self.index : index // ignore: cast_nullable_to_non_nullable
as int,seed: null == seed ? _self.seed : seed // ignore: cast_nullable_to_non_nullable
as int,questions: null == questions ? _self.questions : questions // ignore: cast_nullable_to_non_nullable
as List<Question>,state: null == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as SeriesState,
  ));
}

}


/// Adds pattern-matching-related methods to [Series].
extension SeriesPatterns on Series {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Series value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Series() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Series value)  $default,){
final _that = this;
switch (_that) {
case _Series():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Series value)?  $default,){
final _that = this;
switch (_that) {
case _Series() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String bookId,  int level,  SeriesKind kind,  int index,  int seed,  List<Question> questions,  SeriesState state)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Series() when $default != null:
return $default(_that.id,_that.bookId,_that.level,_that.kind,_that.index,_that.seed,_that.questions,_that.state);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String bookId,  int level,  SeriesKind kind,  int index,  int seed,  List<Question> questions,  SeriesState state)  $default,) {final _that = this;
switch (_that) {
case _Series():
return $default(_that.id,_that.bookId,_that.level,_that.kind,_that.index,_that.seed,_that.questions,_that.state);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String bookId,  int level,  SeriesKind kind,  int index,  int seed,  List<Question> questions,  SeriesState state)?  $default,) {final _that = this;
switch (_that) {
case _Series() when $default != null:
return $default(_that.id,_that.bookId,_that.level,_that.kind,_that.index,_that.seed,_that.questions,_that.state);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Series implements Series {
  const _Series({required this.id, required this.bookId, required this.level, required this.kind, required this.index, required this.seed, required  List<Question> questions, this.state = SeriesState.inProgress}): _questions = questions;
  factory _Series.fromJson(Map<String, dynamic> json) => _$SeriesFromJson(json);

/// UUID, fourni par l'application à la demande de série.
@override final  String id;
@override final  String bookId;
@override final  int level;
@override final  SeriesKind kind;
/// Rang de la série pour ce livre, ce niveau et ce type, à partir de 0.
@override final  int index;
/// Graine de la série (GEN-02).
@override final  int seed;
 final  List<Question> _questions;
@override List<Question> get questions {
  if (_questions is EqualUnmodifiableListView) return _questions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_questions);
}

@override@JsonKey() final  SeriesState state;

/// Create a copy of Series
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SeriesCopyWith<_Series> get copyWith => __$SeriesCopyWithImpl<_Series>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SeriesToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Series&&(identical(other.id, id) || other.id == id)&&(identical(other.bookId, bookId) || other.bookId == bookId)&&(identical(other.level, level) || other.level == level)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.index, index) || other.index == index)&&(identical(other.seed, seed) || other.seed == seed)&&const DeepCollectionEquality().equals(other.questions, _questions)&&(identical(other.state, state) || other.state == state));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,bookId,level,kind,index,seed,const DeepCollectionEquality().hash(_questions),state);
}

@override
String toString() {
    return 'Series(id: $id, bookId: $bookId, level: $level, kind: $kind, index: $index, seed: $seed, questions: $questions, state: $state)';
}


}

/// @nodoc
abstract mixin class _$SeriesCopyWith<$Res> implements $SeriesCopyWith<$Res> {
  factory _$SeriesCopyWith(_Series value, $Res Function(_Series) _then) = __$SeriesCopyWithImpl;
@override @useResult
$Res call({
 String id, String bookId, int level, SeriesKind kind, int index, int seed, List<Question> questions, SeriesState state
});




}
/// @nodoc
class __$SeriesCopyWithImpl<$Res>
    implements _$SeriesCopyWith<$Res> {
  __$SeriesCopyWithImpl(this._self, this._then);

  final _Series _self;
  final $Res Function(_Series) _then;

/// Create a copy of Series
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? bookId = null,Object? level = null,Object? kind = null,Object? index = null,Object? seed = null,Object? questions = null,Object? state = null,}) {
  return _then(_Series(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,bookId: null == bookId ? _self.bookId : bookId // ignore: cast_nullable_to_non_nullable
as String,level: null == level ? _self.level : level // ignore: cast_nullable_to_non_nullable
as int,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as SeriesKind,index: null == index ? _self.index : index // ignore: cast_nullable_to_non_nullable
as int,seed: null == seed ? _self.seed : seed // ignore: cast_nullable_to_non_nullable
as int,questions: null == questions ? _self._questions : questions // ignore: cast_nullable_to_non_nullable
as List<Question>,state: null == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as SeriesState,
  ));
}


}


/// @nodoc
mixin _$SeriesRequest {

/// UUID de la future série.
 String get seriesId; String get profileId; String get bookId; int get level; SeriesKind get kind; int get index;/// Découverte : les versets déjà vus du livre, à ne pas reprendre
/// (GEN-04).
 List<String> get seenVerseIds;/// Révision : les items arrivés à échéance (GEN-09).
 List<RevisionItem> get dueItems;/// Révision : les empreintes déjà servies, à ne jamais redonner (GEN-09).
 List<String> get servedFingerprints;
/// Create a copy of SeriesRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SeriesRequestCopyWith<SeriesRequest> get copyWith => _$SeriesRequestCopyWithImpl<SeriesRequest>(this as SeriesRequest, _$identity);

  /// Serializes this SeriesRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SeriesRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SeriesRequest&&(identical(other.seriesId, _this.seriesId) || other.seriesId == _this.seriesId)&&(identical(other.profileId, _this.profileId) || other.profileId == _this.profileId)&&(identical(other.bookId, _this.bookId) || other.bookId == _this.bookId)&&(identical(other.level, _this.level) || other.level == _this.level)&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.index, _this.index) || other.index == _this.index)&&const DeepCollectionEquality().equals(other.seenVerseIds, _this.seenVerseIds)&&const DeepCollectionEquality().equals(other.dueItems, _this.dueItems)&&const DeepCollectionEquality().equals(other.servedFingerprints, _this.servedFingerprints));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SeriesRequest;
  return Object.hash(runtimeType,_this.seriesId,_this.profileId,_this.bookId,_this.level,_this.kind,_this.index,const DeepCollectionEquality().hash(_this.seenVerseIds),const DeepCollectionEquality().hash(_this.dueItems),const DeepCollectionEquality().hash(_this.servedFingerprints));
}

@override
String toString() {
  final _this = this as SeriesRequest;
  return 'SeriesRequest(seriesId: ${_this.seriesId}, profileId: ${_this.profileId}, bookId: ${_this.bookId}, level: ${_this.level}, kind: ${_this.kind}, index: ${_this.index}, seenVerseIds: ${_this.seenVerseIds}, dueItems: ${_this.dueItems}, servedFingerprints: ${_this.servedFingerprints})';
}


}

/// @nodoc
abstract mixin class $SeriesRequestCopyWith<$Res>  {
  factory $SeriesRequestCopyWith(SeriesRequest value, $Res Function(SeriesRequest) _then) = _$SeriesRequestCopyWithImpl;
@useResult
$Res call({
 String seriesId, String profileId, String bookId, int level, SeriesKind kind, int index, List<String> seenVerseIds, List<RevisionItem> dueItems, List<String> servedFingerprints
});




}
/// @nodoc
class _$SeriesRequestCopyWithImpl<$Res>
    implements $SeriesRequestCopyWith<$Res> {
  _$SeriesRequestCopyWithImpl(this._self, this._then);

  final SeriesRequest _self;
  final $Res Function(SeriesRequest) _then;

/// Create a copy of SeriesRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? seriesId = null,Object? profileId = null,Object? bookId = null,Object? level = null,Object? kind = null,Object? index = null,Object? seenVerseIds = null,Object? dueItems = null,Object? servedFingerprints = null,}) {
  return _then(SeriesRequest(
seriesId: null == seriesId ? _self.seriesId : seriesId // ignore: cast_nullable_to_non_nullable
as String,profileId: null == profileId ? _self.profileId : profileId // ignore: cast_nullable_to_non_nullable
as String,bookId: null == bookId ? _self.bookId : bookId // ignore: cast_nullable_to_non_nullable
as String,level: null == level ? _self.level : level // ignore: cast_nullable_to_non_nullable
as int,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as SeriesKind,index: null == index ? _self.index : index // ignore: cast_nullable_to_non_nullable
as int,seenVerseIds: null == seenVerseIds ? _self.seenVerseIds : seenVerseIds // ignore: cast_nullable_to_non_nullable
as List<String>,dueItems: null == dueItems ? _self.dueItems : dueItems // ignore: cast_nullable_to_non_nullable
as List<RevisionItem>,servedFingerprints: null == servedFingerprints ? _self.servedFingerprints : servedFingerprints // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [SeriesRequest].
extension SeriesRequestPatterns on SeriesRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SeriesRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SeriesRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SeriesRequest value)  $default,){
final _that = this;
switch (_that) {
case _SeriesRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SeriesRequest value)?  $default,){
final _that = this;
switch (_that) {
case _SeriesRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String seriesId,  String profileId,  String bookId,  int level,  SeriesKind kind,  int index,  List<String> seenVerseIds,  List<RevisionItem> dueItems,  List<String> servedFingerprints)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SeriesRequest() when $default != null:
return $default(_that.seriesId,_that.profileId,_that.bookId,_that.level,_that.kind,_that.index,_that.seenVerseIds,_that.dueItems,_that.servedFingerprints);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String seriesId,  String profileId,  String bookId,  int level,  SeriesKind kind,  int index,  List<String> seenVerseIds,  List<RevisionItem> dueItems,  List<String> servedFingerprints)  $default,) {final _that = this;
switch (_that) {
case _SeriesRequest():
return $default(_that.seriesId,_that.profileId,_that.bookId,_that.level,_that.kind,_that.index,_that.seenVerseIds,_that.dueItems,_that.servedFingerprints);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String seriesId,  String profileId,  String bookId,  int level,  SeriesKind kind,  int index,  List<String> seenVerseIds,  List<RevisionItem> dueItems,  List<String> servedFingerprints)?  $default,) {final _that = this;
switch (_that) {
case _SeriesRequest() when $default != null:
return $default(_that.seriesId,_that.profileId,_that.bookId,_that.level,_that.kind,_that.index,_that.seenVerseIds,_that.dueItems,_that.servedFingerprints);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SeriesRequest implements SeriesRequest {
  const _SeriesRequest({required this.seriesId, required this.profileId, required this.bookId, required this.level, required this.kind, required this.index,  List<String> seenVerseIds = const <String>[],  List<RevisionItem> dueItems = const <RevisionItem>[],  List<String> servedFingerprints = const <String>[]}): _seenVerseIds = seenVerseIds,_dueItems = dueItems,_servedFingerprints = servedFingerprints;
  factory _SeriesRequest.fromJson(Map<String, dynamic> json) => _$SeriesRequestFromJson(json);

/// UUID de la future série.
@override final  String seriesId;
@override final  String profileId;
@override final  String bookId;
@override final  int level;
@override final  SeriesKind kind;
@override final  int index;
/// Découverte : les versets déjà vus du livre, à ne pas reprendre
/// (GEN-04).
 final  List<String> _seenVerseIds;
/// Découverte : les versets déjà vus du livre, à ne pas reprendre
/// (GEN-04).
@override@JsonKey() List<String> get seenVerseIds {
  if (_seenVerseIds is EqualUnmodifiableListView) return _seenVerseIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_seenVerseIds);
}

/// Révision : les items arrivés à échéance (GEN-09).
 final  List<RevisionItem> _dueItems;
/// Révision : les items arrivés à échéance (GEN-09).
@override@JsonKey() List<RevisionItem> get dueItems {
  if (_dueItems is EqualUnmodifiableListView) return _dueItems;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_dueItems);
}

/// Révision : les empreintes déjà servies, à ne jamais redonner (GEN-09).
 final  List<String> _servedFingerprints;
/// Révision : les empreintes déjà servies, à ne jamais redonner (GEN-09).
@override@JsonKey() List<String> get servedFingerprints {
  if (_servedFingerprints is EqualUnmodifiableListView) return _servedFingerprints;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_servedFingerprints);
}


/// Create a copy of SeriesRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SeriesRequestCopyWith<_SeriesRequest> get copyWith => __$SeriesRequestCopyWithImpl<_SeriesRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SeriesRequestToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SeriesRequest&&(identical(other.seriesId, seriesId) || other.seriesId == seriesId)&&(identical(other.profileId, profileId) || other.profileId == profileId)&&(identical(other.bookId, bookId) || other.bookId == bookId)&&(identical(other.level, level) || other.level == level)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.index, index) || other.index == index)&&const DeepCollectionEquality().equals(other.seenVerseIds, _seenVerseIds)&&const DeepCollectionEquality().equals(other.dueItems, _dueItems)&&const DeepCollectionEquality().equals(other.servedFingerprints, _servedFingerprints));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,seriesId,profileId,bookId,level,kind,index,const DeepCollectionEquality().hash(_seenVerseIds),const DeepCollectionEquality().hash(_dueItems),const DeepCollectionEquality().hash(_servedFingerprints));
}

@override
String toString() {
    return 'SeriesRequest(seriesId: $seriesId, profileId: $profileId, bookId: $bookId, level: $level, kind: $kind, index: $index, seenVerseIds: $seenVerseIds, dueItems: $dueItems, servedFingerprints: $servedFingerprints)';
}


}

/// @nodoc
abstract mixin class _$SeriesRequestCopyWith<$Res> implements $SeriesRequestCopyWith<$Res> {
  factory _$SeriesRequestCopyWith(_SeriesRequest value, $Res Function(_SeriesRequest) _then) = __$SeriesRequestCopyWithImpl;
@override @useResult
$Res call({
 String seriesId, String profileId, String bookId, int level, SeriesKind kind, int index, List<String> seenVerseIds, List<RevisionItem> dueItems, List<String> servedFingerprints
});




}
/// @nodoc
class __$SeriesRequestCopyWithImpl<$Res>
    implements _$SeriesRequestCopyWith<$Res> {
  __$SeriesRequestCopyWithImpl(this._self, this._then);

  final _SeriesRequest _self;
  final $Res Function(_SeriesRequest) _then;

/// Create a copy of SeriesRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? seriesId = null,Object? profileId = null,Object? bookId = null,Object? level = null,Object? kind = null,Object? index = null,Object? seenVerseIds = null,Object? dueItems = null,Object? servedFingerprints = null,}) {
  return _then(_SeriesRequest(
seriesId: null == seriesId ? _self.seriesId : seriesId // ignore: cast_nullable_to_non_nullable
as String,profileId: null == profileId ? _self.profileId : profileId // ignore: cast_nullable_to_non_nullable
as String,bookId: null == bookId ? _self.bookId : bookId // ignore: cast_nullable_to_non_nullable
as String,level: null == level ? _self.level : level // ignore: cast_nullable_to_non_nullable
as int,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as SeriesKind,index: null == index ? _self.index : index // ignore: cast_nullable_to_non_nullable
as int,seenVerseIds: null == seenVerseIds ? _self._seenVerseIds : seenVerseIds // ignore: cast_nullable_to_non_nullable
as List<String>,dueItems: null == dueItems ? _self._dueItems : dueItems // ignore: cast_nullable_to_non_nullable
as List<RevisionItem>,servedFingerprints: null == servedFingerprints ? _self._servedFingerprints : servedFingerprints // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}

// dart format on
