// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'bank.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$EncouragementConditions {

/// Part minimale de bonnes réponses, de 0 à 1 (`score / total`).
 double? get scoreMin;/// Part maximale de bonnes réponses, de 0 à 1.
 double? get scoreMax;/// Nom de la catégorie du livre, par exemple « Évangiles ».
 String? get category; int? get levelMin; int? get levelMax;/// Palier de couverture : 10, 25, 50, 75 ou 100.
 int? get milestone;/// Nombre minimal de révisions dues, par exemple 2 pour accorder un
/// pluriel (guide éditorial, section 3).
 int? get revisionsMin;
/// Create a copy of EncouragementConditions
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EncouragementConditionsCopyWith<EncouragementConditions> get copyWith => _$EncouragementConditionsCopyWithImpl<EncouragementConditions>(this as EncouragementConditions, _$identity);

  /// Serializes this EncouragementConditions to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as EncouragementConditions;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EncouragementConditions&&(identical(other.scoreMin, _this.scoreMin) || other.scoreMin == _this.scoreMin)&&(identical(other.scoreMax, _this.scoreMax) || other.scoreMax == _this.scoreMax)&&(identical(other.category, _this.category) || other.category == _this.category)&&(identical(other.levelMin, _this.levelMin) || other.levelMin == _this.levelMin)&&(identical(other.levelMax, _this.levelMax) || other.levelMax == _this.levelMax)&&(identical(other.milestone, _this.milestone) || other.milestone == _this.milestone)&&(identical(other.revisionsMin, _this.revisionsMin) || other.revisionsMin == _this.revisionsMin));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as EncouragementConditions;
  return Object.hash(runtimeType,_this.scoreMin,_this.scoreMax,_this.category,_this.levelMin,_this.levelMax,_this.milestone,_this.revisionsMin);
}

@override
String toString() {
  final _this = this as EncouragementConditions;
  return 'EncouragementConditions(scoreMin: ${_this.scoreMin}, scoreMax: ${_this.scoreMax}, category: ${_this.category}, levelMin: ${_this.levelMin}, levelMax: ${_this.levelMax}, milestone: ${_this.milestone}, revisionsMin: ${_this.revisionsMin})';
}


}

/// @nodoc
abstract mixin class $EncouragementConditionsCopyWith<$Res>  {
  factory $EncouragementConditionsCopyWith(EncouragementConditions value, $Res Function(EncouragementConditions) _then) = _$EncouragementConditionsCopyWithImpl;
@useResult
$Res call({
 double? scoreMin, double? scoreMax, String? category, int? levelMin, int? levelMax, int? milestone, int? revisionsMin
});




}
/// @nodoc
class _$EncouragementConditionsCopyWithImpl<$Res>
    implements $EncouragementConditionsCopyWith<$Res> {
  _$EncouragementConditionsCopyWithImpl(this._self, this._then);

  final EncouragementConditions _self;
  final $Res Function(EncouragementConditions) _then;

/// Create a copy of EncouragementConditions
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? scoreMin = freezed,Object? scoreMax = freezed,Object? category = freezed,Object? levelMin = freezed,Object? levelMax = freezed,Object? milestone = freezed,Object? revisionsMin = freezed,}) {
  return _then(EncouragementConditions(
scoreMin: freezed == scoreMin ? _self.scoreMin : scoreMin // ignore: cast_nullable_to_non_nullable
as double?,scoreMax: freezed == scoreMax ? _self.scoreMax : scoreMax // ignore: cast_nullable_to_non_nullable
as double?,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String?,levelMin: freezed == levelMin ? _self.levelMin : levelMin // ignore: cast_nullable_to_non_nullable
as int?,levelMax: freezed == levelMax ? _self.levelMax : levelMax // ignore: cast_nullable_to_non_nullable
as int?,milestone: freezed == milestone ? _self.milestone : milestone // ignore: cast_nullable_to_non_nullable
as int?,revisionsMin: freezed == revisionsMin ? _self.revisionsMin : revisionsMin // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [EncouragementConditions].
extension EncouragementConditionsPatterns on EncouragementConditions {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _EncouragementConditions value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _EncouragementConditions() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _EncouragementConditions value)  $default,){
final _that = this;
switch (_that) {
case _EncouragementConditions():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _EncouragementConditions value)?  $default,){
final _that = this;
switch (_that) {
case _EncouragementConditions() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( double? scoreMin,  double? scoreMax,  String? category,  int? levelMin,  int? levelMax,  int? milestone,  int? revisionsMin)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _EncouragementConditions() when $default != null:
return $default(_that.scoreMin,_that.scoreMax,_that.category,_that.levelMin,_that.levelMax,_that.milestone,_that.revisionsMin);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( double? scoreMin,  double? scoreMax,  String? category,  int? levelMin,  int? levelMax,  int? milestone,  int? revisionsMin)  $default,) {final _that = this;
switch (_that) {
case _EncouragementConditions():
return $default(_that.scoreMin,_that.scoreMax,_that.category,_that.levelMin,_that.levelMax,_that.milestone,_that.revisionsMin);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( double? scoreMin,  double? scoreMax,  String? category,  int? levelMin,  int? levelMax,  int? milestone,  int? revisionsMin)?  $default,) {final _that = this;
switch (_that) {
case _EncouragementConditions() when $default != null:
return $default(_that.scoreMin,_that.scoreMax,_that.category,_that.levelMin,_that.levelMax,_that.milestone,_that.revisionsMin);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(includeIfNull: false)
class _EncouragementConditions implements EncouragementConditions {
  const _EncouragementConditions({this.scoreMin, this.scoreMax, this.category, this.levelMin, this.levelMax, this.milestone, this.revisionsMin});
  factory _EncouragementConditions.fromJson(Map<String, dynamic> json) => _$EncouragementConditionsFromJson(json);

/// Part minimale de bonnes réponses, de 0 à 1 (`score / total`).
@override final  double? scoreMin;
/// Part maximale de bonnes réponses, de 0 à 1.
@override final  double? scoreMax;
/// Nom de la catégorie du livre, par exemple « Évangiles ».
@override final  String? category;
@override final  int? levelMin;
@override final  int? levelMax;
/// Palier de couverture : 10, 25, 50, 75 ou 100.
@override final  int? milestone;
/// Nombre minimal de révisions dues, par exemple 2 pour accorder un
/// pluriel (guide éditorial, section 3).
@override final  int? revisionsMin;

/// Create a copy of EncouragementConditions
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$EncouragementConditionsCopyWith<_EncouragementConditions> get copyWith => __$EncouragementConditionsCopyWithImpl<_EncouragementConditions>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$EncouragementConditionsToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _EncouragementConditions&&(identical(other.scoreMin, scoreMin) || other.scoreMin == scoreMin)&&(identical(other.scoreMax, scoreMax) || other.scoreMax == scoreMax)&&(identical(other.category, category) || other.category == category)&&(identical(other.levelMin, levelMin) || other.levelMin == levelMin)&&(identical(other.levelMax, levelMax) || other.levelMax == levelMax)&&(identical(other.milestone, milestone) || other.milestone == milestone)&&(identical(other.revisionsMin, revisionsMin) || other.revisionsMin == revisionsMin));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,scoreMin,scoreMax,category,levelMin,levelMax,milestone,revisionsMin);
}

@override
String toString() {
    return 'EncouragementConditions(scoreMin: $scoreMin, scoreMax: $scoreMax, category: $category, levelMin: $levelMin, levelMax: $levelMax, milestone: $milestone, revisionsMin: $revisionsMin)';
}


}

/// @nodoc
abstract mixin class _$EncouragementConditionsCopyWith<$Res> implements $EncouragementConditionsCopyWith<$Res> {
  factory _$EncouragementConditionsCopyWith(_EncouragementConditions value, $Res Function(_EncouragementConditions) _then) = __$EncouragementConditionsCopyWithImpl;
@override @useResult
$Res call({
 double? scoreMin, double? scoreMax, String? category, int? levelMin, int? levelMax, int? milestone, int? revisionsMin
});




}
/// @nodoc
class __$EncouragementConditionsCopyWithImpl<$Res>
    implements _$EncouragementConditionsCopyWith<$Res> {
  __$EncouragementConditionsCopyWithImpl(this._self, this._then);

  final _EncouragementConditions _self;
  final $Res Function(_EncouragementConditions) _then;

/// Create a copy of EncouragementConditions
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? scoreMin = freezed,Object? scoreMax = freezed,Object? category = freezed,Object? levelMin = freezed,Object? levelMax = freezed,Object? milestone = freezed,Object? revisionsMin = freezed,}) {
  return _then(_EncouragementConditions(
scoreMin: freezed == scoreMin ? _self.scoreMin : scoreMin // ignore: cast_nullable_to_non_nullable
as double?,scoreMax: freezed == scoreMax ? _self.scoreMax : scoreMax // ignore: cast_nullable_to_non_nullable
as double?,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String?,levelMin: freezed == levelMin ? _self.levelMin : levelMin // ignore: cast_nullable_to_non_nullable
as int?,levelMax: freezed == levelMax ? _self.levelMax : levelMax // ignore: cast_nullable_to_non_nullable
as int?,milestone: freezed == milestone ? _self.milestone : milestone // ignore: cast_nullable_to_non_nullable
as int?,revisionsMin: freezed == revisionsMin ? _self.revisionsMin : revisionsMin // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}


/// @nodoc
mixin _$EncouragementMessage {

/// Identifiant stable, par exemple `coverage_milestone_50_01`.
 String get id; EncouragementTrigger get trigger; EncouragementConditions get conditions;/// Le texte, avec ses variables (ENC-03).
 String get text;/// Qui a relu le message (LUM-085) ; vide tant qu'il n'est pas relu.
 String get reviewedBy;/// Date de la relecture, `AAAA-MM-JJ`.
 String get reviewedOn;/// Seuls les messages actifs et relus peuvent s'afficher (PR-3).
 bool get active;
/// Create a copy of EncouragementMessage
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EncouragementMessageCopyWith<EncouragementMessage> get copyWith => _$EncouragementMessageCopyWithImpl<EncouragementMessage>(this as EncouragementMessage, _$identity);

  /// Serializes this EncouragementMessage to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as EncouragementMessage;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EncouragementMessage&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.trigger, _this.trigger) || other.trigger == _this.trigger)&&(identical(other.conditions, _this.conditions) || other.conditions == _this.conditions)&&(identical(other.text, _this.text) || other.text == _this.text)&&(identical(other.reviewedBy, _this.reviewedBy) || other.reviewedBy == _this.reviewedBy)&&(identical(other.reviewedOn, _this.reviewedOn) || other.reviewedOn == _this.reviewedOn)&&(identical(other.active, _this.active) || other.active == _this.active));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as EncouragementMessage;
  return Object.hash(runtimeType,_this.id,_this.trigger,_this.conditions,_this.text,_this.reviewedBy,_this.reviewedOn,_this.active);
}

@override
String toString() {
  final _this = this as EncouragementMessage;
  return 'EncouragementMessage(id: ${_this.id}, trigger: ${_this.trigger}, conditions: ${_this.conditions}, text: ${_this.text}, reviewedBy: ${_this.reviewedBy}, reviewedOn: ${_this.reviewedOn}, active: ${_this.active})';
}


}

/// @nodoc
abstract mixin class $EncouragementMessageCopyWith<$Res>  {
  factory $EncouragementMessageCopyWith(EncouragementMessage value, $Res Function(EncouragementMessage) _then) = _$EncouragementMessageCopyWithImpl;
@useResult
$Res call({
 String id, EncouragementTrigger trigger, EncouragementConditions conditions, String text, String reviewedBy, String reviewedOn, bool active
});


$EncouragementConditionsCopyWith<$Res> get conditions;

}
/// @nodoc
class _$EncouragementMessageCopyWithImpl<$Res>
    implements $EncouragementMessageCopyWith<$Res> {
  _$EncouragementMessageCopyWithImpl(this._self, this._then);

  final EncouragementMessage _self;
  final $Res Function(EncouragementMessage) _then;

/// Create a copy of EncouragementMessage
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? trigger = null,Object? conditions = null,Object? text = null,Object? reviewedBy = null,Object? reviewedOn = null,Object? active = null,}) {
  return _then(EncouragementMessage(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,trigger: null == trigger ? _self.trigger : trigger // ignore: cast_nullable_to_non_nullable
as EncouragementTrigger,conditions: null == conditions ? _self.conditions : conditions // ignore: cast_nullable_to_non_nullable
as EncouragementConditions,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,reviewedBy: null == reviewedBy ? _self.reviewedBy : reviewedBy // ignore: cast_nullable_to_non_nullable
as String,reviewedOn: null == reviewedOn ? _self.reviewedOn : reviewedOn // ignore: cast_nullable_to_non_nullable
as String,active: null == active ? _self.active : active // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of EncouragementMessage
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$EncouragementConditionsCopyWith<$Res> get conditions {
  
  return $EncouragementConditionsCopyWith<$Res>(_self.conditions, (value) {
    return _then(_self.copyWith(conditions: value));
  });
}
}


/// Adds pattern-matching-related methods to [EncouragementMessage].
extension EncouragementMessagePatterns on EncouragementMessage {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _EncouragementMessage value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _EncouragementMessage() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _EncouragementMessage value)  $default,){
final _that = this;
switch (_that) {
case _EncouragementMessage():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _EncouragementMessage value)?  $default,){
final _that = this;
switch (_that) {
case _EncouragementMessage() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  EncouragementTrigger trigger,  EncouragementConditions conditions,  String text,  String reviewedBy,  String reviewedOn,  bool active)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _EncouragementMessage() when $default != null:
return $default(_that.id,_that.trigger,_that.conditions,_that.text,_that.reviewedBy,_that.reviewedOn,_that.active);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  EncouragementTrigger trigger,  EncouragementConditions conditions,  String text,  String reviewedBy,  String reviewedOn,  bool active)  $default,) {final _that = this;
switch (_that) {
case _EncouragementMessage():
return $default(_that.id,_that.trigger,_that.conditions,_that.text,_that.reviewedBy,_that.reviewedOn,_that.active);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  EncouragementTrigger trigger,  EncouragementConditions conditions,  String text,  String reviewedBy,  String reviewedOn,  bool active)?  $default,) {final _that = this;
switch (_that) {
case _EncouragementMessage() when $default != null:
return $default(_that.id,_that.trigger,_that.conditions,_that.text,_that.reviewedBy,_that.reviewedOn,_that.active);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _EncouragementMessage extends EncouragementMessage {
  const _EncouragementMessage({required this.id, required this.trigger, this.conditions = const EncouragementConditions(), required this.text, this.reviewedBy = '', this.reviewedOn = '', this.active = false}): super._();
  factory _EncouragementMessage.fromJson(Map<String, dynamic> json) => _$EncouragementMessageFromJson(json);

/// Identifiant stable, par exemple `coverage_milestone_50_01`.
@override final  String id;
@override final  EncouragementTrigger trigger;
@override@JsonKey() final  EncouragementConditions conditions;
/// Le texte, avec ses variables (ENC-03).
@override final  String text;
/// Qui a relu le message (LUM-085) ; vide tant qu'il n'est pas relu.
@override@JsonKey() final  String reviewedBy;
/// Date de la relecture, `AAAA-MM-JJ`.
@override@JsonKey() final  String reviewedOn;
/// Seuls les messages actifs et relus peuvent s'afficher (PR-3).
@override@JsonKey() final  bool active;

/// Create a copy of EncouragementMessage
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$EncouragementMessageCopyWith<_EncouragementMessage> get copyWith => __$EncouragementMessageCopyWithImpl<_EncouragementMessage>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$EncouragementMessageToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _EncouragementMessage&&(identical(other.id, id) || other.id == id)&&(identical(other.trigger, trigger) || other.trigger == trigger)&&(identical(other.conditions, conditions) || other.conditions == conditions)&&(identical(other.text, text) || other.text == text)&&(identical(other.reviewedBy, reviewedBy) || other.reviewedBy == reviewedBy)&&(identical(other.reviewedOn, reviewedOn) || other.reviewedOn == reviewedOn)&&(identical(other.active, active) || other.active == active));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,trigger,conditions,text,reviewedBy,reviewedOn,active);
}

@override
String toString() {
    return 'EncouragementMessage(id: $id, trigger: $trigger, conditions: $conditions, text: $text, reviewedBy: $reviewedBy, reviewedOn: $reviewedOn, active: $active)';
}


}

/// @nodoc
abstract mixin class _$EncouragementMessageCopyWith<$Res> implements $EncouragementMessageCopyWith<$Res> {
  factory _$EncouragementMessageCopyWith(_EncouragementMessage value, $Res Function(_EncouragementMessage) _then) = __$EncouragementMessageCopyWithImpl;
@override @useResult
$Res call({
 String id, EncouragementTrigger trigger, EncouragementConditions conditions, String text, String reviewedBy, String reviewedOn, bool active
});


@override $EncouragementConditionsCopyWith<$Res> get conditions;

}
/// @nodoc
class __$EncouragementMessageCopyWithImpl<$Res>
    implements _$EncouragementMessageCopyWith<$Res> {
  __$EncouragementMessageCopyWithImpl(this._self, this._then);

  final _EncouragementMessage _self;
  final $Res Function(_EncouragementMessage) _then;

/// Create a copy of EncouragementMessage
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? trigger = null,Object? conditions = null,Object? text = null,Object? reviewedBy = null,Object? reviewedOn = null,Object? active = null,}) {
  return _then(_EncouragementMessage(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,trigger: null == trigger ? _self.trigger : trigger // ignore: cast_nullable_to_non_nullable
as EncouragementTrigger,conditions: null == conditions ? _self.conditions : conditions // ignore: cast_nullable_to_non_nullable
as EncouragementConditions,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,reviewedBy: null == reviewedBy ? _self.reviewedBy : reviewedBy // ignore: cast_nullable_to_non_nullable
as String,reviewedOn: null == reviewedOn ? _self.reviewedOn : reviewedOn // ignore: cast_nullable_to_non_nullable
as String,active: null == active ? _self.active : active // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of EncouragementMessage
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$EncouragementConditionsCopyWith<$Res> get conditions {
  
  return $EncouragementConditionsCopyWith<$Res>(_self.conditions, (value) {
    return _then(_self.copyWith(conditions: value));
  });
}
}

// dart format on
