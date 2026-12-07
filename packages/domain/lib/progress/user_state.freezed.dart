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
 Set<int> get shownMilestones;
/// Create a copy of BookState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BookStateCopyWith<BookState> get copyWith => _$BookStateCopyWithImpl<BookState>(this as BookState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as BookState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BookState&&(identical(other.bookId, _this.bookId) || other.bookId == _this.bookId)&&const DeepCollectionEquality().equals(other.events, _this.events)&&const DeepCollectionEquality().equals(other.seen, _this.seen)&&const DeepCollectionEquality().equals(other.shownMilestones, _this.shownMilestones));
}


@override
int get hashCode {
  final _this = this as BookState;
  return Object.hash(runtimeType,_this.bookId,const DeepCollectionEquality().hash(_this.events),const DeepCollectionEquality().hash(_this.seen),const DeepCollectionEquality().hash(_this.shownMilestones));
}

@override
String toString() {
  final _this = this as BookState;
  return 'BookState(bookId: ${_this.bookId}, events: ${_this.events}, seen: ${_this.seen}, shownMilestones: ${_this.shownMilestones})';
}


}

/// @nodoc
abstract mixin class $BookStateCopyWith<$Res>  {
  factory $BookStateCopyWith(BookState value, $Res Function(BookState) _then) = _$BookStateCopyWithImpl;
@useResult
$Res call({
 String bookId, List<JournalEvent> events, Map<String, SeenVerse> seen, Set<int> shownMilestones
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
@pragma('vm:prefer-inline') @override $Res call({Object? bookId = null,Object? events = null,Object? seen = null,Object? shownMilestones = null,}) {
  return _then(BookState(
bookId: null == bookId ? _self.bookId : bookId // ignore: cast_nullable_to_non_nullable
as String,events: null == events ? _self.events : events // ignore: cast_nullable_to_non_nullable
as List<JournalEvent>,seen: null == seen ? _self.seen : seen // ignore: cast_nullable_to_non_nullable
as Map<String, SeenVerse>,shownMilestones: null == shownMilestones ? _self.shownMilestones : shownMilestones // ignore: cast_nullable_to_non_nullable
as Set<int>,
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String bookId,  List<JournalEvent> events,  Map<String, SeenVerse> seen,  Set<int> shownMilestones)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BookState() when $default != null:
return $default(_that.bookId,_that.events,_that.seen,_that.shownMilestones);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String bookId,  List<JournalEvent> events,  Map<String, SeenVerse> seen,  Set<int> shownMilestones)  $default,) {final _that = this;
switch (_that) {
case _BookState():
return $default(_that.bookId,_that.events,_that.seen,_that.shownMilestones);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String bookId,  List<JournalEvent> events,  Map<String, SeenVerse> seen,  Set<int> shownMilestones)?  $default,) {final _that = this;
switch (_that) {
case _BookState() when $default != null:
return $default(_that.bookId,_that.events,_that.seen,_that.shownMilestones);case _:
  return null;

}
}

}

/// @nodoc


class _BookState extends BookState {
  const _BookState({required this.bookId,  List<JournalEvent> events = const <JournalEvent>[],  Map<String, SeenVerse> seen = const <String, SeenVerse>{},  Set<int> shownMilestones = const <int>{}}): _events = events,_seen = seen,_shownMilestones = shownMilestones,super._();
  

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


/// Create a copy of BookState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BookStateCopyWith<_BookState> get copyWith => __$BookStateCopyWithImpl<_BookState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BookState&&(identical(other.bookId, bookId) || other.bookId == bookId)&&const DeepCollectionEquality().equals(other.events, _events)&&const DeepCollectionEquality().equals(other.seen, _seen)&&const DeepCollectionEquality().equals(other.shownMilestones, _shownMilestones));
}


@override
int get hashCode {
    return Object.hash(runtimeType,bookId,const DeepCollectionEquality().hash(_events),const DeepCollectionEquality().hash(_seen),const DeepCollectionEquality().hash(_shownMilestones));
}

@override
String toString() {
    return 'BookState(bookId: $bookId, events: $events, seen: $seen, shownMilestones: $shownMilestones)';
}


}

/// @nodoc
abstract mixin class _$BookStateCopyWith<$Res> implements $BookStateCopyWith<$Res> {
  factory _$BookStateCopyWith(_BookState value, $Res Function(_BookState) _then) = __$BookStateCopyWithImpl;
@override @useResult
$Res call({
 String bookId, List<JournalEvent> events, Map<String, SeenVerse> seen, Set<int> shownMilestones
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
@override @pragma('vm:prefer-inline') $Res call({Object? bookId = null,Object? events = null,Object? seen = null,Object? shownMilestones = null,}) {
  return _then(_BookState(
bookId: null == bookId ? _self.bookId : bookId // ignore: cast_nullable_to_non_nullable
as String,events: null == events ? _self._events : events // ignore: cast_nullable_to_non_nullable
as List<JournalEvent>,seen: null == seen ? _self._seen : seen // ignore: cast_nullable_to_non_nullable
as Map<String, SeenVerse>,shownMilestones: null == shownMilestones ? _self._shownMilestones : shownMilestones // ignore: cast_nullable_to_non_nullable
as Set<int>,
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
