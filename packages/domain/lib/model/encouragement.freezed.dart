// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'encouragement.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$EncouragementContext {

 EncouragementTrigger get trigger;/// Identifiant de l'événement : la sélection en dépend, de façon
/// déterministe (ENC-05).
 String get eventId;/// Pour `{livre.nomCourt}`, `{livre.formeNominale}` et
/// `{livre.formeGenitive}`.
 Book? get book;/// Pour `{categorie}`.
 String? get categoryName;/// Pour `{score}` et `{total}`.
 int? get score; int? get total;/// Pour `{niveau}` et `{serie}`.
 int? get level; int? get seriesIndex;/// Pour `{pourcentage}`.
 int? get percentage;/// Le palier franchi, pour `coverageMilestone`.
 int? get milestone;/// Pour `{revisionsDues}`.
 int? get revisionsDue;/// Jours d'absence, pour `returnAfterAbsence`.
 int? get absenceDays;
/// Create a copy of EncouragementContext
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EncouragementContextCopyWith<EncouragementContext> get copyWith => _$EncouragementContextCopyWithImpl<EncouragementContext>(this as EncouragementContext, _$identity);

  /// Serializes this EncouragementContext to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as EncouragementContext;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EncouragementContext&&(identical(other.trigger, _this.trigger) || other.trigger == _this.trigger)&&(identical(other.eventId, _this.eventId) || other.eventId == _this.eventId)&&(identical(other.book, _this.book) || other.book == _this.book)&&(identical(other.categoryName, _this.categoryName) || other.categoryName == _this.categoryName)&&(identical(other.score, _this.score) || other.score == _this.score)&&(identical(other.total, _this.total) || other.total == _this.total)&&(identical(other.level, _this.level) || other.level == _this.level)&&(identical(other.seriesIndex, _this.seriesIndex) || other.seriesIndex == _this.seriesIndex)&&(identical(other.percentage, _this.percentage) || other.percentage == _this.percentage)&&(identical(other.milestone, _this.milestone) || other.milestone == _this.milestone)&&(identical(other.revisionsDue, _this.revisionsDue) || other.revisionsDue == _this.revisionsDue)&&(identical(other.absenceDays, _this.absenceDays) || other.absenceDays == _this.absenceDays));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as EncouragementContext;
  return Object.hash(runtimeType,_this.trigger,_this.eventId,_this.book,_this.categoryName,_this.score,_this.total,_this.level,_this.seriesIndex,_this.percentage,_this.milestone,_this.revisionsDue,_this.absenceDays);
}

@override
String toString() {
  final _this = this as EncouragementContext;
  return 'EncouragementContext(trigger: ${_this.trigger}, eventId: ${_this.eventId}, book: ${_this.book}, categoryName: ${_this.categoryName}, score: ${_this.score}, total: ${_this.total}, level: ${_this.level}, seriesIndex: ${_this.seriesIndex}, percentage: ${_this.percentage}, milestone: ${_this.milestone}, revisionsDue: ${_this.revisionsDue}, absenceDays: ${_this.absenceDays})';
}


}

/// @nodoc
abstract mixin class $EncouragementContextCopyWith<$Res>  {
  factory $EncouragementContextCopyWith(EncouragementContext value, $Res Function(EncouragementContext) _then) = _$EncouragementContextCopyWithImpl;
@useResult
$Res call({
 EncouragementTrigger trigger, String eventId, Book? book, String? categoryName, int? score, int? total, int? level, int? seriesIndex, int? percentage, int? milestone, int? revisionsDue, int? absenceDays
});


$BookCopyWith<$Res>? get book;

}
/// @nodoc
class _$EncouragementContextCopyWithImpl<$Res>
    implements $EncouragementContextCopyWith<$Res> {
  _$EncouragementContextCopyWithImpl(this._self, this._then);

  final EncouragementContext _self;
  final $Res Function(EncouragementContext) _then;

/// Create a copy of EncouragementContext
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? trigger = null,Object? eventId = null,Object? book = freezed,Object? categoryName = freezed,Object? score = freezed,Object? total = freezed,Object? level = freezed,Object? seriesIndex = freezed,Object? percentage = freezed,Object? milestone = freezed,Object? revisionsDue = freezed,Object? absenceDays = freezed,}) {
  return _then(EncouragementContext(
trigger: null == trigger ? _self.trigger : trigger // ignore: cast_nullable_to_non_nullable
as EncouragementTrigger,eventId: null == eventId ? _self.eventId : eventId // ignore: cast_nullable_to_non_nullable
as String,book: freezed == book ? _self.book : book // ignore: cast_nullable_to_non_nullable
as Book?,categoryName: freezed == categoryName ? _self.categoryName : categoryName // ignore: cast_nullable_to_non_nullable
as String?,score: freezed == score ? _self.score : score // ignore: cast_nullable_to_non_nullable
as int?,total: freezed == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int?,level: freezed == level ? _self.level : level // ignore: cast_nullable_to_non_nullable
as int?,seriesIndex: freezed == seriesIndex ? _self.seriesIndex : seriesIndex // ignore: cast_nullable_to_non_nullable
as int?,percentage: freezed == percentage ? _self.percentage : percentage // ignore: cast_nullable_to_non_nullable
as int?,milestone: freezed == milestone ? _self.milestone : milestone // ignore: cast_nullable_to_non_nullable
as int?,revisionsDue: freezed == revisionsDue ? _self.revisionsDue : revisionsDue // ignore: cast_nullable_to_non_nullable
as int?,absenceDays: freezed == absenceDays ? _self.absenceDays : absenceDays // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}
/// Create a copy of EncouragementContext
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BookCopyWith<$Res>? get book {
    if (_self.book == null) {
    return null;
  }

  return $BookCopyWith<$Res>(_self.book!, (value) {
    return _then(_self.copyWith(book: value));
  });
}
}


/// Adds pattern-matching-related methods to [EncouragementContext].
extension EncouragementContextPatterns on EncouragementContext {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _EncouragementContext value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _EncouragementContext() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _EncouragementContext value)  $default,){
final _that = this;
switch (_that) {
case _EncouragementContext():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _EncouragementContext value)?  $default,){
final _that = this;
switch (_that) {
case _EncouragementContext() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( EncouragementTrigger trigger,  String eventId,  Book? book,  String? categoryName,  int? score,  int? total,  int? level,  int? seriesIndex,  int? percentage,  int? milestone,  int? revisionsDue,  int? absenceDays)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _EncouragementContext() when $default != null:
return $default(_that.trigger,_that.eventId,_that.book,_that.categoryName,_that.score,_that.total,_that.level,_that.seriesIndex,_that.percentage,_that.milestone,_that.revisionsDue,_that.absenceDays);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( EncouragementTrigger trigger,  String eventId,  Book? book,  String? categoryName,  int? score,  int? total,  int? level,  int? seriesIndex,  int? percentage,  int? milestone,  int? revisionsDue,  int? absenceDays)  $default,) {final _that = this;
switch (_that) {
case _EncouragementContext():
return $default(_that.trigger,_that.eventId,_that.book,_that.categoryName,_that.score,_that.total,_that.level,_that.seriesIndex,_that.percentage,_that.milestone,_that.revisionsDue,_that.absenceDays);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( EncouragementTrigger trigger,  String eventId,  Book? book,  String? categoryName,  int? score,  int? total,  int? level,  int? seriesIndex,  int? percentage,  int? milestone,  int? revisionsDue,  int? absenceDays)?  $default,) {final _that = this;
switch (_that) {
case _EncouragementContext() when $default != null:
return $default(_that.trigger,_that.eventId,_that.book,_that.categoryName,_that.score,_that.total,_that.level,_that.seriesIndex,_that.percentage,_that.milestone,_that.revisionsDue,_that.absenceDays);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _EncouragementContext implements EncouragementContext {
  const _EncouragementContext({required this.trigger, required this.eventId, this.book, this.categoryName, this.score, this.total, this.level, this.seriesIndex, this.percentage, this.milestone, this.revisionsDue, this.absenceDays});
  factory _EncouragementContext.fromJson(Map<String, dynamic> json) => _$EncouragementContextFromJson(json);

@override final  EncouragementTrigger trigger;
/// Identifiant de l'événement : la sélection en dépend, de façon
/// déterministe (ENC-05).
@override final  String eventId;
/// Pour `{livre.nomCourt}`, `{livre.formeNominale}` et
/// `{livre.formeGenitive}`.
@override final  Book? book;
/// Pour `{categorie}`.
@override final  String? categoryName;
/// Pour `{score}` et `{total}`.
@override final  int? score;
@override final  int? total;
/// Pour `{niveau}` et `{serie}`.
@override final  int? level;
@override final  int? seriesIndex;
/// Pour `{pourcentage}`.
@override final  int? percentage;
/// Le palier franchi, pour `coverageMilestone`.
@override final  int? milestone;
/// Pour `{revisionsDues}`.
@override final  int? revisionsDue;
/// Jours d'absence, pour `returnAfterAbsence`.
@override final  int? absenceDays;

/// Create a copy of EncouragementContext
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$EncouragementContextCopyWith<_EncouragementContext> get copyWith => __$EncouragementContextCopyWithImpl<_EncouragementContext>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$EncouragementContextToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _EncouragementContext&&(identical(other.trigger, trigger) || other.trigger == trigger)&&(identical(other.eventId, eventId) || other.eventId == eventId)&&(identical(other.book, book) || other.book == book)&&(identical(other.categoryName, categoryName) || other.categoryName == categoryName)&&(identical(other.score, score) || other.score == score)&&(identical(other.total, total) || other.total == total)&&(identical(other.level, level) || other.level == level)&&(identical(other.seriesIndex, seriesIndex) || other.seriesIndex == seriesIndex)&&(identical(other.percentage, percentage) || other.percentage == percentage)&&(identical(other.milestone, milestone) || other.milestone == milestone)&&(identical(other.revisionsDue, revisionsDue) || other.revisionsDue == revisionsDue)&&(identical(other.absenceDays, absenceDays) || other.absenceDays == absenceDays));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,trigger,eventId,book,categoryName,score,total,level,seriesIndex,percentage,milestone,revisionsDue,absenceDays);
}

@override
String toString() {
    return 'EncouragementContext(trigger: $trigger, eventId: $eventId, book: $book, categoryName: $categoryName, score: $score, total: $total, level: $level, seriesIndex: $seriesIndex, percentage: $percentage, milestone: $milestone, revisionsDue: $revisionsDue, absenceDays: $absenceDays)';
}


}

/// @nodoc
abstract mixin class _$EncouragementContextCopyWith<$Res> implements $EncouragementContextCopyWith<$Res> {
  factory _$EncouragementContextCopyWith(_EncouragementContext value, $Res Function(_EncouragementContext) _then) = __$EncouragementContextCopyWithImpl;
@override @useResult
$Res call({
 EncouragementTrigger trigger, String eventId, Book? book, String? categoryName, int? score, int? total, int? level, int? seriesIndex, int? percentage, int? milestone, int? revisionsDue, int? absenceDays
});


@override $BookCopyWith<$Res>? get book;

}
/// @nodoc
class __$EncouragementContextCopyWithImpl<$Res>
    implements _$EncouragementContextCopyWith<$Res> {
  __$EncouragementContextCopyWithImpl(this._self, this._then);

  final _EncouragementContext _self;
  final $Res Function(_EncouragementContext) _then;

/// Create a copy of EncouragementContext
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? trigger = null,Object? eventId = null,Object? book = freezed,Object? categoryName = freezed,Object? score = freezed,Object? total = freezed,Object? level = freezed,Object? seriesIndex = freezed,Object? percentage = freezed,Object? milestone = freezed,Object? revisionsDue = freezed,Object? absenceDays = freezed,}) {
  return _then(_EncouragementContext(
trigger: null == trigger ? _self.trigger : trigger // ignore: cast_nullable_to_non_nullable
as EncouragementTrigger,eventId: null == eventId ? _self.eventId : eventId // ignore: cast_nullable_to_non_nullable
as String,book: freezed == book ? _self.book : book // ignore: cast_nullable_to_non_nullable
as Book?,categoryName: freezed == categoryName ? _self.categoryName : categoryName // ignore: cast_nullable_to_non_nullable
as String?,score: freezed == score ? _self.score : score // ignore: cast_nullable_to_non_nullable
as int?,total: freezed == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int?,level: freezed == level ? _self.level : level // ignore: cast_nullable_to_non_nullable
as int?,seriesIndex: freezed == seriesIndex ? _self.seriesIndex : seriesIndex // ignore: cast_nullable_to_non_nullable
as int?,percentage: freezed == percentage ? _self.percentage : percentage // ignore: cast_nullable_to_non_nullable
as int?,milestone: freezed == milestone ? _self.milestone : milestone // ignore: cast_nullable_to_non_nullable
as int?,revisionsDue: freezed == revisionsDue ? _self.revisionsDue : revisionsDue // ignore: cast_nullable_to_non_nullable
as int?,absenceDays: freezed == absenceDays ? _self.absenceDays : absenceDays // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

/// Create a copy of EncouragementContext
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BookCopyWith<$Res>? get book {
    if (_self.book == null) {
    return null;
  }

  return $BookCopyWith<$Res>(_self.book!, (value) {
    return _then(_self.copyWith(book: value));
  });
}
}


/// @nodoc
mixin _$Encouragement {

 String get messageId; EncouragementTrigger get trigger; String get text;
/// Create a copy of Encouragement
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EncouragementCopyWith<Encouragement> get copyWith => _$EncouragementCopyWithImpl<Encouragement>(this as Encouragement, _$identity);

  /// Serializes this Encouragement to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Encouragement;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Encouragement&&(identical(other.messageId, _this.messageId) || other.messageId == _this.messageId)&&(identical(other.trigger, _this.trigger) || other.trigger == _this.trigger)&&(identical(other.text, _this.text) || other.text == _this.text));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Encouragement;
  return Object.hash(runtimeType,_this.messageId,_this.trigger,_this.text);
}

@override
String toString() {
  final _this = this as Encouragement;
  return 'Encouragement(messageId: ${_this.messageId}, trigger: ${_this.trigger}, text: ${_this.text})';
}


}

/// @nodoc
abstract mixin class $EncouragementCopyWith<$Res>  {
  factory $EncouragementCopyWith(Encouragement value, $Res Function(Encouragement) _then) = _$EncouragementCopyWithImpl;
@useResult
$Res call({
 String messageId, EncouragementTrigger trigger, String text
});




}
/// @nodoc
class _$EncouragementCopyWithImpl<$Res>
    implements $EncouragementCopyWith<$Res> {
  _$EncouragementCopyWithImpl(this._self, this._then);

  final Encouragement _self;
  final $Res Function(Encouragement) _then;

/// Create a copy of Encouragement
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? messageId = null,Object? trigger = null,Object? text = null,}) {
  return _then(Encouragement(
messageId: null == messageId ? _self.messageId : messageId // ignore: cast_nullable_to_non_nullable
as String,trigger: null == trigger ? _self.trigger : trigger // ignore: cast_nullable_to_non_nullable
as EncouragementTrigger,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [Encouragement].
extension EncouragementPatterns on Encouragement {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Encouragement value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Encouragement() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Encouragement value)  $default,){
final _that = this;
switch (_that) {
case _Encouragement():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Encouragement value)?  $default,){
final _that = this;
switch (_that) {
case _Encouragement() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String messageId,  EncouragementTrigger trigger,  String text)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Encouragement() when $default != null:
return $default(_that.messageId,_that.trigger,_that.text);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String messageId,  EncouragementTrigger trigger,  String text)  $default,) {final _that = this;
switch (_that) {
case _Encouragement():
return $default(_that.messageId,_that.trigger,_that.text);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String messageId,  EncouragementTrigger trigger,  String text)?  $default,) {final _that = this;
switch (_that) {
case _Encouragement() when $default != null:
return $default(_that.messageId,_that.trigger,_that.text);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Encouragement implements Encouragement {
  const _Encouragement({required this.messageId, required this.trigger, required this.text});
  factory _Encouragement.fromJson(Map<String, dynamic> json) => _$EncouragementFromJson(json);

@override final  String messageId;
@override final  EncouragementTrigger trigger;
@override final  String text;

/// Create a copy of Encouragement
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$EncouragementCopyWith<_Encouragement> get copyWith => __$EncouragementCopyWithImpl<_Encouragement>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$EncouragementToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Encouragement&&(identical(other.messageId, messageId) || other.messageId == messageId)&&(identical(other.trigger, trigger) || other.trigger == trigger)&&(identical(other.text, text) || other.text == text));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,messageId,trigger,text);
}

@override
String toString() {
    return 'Encouragement(messageId: $messageId, trigger: $trigger, text: $text)';
}


}

/// @nodoc
abstract mixin class _$EncouragementCopyWith<$Res> implements $EncouragementCopyWith<$Res> {
  factory _$EncouragementCopyWith(_Encouragement value, $Res Function(_Encouragement) _then) = __$EncouragementCopyWithImpl;
@override @useResult
$Res call({
 String messageId, EncouragementTrigger trigger, String text
});




}
/// @nodoc
class __$EncouragementCopyWithImpl<$Res>
    implements _$EncouragementCopyWith<$Res> {
  __$EncouragementCopyWithImpl(this._self, this._then);

  final _Encouragement _self;
  final $Res Function(_Encouragement) _then;

/// Create a copy of Encouragement
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? messageId = null,Object? trigger = null,Object? text = null,}) {
  return _then(_Encouragement(
messageId: null == messageId ? _self.messageId : messageId // ignore: cast_nullable_to_non_nullable
as String,trigger: null == trigger ? _self.trigger : trigger // ignore: cast_nullable_to_non_nullable
as EncouragementTrigger,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
