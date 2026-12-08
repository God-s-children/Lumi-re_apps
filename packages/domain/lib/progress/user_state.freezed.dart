// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'user_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$BookState {

 String get bookId; List<JournalEvent> get events;/// Les versets vus, avec la date et le niveau de la première réponse.
 Map<String, SeenVerse> get seen;/// Les paliers déjà affichés (`MilestoneEvent`).
 Set<int> get shownMilestones;/// Les séries du livre, par identifiant (LUM-072).
 Map<String, SeriesRecord> get series;/// La file de révision Leitner, par verset (LUM-073).
 Map<String, RevisionItem> get revision;
/// Create a copy of BookState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BookStateCopyWith<BookState> get copyWith => _$BookStateCopyWithImpl<BookState>(this as BookState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as BookState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BookState&&(identical(other.bookId, _this.bookId) || other.bookId == _this.bookId)&&const DeepCollectionEquality().equals(other.events, _this.events)&&const DeepCollectionEquality().equals(other.seen, _this.seen)&&const DeepCollectionEquality().equals(other.shownMilestones, _this.shownMilestones)&&const DeepCollectionEquality().equals(other.series, _this.series)&&const DeepCollectionEquality().equals(other.revision, _this.revision));
}


@override
int get hashCode {
  final _this = this as BookState;
  return Object.hash(runtimeType,_this.bookId,const DeepCollectionEquality().hash(_this.events),const DeepCollectionEquality().hash(_this.seen),const DeepCollectionEquality().hash(_this.shownMilestones),const DeepCollectionEquality().hash(_this.series),const DeepCollectionEquality().hash(_this.revision));
}

@override
String toString() {
  final _this = this as BookState;
  return 'BookState(bookId: ${_this.bookId}, events: ${_this.events}, seen: ${_this.seen}, shownMilestones: ${_this.shownMilestones}, series: ${_this.series}, revision: ${_this.revision})';
}


}

/// @nodoc
abstract mixin class $BookStateCopyWith<$Res>  {
  factory $BookStateCopyWith(BookState value, $Res Function(BookState) _then) = _$BookStateCopyWithImpl;
@useResult
$Res call({
 String bookId, List<JournalEvent> events, Map<String, SeenVerse> seen, Set<int> shownMilestones, Map<String, SeriesRecord> series, Map<String, RevisionItem> revision
});




}
/// @nodoc
class _$BookStateCopyWithImpl<$Res>
    implements $BookStateCopyWith<$Res> {
  _$BookStateCopyWithImpl(this._self, this._then);

  final BookState _self;
  final $Res Function(BookState) _then;

/// Create a copy of BookState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? bookId = null,Object? events = null,Object? seen = null,Object? shownMilestones = null,Object? series = null,Object? revision = null,}) {
  return _then(BookState(
bookId: null == bookId ? _self.bookId : bookId // ignore: cast_nullable_to_non_nullable
as String,events: null == events ? _self.events : events // ignore: cast_nullable_to_non_nullable
as List<JournalEvent>,seen: null == seen ? _self.seen : seen // ignore: cast_nullable_to_non_nullable
as Map<String, SeenVerse>,shownMilestones: null == shownMilestones ? _self.shownMilestones : shownMilestones // ignore: cast_nullable_to_non_nullable
as Set<int>,series: null == series ? _self.series : series // ignore: cast_nullable_to_non_nullable
as Map<String, SeriesRecord>,revision: null == revision ? _self.revision : revision // ignore: cast_nullable_to_non_nullable
as Map<String, RevisionItem>,
  ));
}

}


/// Adds pattern-matching-related methods to [BookState].
extension BookStatePatterns on BookState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BookState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BookState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BookState value)  $default,){
final _that = this;
switch (_that) {
case _BookState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BookState value)?  $default,){
final _that = this;
switch (_that) {
case _BookState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String bookId,  List<JournalEvent> events,  Map<String, SeenVerse> seen,  Set<int> shownMilestones,  Map<String, SeriesRecord> series,  Map<String, RevisionItem> revision)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BookState() when $default != null:
return $default(_that.bookId,_that.events,_that.seen,_that.shownMilestones,_that.series,_that.revision);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String bookId,  List<JournalEvent> events,  Map<String, SeenVerse> seen,  Set<int> shownMilestones,  Map<String, SeriesRecord> series,  Map<String, RevisionItem> revision)  $default,) {final _that = this;
switch (_that) {
case _BookState():
return $default(_that.bookId,_that.events,_that.seen,_that.shownMilestones,_that.series,_that.revision);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String bookId,  List<JournalEvent> events,  Map<String, SeenVerse> seen,  Set<int> shownMilestones,  Map<String, SeriesRecord> series,  Map<String, RevisionItem> revision)?  $default,) {final _that = this;
switch (_that) {
case _BookState() when $default != null:
return $default(_that.bookId,_that.events,_that.seen,_that.shownMilestones,_that.series,_that.revision);case _:
  return null;

}
}

}

/// @nodoc


class _BookState extends BookState {
  const _BookState({required this.bookId,  List<JournalEvent> events = const <JournalEvent>[],  Map<String, SeenVerse> seen = const <String, SeenVerse>{},  Set<int> shownMilestones = const <int>{},  Map<String, SeriesRecord> series = const <String, SeriesRecord>{},  Map<String, RevisionItem> revision = const <String, RevisionItem>{}}): _events = events,_seen = seen,_shownMilestones = shownMilestones,_series = series,_revision = revision,super._();
  

@override final  String bookId;
 final  List<JournalEvent> _events;
@override@JsonKey() List<JournalEvent> get events {
  if (_events is EqualUnmodifiableListView) return _events;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_events);
}

/// Les versets vus, avec la date et le niveau de la première réponse.
 final  Map<String, SeenVerse> _seen;
/// Les versets vus, avec la date et le niveau de la première réponse.
@override@JsonKey() Map<String, SeenVerse> get seen {
  if (_seen is EqualUnmodifiableMapView) return _seen;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_seen);
}

/// Les paliers déjà affichés (`MilestoneEvent`).
 final  Set<int> _shownMilestones;
/// Les paliers déjà affichés (`MilestoneEvent`).
@override@JsonKey() Set<int> get shownMilestones {
  if (_shownMilestones is EqualUnmodifiableSetView) return _shownMilestones;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_shownMilestones);
}

/// Les séries du livre, par identifiant (LUM-072).
 final  Map<String, SeriesRecord> _series;
/// Les séries du livre, par identifiant (LUM-072).
@override@JsonKey() Map<String, SeriesRecord> get series {
  if (_series is EqualUnmodifiableMapView) return _series;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_series);
}

/// La file de révision Leitner, par verset (LUM-073).
 final  Map<String, RevisionItem> _revision;
/// La file de révision Leitner, par verset (LUM-073).
@override@JsonKey() Map<String, RevisionItem> get revision {
  if (_revision is EqualUnmodifiableMapView) return _revision;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_revision);
}


/// Create a copy of BookState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BookStateCopyWith<_BookState> get copyWith => __$BookStateCopyWithImpl<_BookState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BookState&&(identical(other.bookId, bookId) || other.bookId == bookId)&&const DeepCollectionEquality().equals(other.events, _events)&&const DeepCollectionEquality().equals(other.seen, _seen)&&const DeepCollectionEquality().equals(other.shownMilestones, _shownMilestones)&&const DeepCollectionEquality().equals(other.series, _series)&&const DeepCollectionEquality().equals(other.revision, _revision));
}


@override
int get hashCode {
    return Object.hash(runtimeType,bookId,const DeepCollectionEquality().hash(_events),const DeepCollectionEquality().hash(_seen),const DeepCollectionEquality().hash(_shownMilestones),const DeepCollectionEquality().hash(_series),const DeepCollectionEquality().hash(_revision));
}

@override
String toString() {
    return 'BookState(bookId: $bookId, events: $events, seen: $seen, shownMilestones: $shownMilestones, series: $series, revision: $revision)';
}


}

/// @nodoc
abstract mixin class _$BookStateCopyWith<$Res> implements $BookStateCopyWith<$Res> {
  factory _$BookStateCopyWith(_BookState value, $Res Function(_BookState) _then) = __$BookStateCopyWithImpl;
@override @useResult
$Res call({
 String bookId, List<JournalEvent> events, Map<String, SeenVerse> seen, Set<int> shownMilestones, Map<String, SeriesRecord> series, Map<String, RevisionItem> revision
});




}
/// @nodoc
class __$BookStateCopyWithImpl<$Res>
    implements _$BookStateCopyWith<$Res> {
  __$BookStateCopyWithImpl(this._self, this._then);

  final _BookState _self;
  final $Res Function(_BookState) _then;

/// Create a copy of BookState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? bookId = null,Object? events = null,Object? seen = null,Object? shownMilestones = null,Object? series = null,Object? revision = null,}) {
  return _then(_BookState(
bookId: null == bookId ? _self.bookId : bookId // ignore: cast_nullable_to_non_nullable
as String,events: null == events ? _self._events : events // ignore: cast_nullable_to_non_nullable
as List<JournalEvent>,seen: null == seen ? _self._seen : seen // ignore: cast_nullable_to_non_nullable
as Map<String, SeenVerse>,shownMilestones: null == shownMilestones ? _self._shownMilestones : shownMilestones // ignore: cast_nullable_to_non_nullable
as Set<int>,series: null == series ? _self._series : series // ignore: cast_nullable_to_non_nullable
as Map<String, SeriesRecord>,revision: null == revision ? _self._revision : revision // ignore: cast_nullable_to_non_nullable
as Map<String, RevisionItem>,
  ));
}


}

/// @nodoc
mixin _$SeriesRecord {

 String get seriesId; SeriesKind get kind; int get level; int get index;/// Le nombre de questions, donné par l'événement `started` ; `null` si
/// le journal ne le contient pas (la série ne peut alors pas être
/// validée).
 int? get questionCount;/// `started` tant que la série n'est ni terminée ni abandonnée.
 SeriesEventType get outcome;/// Juste ou faux, par empreinte de question : la première réponse à une
/// question compte, les suivantes sont ignorées.
 Map<String, bool> get answers;
/// Create a copy of SeriesRecord
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SeriesRecordCopyWith<SeriesRecord> get copyWith => _$SeriesRecordCopyWithImpl<SeriesRecord>(this as SeriesRecord, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SeriesRecord;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SeriesRecord&&(identical(other.seriesId, _this.seriesId) || other.seriesId == _this.seriesId)&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.level, _this.level) || other.level == _this.level)&&(identical(other.index, _this.index) || other.index == _this.index)&&(identical(other.questionCount, _this.questionCount) || other.questionCount == _this.questionCount)&&(identical(other.outcome, _this.outcome) || other.outcome == _this.outcome)&&const DeepCollectionEquality().equals(other.answers, _this.answers));
}


@override
int get hashCode {
  final _this = this as SeriesRecord;
  return Object.hash(runtimeType,_this.seriesId,_this.kind,_this.level,_this.index,_this.questionCount,_this.outcome,const DeepCollectionEquality().hash(_this.answers));
}

@override
String toString() {
  final _this = this as SeriesRecord;
  return 'SeriesRecord(seriesId: ${_this.seriesId}, kind: ${_this.kind}, level: ${_this.level}, index: ${_this.index}, questionCount: ${_this.questionCount}, outcome: ${_this.outcome}, answers: ${_this.answers})';
}


}

/// @nodoc
abstract mixin class $SeriesRecordCopyWith<$Res>  {
  factory $SeriesRecordCopyWith(SeriesRecord value, $Res Function(SeriesRecord) _then) = _$SeriesRecordCopyWithImpl;
@useResult
$Res call({
 String seriesId, SeriesKind kind, int level, int index, int? questionCount, SeriesEventType outcome, Map<String, bool> answers
});




}
/// @nodoc
class _$SeriesRecordCopyWithImpl<$Res>
    implements $SeriesRecordCopyWith<$Res> {
  _$SeriesRecordCopyWithImpl(this._self, this._then);

  final SeriesRecord _self;
  final $Res Function(SeriesRecord) _then;

/// Create a copy of SeriesRecord
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? seriesId = null,Object? kind = null,Object? level = null,Object? index = null,Object? questionCount = freezed,Object? outcome = null,Object? answers = null,}) {
  return _then(SeriesRecord(
seriesId: null == seriesId ? _self.seriesId : seriesId // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as SeriesKind,level: null == level ? _self.level : level // ignore: cast_nullable_to_non_nullable
as int,index: null == index ? _self.index : index // ignore: cast_nullable_to_non_nullable
as int,questionCount: freezed == questionCount ? _self.questionCount : questionCount // ignore: cast_nullable_to_non_nullable
as int?,outcome: null == outcome ? _self.outcome : outcome // ignore: cast_nullable_to_non_nullable
as SeriesEventType,answers: null == answers ? _self.answers : answers // ignore: cast_nullable_to_non_nullable
as Map<String, bool>,
  ));
}

}


/// Adds pattern-matching-related methods to [SeriesRecord].
extension SeriesRecordPatterns on SeriesRecord {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SeriesRecord value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SeriesRecord() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SeriesRecord value)  $default,){
final _that = this;
switch (_that) {
case _SeriesRecord():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SeriesRecord value)?  $default,){
final _that = this;
switch (_that) {
case _SeriesRecord() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String seriesId,  SeriesKind kind,  int level,  int index,  int? questionCount,  SeriesEventType outcome,  Map<String, bool> answers)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SeriesRecord() when $default != null:
return $default(_that.seriesId,_that.kind,_that.level,_that.index,_that.questionCount,_that.outcome,_that.answers);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String seriesId,  SeriesKind kind,  int level,  int index,  int? questionCount,  SeriesEventType outcome,  Map<String, bool> answers)  $default,) {final _that = this;
switch (_that) {
case _SeriesRecord():
return $default(_that.seriesId,_that.kind,_that.level,_that.index,_that.questionCount,_that.outcome,_that.answers);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String seriesId,  SeriesKind kind,  int level,  int index,  int? questionCount,  SeriesEventType outcome,  Map<String, bool> answers)?  $default,) {final _that = this;
switch (_that) {
case _SeriesRecord() when $default != null:
return $default(_that.seriesId,_that.kind,_that.level,_that.index,_that.questionCount,_that.outcome,_that.answers);case _:
  return null;

}
}

}

/// @nodoc


class _SeriesRecord extends SeriesRecord {
  const _SeriesRecord({required this.seriesId, required this.kind, required this.level, required this.index, this.questionCount, this.outcome = SeriesEventType.started,  Map<String, bool> answers = const <String, bool>{}}): _answers = answers,super._();
  

@override final  String seriesId;
@override final  SeriesKind kind;
@override final  int level;
@override final  int index;
/// Le nombre de questions, donné par l'événement `started` ; `null` si
/// le journal ne le contient pas (la série ne peut alors pas être
/// validée).
@override final  int? questionCount;
/// `started` tant que la série n'est ni terminée ni abandonnée.
@override@JsonKey() final  SeriesEventType outcome;
/// Juste ou faux, par empreinte de question : la première réponse à une
/// question compte, les suivantes sont ignorées.
 final  Map<String, bool> _answers;
/// Juste ou faux, par empreinte de question : la première réponse à une
/// question compte, les suivantes sont ignorées.
@override@JsonKey() Map<String, bool> get answers {
  if (_answers is EqualUnmodifiableMapView) return _answers;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_answers);
}


/// Create a copy of SeriesRecord
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SeriesRecordCopyWith<_SeriesRecord> get copyWith => __$SeriesRecordCopyWithImpl<_SeriesRecord>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SeriesRecord&&(identical(other.seriesId, seriesId) || other.seriesId == seriesId)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.level, level) || other.level == level)&&(identical(other.index, index) || other.index == index)&&(identical(other.questionCount, questionCount) || other.questionCount == questionCount)&&(identical(other.outcome, outcome) || other.outcome == outcome)&&const DeepCollectionEquality().equals(other.answers, _answers));
}


@override
int get hashCode {
    return Object.hash(runtimeType,seriesId,kind,level,index,questionCount,outcome,const DeepCollectionEquality().hash(_answers));
}

@override
String toString() {
    return 'SeriesRecord(seriesId: $seriesId, kind: $kind, level: $level, index: $index, questionCount: $questionCount, outcome: $outcome, answers: $answers)';
}


}

/// @nodoc
abstract mixin class _$SeriesRecordCopyWith<$Res> implements $SeriesRecordCopyWith<$Res> {
  factory _$SeriesRecordCopyWith(_SeriesRecord value, $Res Function(_SeriesRecord) _then) = __$SeriesRecordCopyWithImpl;
@override @useResult
$Res call({
 String seriesId, SeriesKind kind, int level, int index, int? questionCount, SeriesEventType outcome, Map<String, bool> answers
});




}
/// @nodoc
class __$SeriesRecordCopyWithImpl<$Res>
    implements _$SeriesRecordCopyWith<$Res> {
  __$SeriesRecordCopyWithImpl(this._self, this._then);

  final _SeriesRecord _self;
  final $Res Function(_SeriesRecord) _then;

/// Create a copy of SeriesRecord
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? seriesId = null,Object? kind = null,Object? level = null,Object? index = null,Object? questionCount = freezed,Object? outcome = null,Object? answers = null,}) {
  return _then(_SeriesRecord(
seriesId: null == seriesId ? _self.seriesId : seriesId // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as SeriesKind,level: null == level ? _self.level : level // ignore: cast_nullable_to_non_nullable
as int,index: null == index ? _self.index : index // ignore: cast_nullable_to_non_nullable
as int,questionCount: freezed == questionCount ? _self.questionCount : questionCount // ignore: cast_nullable_to_non_nullable
as int?,outcome: null == outcome ? _self.outcome : outcome // ignore: cast_nullable_to_non_nullable
as SeriesEventType,answers: null == answers ? _self._answers : answers // ignore: cast_nullable_to_non_nullable
as Map<String, bool>,
  ));
}


}

/// @nodoc
mixin _$UserState {

 Map<String, BookState> get books;
/// Create a copy of UserState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UserStateCopyWith<UserState> get copyWith => _$UserStateCopyWithImpl<UserState>(this as UserState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as UserState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UserState&&const DeepCollectionEquality().equals(other.books, _this.books));
}


@override
int get hashCode {
  final _this = this as UserState;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.books));
}

@override
String toString() {
  final _this = this as UserState;
  return 'UserState(books: ${_this.books})';
}


}

/// @nodoc
abstract mixin class $UserStateCopyWith<$Res>  {
  factory $UserStateCopyWith(UserState value, $Res Function(UserState) _then) = _$UserStateCopyWithImpl;
@useResult
$Res call({
 Map<String, BookState> books
});




}
/// @nodoc
class _$UserStateCopyWithImpl<$Res>
    implements $UserStateCopyWith<$Res> {
  _$UserStateCopyWithImpl(this._self, this._then);

  final UserState _self;
  final $Res Function(UserState) _then;

/// Create a copy of UserState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? books = null,}) {
  return _then(UserState(
books: null == books ? _self.books : books // ignore: cast_nullable_to_non_nullable
as Map<String, BookState>,
  ));
}

}


/// Adds pattern-matching-related methods to [UserState].
extension UserStatePatterns on UserState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _UserState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _UserState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _UserState value)  $default,){
final _that = this;
switch (_that) {
case _UserState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _UserState value)?  $default,){
final _that = this;
switch (_that) {
case _UserState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Map<String, BookState> books)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _UserState() when $default != null:
return $default(_that.books);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Map<String, BookState> books)  $default,) {final _that = this;
switch (_that) {
case _UserState():
return $default(_that.books);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Map<String, BookState> books)?  $default,) {final _that = this;
switch (_that) {
case _UserState() when $default != null:
return $default(_that.books);case _:
  return null;

}
}

}

/// @nodoc


class _UserState extends UserState {
  const _UserState({ Map<String, BookState> books = const <String, BookState>{}}): _books = books,super._();
  

 final  Map<String, BookState> _books;
@override@JsonKey() Map<String, BookState> get books {
  if (_books is EqualUnmodifiableMapView) return _books;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_books);
}


/// Create a copy of UserState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UserStateCopyWith<_UserState> get copyWith => __$UserStateCopyWithImpl<_UserState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _UserState&&const DeepCollectionEquality().equals(other.books, _books));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_books));
}

@override
String toString() {
    return 'UserState(books: $books)';
}


}

/// @nodoc
abstract mixin class _$UserStateCopyWith<$Res> implements $UserStateCopyWith<$Res> {
  factory _$UserStateCopyWith(_UserState value, $Res Function(_UserState) _then) = __$UserStateCopyWithImpl;
@override @useResult
$Res call({
 Map<String, BookState> books
});




}
/// @nodoc
class __$UserStateCopyWithImpl<$Res>
    implements _$UserStateCopyWith<$Res> {
  __$UserStateCopyWithImpl(this._self, this._then);

  final _UserState _self;
  final $Res Function(_UserState) _then;

/// Create a copy of UserState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? books = null,}) {
  return _then(_UserState(
books: null == books ? _self._books : books // ignore: cast_nullable_to_non_nullable
as Map<String, BookState>,
  ));
}


}

// dart format on
