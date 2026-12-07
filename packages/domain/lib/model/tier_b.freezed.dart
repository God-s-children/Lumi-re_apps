// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'tier_b.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Entity {

/// Par exemple `PERS:jean-baptiste`.
 String get id;/// Type : `PERS`, `LIEU`, `GROUPE`…
 String get type;/// Nom affiché, sans ambiguïté : « Jean-Baptiste », pas « Jean ».
 String get displayName; String? get description;
/// Create a copy of Entity
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EntityCopyWith<Entity> get copyWith => _$EntityCopyWithImpl<Entity>(this as Entity, _$identity);

  /// Serializes this Entity to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Entity;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Entity&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.displayName, _this.displayName) || other.displayName == _this.displayName)&&(identical(other.description, _this.description) || other.description == _this.description));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Entity;
  return Object.hash(runtimeType,_this.id,_this.type,_this.displayName,_this.description);
}

@override
String toString() {
  final _this = this as Entity;
  return 'Entity(id: ${_this.id}, type: ${_this.type}, displayName: ${_this.displayName}, description: ${_this.description})';
}


}

/// @nodoc
abstract mixin class $EntityCopyWith<$Res>  {
  factory $EntityCopyWith(Entity value, $Res Function(Entity) _then) = _$EntityCopyWithImpl;
@useResult
$Res call({
 String id, String type, String displayName, String? description
});




}
/// @nodoc
class _$EntityCopyWithImpl<$Res>
    implements $EntityCopyWith<$Res> {
  _$EntityCopyWithImpl(this._self, this._then);

  final Entity _self;
  final $Res Function(Entity) _then;

/// Create a copy of Entity
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? type = null,Object? displayName = null,Object? description = freezed,}) {
  return _then(Entity(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,displayName: null == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [Entity].
extension EntityPatterns on Entity {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Entity value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Entity() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Entity value)  $default,){
final _that = this;
switch (_that) {
case _Entity():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Entity value)?  $default,){
final _that = this;
switch (_that) {
case _Entity() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String type,  String displayName,  String? description)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Entity() when $default != null:
return $default(_that.id,_that.type,_that.displayName,_that.description);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String type,  String displayName,  String? description)  $default,) {final _that = this;
switch (_that) {
case _Entity():
return $default(_that.id,_that.type,_that.displayName,_that.description);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String type,  String displayName,  String? description)?  $default,) {final _that = this;
switch (_that) {
case _Entity() when $default != null:
return $default(_that.id,_that.type,_that.displayName,_that.description);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Entity implements Entity {
  const _Entity({required this.id, required this.type, required this.displayName, this.description});
  factory _Entity.fromJson(Map<String, dynamic> json) => _$EntityFromJson(json);

/// Par exemple `PERS:jean-baptiste`.
@override final  String id;
/// Type : `PERS`, `LIEU`, `GROUPE`…
@override final  String type;
/// Nom affiché, sans ambiguïté : « Jean-Baptiste », pas « Jean ».
@override final  String displayName;
@override final  String? description;

/// Create a copy of Entity
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$EntityCopyWith<_Entity> get copyWith => __$EntityCopyWithImpl<_Entity>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$EntityToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Entity&&(identical(other.id, id) || other.id == id)&&(identical(other.type, type) || other.type == type)&&(identical(other.displayName, displayName) || other.displayName == displayName)&&(identical(other.description, description) || other.description == description));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,type,displayName,description);
}

@override
String toString() {
    return 'Entity(id: $id, type: $type, displayName: $displayName, description: $description)';
}


}

/// @nodoc
abstract mixin class _$EntityCopyWith<$Res> implements $EntityCopyWith<$Res> {
  factory _$EntityCopyWith(_Entity value, $Res Function(_Entity) _then) = __$EntityCopyWithImpl;
@override @useResult
$Res call({
 String id, String type, String displayName, String? description
});




}
/// @nodoc
class __$EntityCopyWithImpl<$Res>
    implements _$EntityCopyWith<$Res> {
  __$EntityCopyWithImpl(this._self, this._then);

  final _Entity _self;
  final $Res Function(_Entity) _then;

/// Create a copy of Entity
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? type = null,Object? displayName = null,Object? description = freezed,}) {
  return _then(_Entity(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,displayName: null == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$Mention {

 String get verseId;/// Position du premier caractère dans `Verse.text`.
 int get start;/// Position du dernier caractère, incluse.
 int get end;/// Forme exacte du texte, par exemple « il ».
 String get form; String get entityId;
/// Create a copy of Mention
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MentionCopyWith<Mention> get copyWith => _$MentionCopyWithImpl<Mention>(this as Mention, _$identity);

  /// Serializes this Mention to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Mention;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Mention&&(identical(other.verseId, _this.verseId) || other.verseId == _this.verseId)&&(identical(other.start, _this.start) || other.start == _this.start)&&(identical(other.end, _this.end) || other.end == _this.end)&&(identical(other.form, _this.form) || other.form == _this.form)&&(identical(other.entityId, _this.entityId) || other.entityId == _this.entityId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Mention;
  return Object.hash(runtimeType,_this.verseId,_this.start,_this.end,_this.form,_this.entityId);
}

@override
String toString() {
  final _this = this as Mention;
  return 'Mention(verseId: ${_this.verseId}, start: ${_this.start}, end: ${_this.end}, form: ${_this.form}, entityId: ${_this.entityId})';
}


}

/// @nodoc
abstract mixin class $MentionCopyWith<$Res>  {
  factory $MentionCopyWith(Mention value, $Res Function(Mention) _then) = _$MentionCopyWithImpl;
@useResult
$Res call({
 String verseId, int start, int end, String form, String entityId
});




}
/// @nodoc
class _$MentionCopyWithImpl<$Res>
    implements $MentionCopyWith<$Res> {
  _$MentionCopyWithImpl(this._self, this._then);

  final Mention _self;
  final $Res Function(Mention) _then;

/// Create a copy of Mention
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? verseId = null,Object? start = null,Object? end = null,Object? form = null,Object? entityId = null,}) {
  return _then(Mention(
verseId: null == verseId ? _self.verseId : verseId // ignore: cast_nullable_to_non_nullable
as String,start: null == start ? _self.start : start // ignore: cast_nullable_to_non_nullable
as int,end: null == end ? _self.end : end // ignore: cast_nullable_to_non_nullable
as int,form: null == form ? _self.form : form // ignore: cast_nullable_to_non_nullable
as String,entityId: null == entityId ? _self.entityId : entityId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [Mention].
extension MentionPatterns on Mention {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Mention value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Mention() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Mention value)  $default,){
final _that = this;
switch (_that) {
case _Mention():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Mention value)?  $default,){
final _that = this;
switch (_that) {
case _Mention() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String verseId,  int start,  int end,  String form,  String entityId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Mention() when $default != null:
return $default(_that.verseId,_that.start,_that.end,_that.form,_that.entityId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String verseId,  int start,  int end,  String form,  String entityId)  $default,) {final _that = this;
switch (_that) {
case _Mention():
return $default(_that.verseId,_that.start,_that.end,_that.form,_that.entityId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String verseId,  int start,  int end,  String form,  String entityId)?  $default,) {final _that = this;
switch (_that) {
case _Mention() when $default != null:
return $default(_that.verseId,_that.start,_that.end,_that.form,_that.entityId);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Mention implements Mention {
  const _Mention({required this.verseId, required this.start, required this.end, required this.form, required this.entityId});
  factory _Mention.fromJson(Map<String, dynamic> json) => _$MentionFromJson(json);

@override final  String verseId;
/// Position du premier caractère dans `Verse.text`.
@override final  int start;
/// Position du dernier caractère, incluse.
@override final  int end;
/// Forme exacte du texte, par exemple « il ».
@override final  String form;
@override final  String entityId;

/// Create a copy of Mention
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MentionCopyWith<_Mention> get copyWith => __$MentionCopyWithImpl<_Mention>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MentionToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Mention&&(identical(other.verseId, verseId) || other.verseId == verseId)&&(identical(other.start, start) || other.start == start)&&(identical(other.end, end) || other.end == end)&&(identical(other.form, form) || other.form == form)&&(identical(other.entityId, entityId) || other.entityId == entityId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,verseId,start,end,form,entityId);
}

@override
String toString() {
    return 'Mention(verseId: $verseId, start: $start, end: $end, form: $form, entityId: $entityId)';
}


}

/// @nodoc
abstract mixin class _$MentionCopyWith<$Res> implements $MentionCopyWith<$Res> {
  factory _$MentionCopyWith(_Mention value, $Res Function(_Mention) _then) = __$MentionCopyWithImpl;
@override @useResult
$Res call({
 String verseId, int start, int end, String form, String entityId
});




}
/// @nodoc
class __$MentionCopyWithImpl<$Res>
    implements _$MentionCopyWith<$Res> {
  __$MentionCopyWithImpl(this._self, this._then);

  final _Mention _self;
  final $Res Function(_Mention) _then;

/// Create a copy of Mention
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? verseId = null,Object? start = null,Object? end = null,Object? form = null,Object? entityId = null,}) {
  return _then(_Mention(
verseId: null == verseId ? _self.verseId : verseId // ignore: cast_nullable_to_non_nullable
as String,start: null == start ? _self.start : start // ignore: cast_nullable_to_non_nullable
as int,end: null == end ? _self.end : end // ignore: cast_nullable_to_non_nullable
as int,form: null == form ? _self.form : form // ignore: cast_nullable_to_non_nullable
as String,entityId: null == entityId ? _self.entityId : entityId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$SpeakerAnnotation {

 String get verseId;/// Position du premier caractère de la parole dans `Verse.text`.
 int get start;/// Position du dernier caractère, incluse.
 int get end; String get entityId;
/// Create a copy of SpeakerAnnotation
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SpeakerAnnotationCopyWith<SpeakerAnnotation> get copyWith => _$SpeakerAnnotationCopyWithImpl<SpeakerAnnotation>(this as SpeakerAnnotation, _$identity);

  /// Serializes this SpeakerAnnotation to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SpeakerAnnotation;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SpeakerAnnotation&&(identical(other.verseId, _this.verseId) || other.verseId == _this.verseId)&&(identical(other.start, _this.start) || other.start == _this.start)&&(identical(other.end, _this.end) || other.end == _this.end)&&(identical(other.entityId, _this.entityId) || other.entityId == _this.entityId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SpeakerAnnotation;
  return Object.hash(runtimeType,_this.verseId,_this.start,_this.end,_this.entityId);
}

@override
String toString() {
  final _this = this as SpeakerAnnotation;
  return 'SpeakerAnnotation(verseId: ${_this.verseId}, start: ${_this.start}, end: ${_this.end}, entityId: ${_this.entityId})';
}


}

/// @nodoc
abstract mixin class $SpeakerAnnotationCopyWith<$Res>  {
  factory $SpeakerAnnotationCopyWith(SpeakerAnnotation value, $Res Function(SpeakerAnnotation) _then) = _$SpeakerAnnotationCopyWithImpl;
@useResult
$Res call({
 String verseId, int start, int end, String entityId
});




}
/// @nodoc
class _$SpeakerAnnotationCopyWithImpl<$Res>
    implements $SpeakerAnnotationCopyWith<$Res> {
  _$SpeakerAnnotationCopyWithImpl(this._self, this._then);

  final SpeakerAnnotation _self;
  final $Res Function(SpeakerAnnotation) _then;

/// Create a copy of SpeakerAnnotation
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? verseId = null,Object? start = null,Object? end = null,Object? entityId = null,}) {
  return _then(SpeakerAnnotation(
verseId: null == verseId ? _self.verseId : verseId // ignore: cast_nullable_to_non_nullable
as String,start: null == start ? _self.start : start // ignore: cast_nullable_to_non_nullable
as int,end: null == end ? _self.end : end // ignore: cast_nullable_to_non_nullable
as int,entityId: null == entityId ? _self.entityId : entityId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [SpeakerAnnotation].
extension SpeakerAnnotationPatterns on SpeakerAnnotation {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SpeakerAnnotation value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SpeakerAnnotation() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SpeakerAnnotation value)  $default,){
final _that = this;
switch (_that) {
case _SpeakerAnnotation():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SpeakerAnnotation value)?  $default,){
final _that = this;
switch (_that) {
case _SpeakerAnnotation() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String verseId,  int start,  int end,  String entityId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SpeakerAnnotation() when $default != null:
return $default(_that.verseId,_that.start,_that.end,_that.entityId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String verseId,  int start,  int end,  String entityId)  $default,) {final _that = this;
switch (_that) {
case _SpeakerAnnotation():
return $default(_that.verseId,_that.start,_that.end,_that.entityId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String verseId,  int start,  int end,  String entityId)?  $default,) {final _that = this;
switch (_that) {
case _SpeakerAnnotation() when $default != null:
return $default(_that.verseId,_that.start,_that.end,_that.entityId);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SpeakerAnnotation implements SpeakerAnnotation {
  const _SpeakerAnnotation({required this.verseId, required this.start, required this.end, required this.entityId});
  factory _SpeakerAnnotation.fromJson(Map<String, dynamic> json) => _$SpeakerAnnotationFromJson(json);

@override final  String verseId;
/// Position du premier caractère de la parole dans `Verse.text`.
@override final  int start;
/// Position du dernier caractère, incluse.
@override final  int end;
@override final  String entityId;

/// Create a copy of SpeakerAnnotation
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SpeakerAnnotationCopyWith<_SpeakerAnnotation> get copyWith => __$SpeakerAnnotationCopyWithImpl<_SpeakerAnnotation>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SpeakerAnnotationToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SpeakerAnnotation&&(identical(other.verseId, verseId) || other.verseId == verseId)&&(identical(other.start, start) || other.start == start)&&(identical(other.end, end) || other.end == end)&&(identical(other.entityId, entityId) || other.entityId == entityId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,verseId,start,end,entityId);
}

@override
String toString() {
    return 'SpeakerAnnotation(verseId: $verseId, start: $start, end: $end, entityId: $entityId)';
}


}

/// @nodoc
abstract mixin class _$SpeakerAnnotationCopyWith<$Res> implements $SpeakerAnnotationCopyWith<$Res> {
  factory _$SpeakerAnnotationCopyWith(_SpeakerAnnotation value, $Res Function(_SpeakerAnnotation) _then) = __$SpeakerAnnotationCopyWithImpl;
@override @useResult
$Res call({
 String verseId, int start, int end, String entityId
});




}
/// @nodoc
class __$SpeakerAnnotationCopyWithImpl<$Res>
    implements _$SpeakerAnnotationCopyWith<$Res> {
  __$SpeakerAnnotationCopyWithImpl(this._self, this._then);

  final _SpeakerAnnotation _self;
  final $Res Function(_SpeakerAnnotation) _then;

/// Create a copy of SpeakerAnnotation
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? verseId = null,Object? start = null,Object? end = null,Object? entityId = null,}) {
  return _then(_SpeakerAnnotation(
verseId: null == verseId ? _self.verseId : verseId // ignore: cast_nullable_to_non_nullable
as String,start: null == start ? _self.start : start // ignore: cast_nullable_to_non_nullable
as int,end: null == end ? _self.end : end // ignore: cast_nullable_to_non_nullable
as int,entityId: null == entityId ? _self.entityId : entityId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$StoryEvent {

 String get id; String get bookId;/// Identifiant de la suite, par exemple `tempete-apaisee`.
 String get sequence;/// Place dans la suite, à partir de 1.
 int get rank;/// Libellé affiché, relu par l'équipe.
 String get label;/// Le verset qui porte l'événement : il devient « vu » à la réponse.
 String get keyVerseId; List<String> get verseIds;
/// Create a copy of StoryEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StoryEventCopyWith<StoryEvent> get copyWith => _$StoryEventCopyWithImpl<StoryEvent>(this as StoryEvent, _$identity);

  /// Serializes this StoryEvent to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as StoryEvent;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StoryEvent&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.bookId, _this.bookId) || other.bookId == _this.bookId)&&(identical(other.sequence, _this.sequence) || other.sequence == _this.sequence)&&(identical(other.rank, _this.rank) || other.rank == _this.rank)&&(identical(other.label, _this.label) || other.label == _this.label)&&(identical(other.keyVerseId, _this.keyVerseId) || other.keyVerseId == _this.keyVerseId)&&const DeepCollectionEquality().equals(other.verseIds, _this.verseIds));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as StoryEvent;
  return Object.hash(runtimeType,_this.id,_this.bookId,_this.sequence,_this.rank,_this.label,_this.keyVerseId,const DeepCollectionEquality().hash(_this.verseIds));
}

@override
String toString() {
  final _this = this as StoryEvent;
  return 'StoryEvent(id: ${_this.id}, bookId: ${_this.bookId}, sequence: ${_this.sequence}, rank: ${_this.rank}, label: ${_this.label}, keyVerseId: ${_this.keyVerseId}, verseIds: ${_this.verseIds})';
}


}

/// @nodoc
abstract mixin class $StoryEventCopyWith<$Res>  {
  factory $StoryEventCopyWith(StoryEvent value, $Res Function(StoryEvent) _then) = _$StoryEventCopyWithImpl;
@useResult
$Res call({
 String id, String bookId, String sequence, int rank, String label, String keyVerseId, List<String> verseIds
});




}
/// @nodoc
class _$StoryEventCopyWithImpl<$Res>
    implements $StoryEventCopyWith<$Res> {
  _$StoryEventCopyWithImpl(this._self, this._then);

  final StoryEvent _self;
  final $Res Function(StoryEvent) _then;

/// Create a copy of StoryEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? bookId = null,Object? sequence = null,Object? rank = null,Object? label = null,Object? keyVerseId = null,Object? verseIds = null,}) {
  return _then(StoryEvent(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,bookId: null == bookId ? _self.bookId : bookId // ignore: cast_nullable_to_non_nullable
as String,sequence: null == sequence ? _self.sequence : sequence // ignore: cast_nullable_to_non_nullable
as String,rank: null == rank ? _self.rank : rank // ignore: cast_nullable_to_non_nullable
as int,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,keyVerseId: null == keyVerseId ? _self.keyVerseId : keyVerseId // ignore: cast_nullable_to_non_nullable
as String,verseIds: null == verseIds ? _self.verseIds : verseIds // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [StoryEvent].
extension StoryEventPatterns on StoryEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StoryEvent value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StoryEvent() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StoryEvent value)  $default,){
final _that = this;
switch (_that) {
case _StoryEvent():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StoryEvent value)?  $default,){
final _that = this;
switch (_that) {
case _StoryEvent() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String bookId,  String sequence,  int rank,  String label,  String keyVerseId,  List<String> verseIds)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StoryEvent() when $default != null:
return $default(_that.id,_that.bookId,_that.sequence,_that.rank,_that.label,_that.keyVerseId,_that.verseIds);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String bookId,  String sequence,  int rank,  String label,  String keyVerseId,  List<String> verseIds)  $default,) {final _that = this;
switch (_that) {
case _StoryEvent():
return $default(_that.id,_that.bookId,_that.sequence,_that.rank,_that.label,_that.keyVerseId,_that.verseIds);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String bookId,  String sequence,  int rank,  String label,  String keyVerseId,  List<String> verseIds)?  $default,) {final _that = this;
switch (_that) {
case _StoryEvent() when $default != null:
return $default(_that.id,_that.bookId,_that.sequence,_that.rank,_that.label,_that.keyVerseId,_that.verseIds);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _StoryEvent implements StoryEvent {
  const _StoryEvent({required this.id, required this.bookId, required this.sequence, required this.rank, required this.label, required this.keyVerseId,  List<String> verseIds = const <String>[]}): _verseIds = verseIds;
  factory _StoryEvent.fromJson(Map<String, dynamic> json) => _$StoryEventFromJson(json);

@override final  String id;
@override final  String bookId;
/// Identifiant de la suite, par exemple `tempete-apaisee`.
@override final  String sequence;
/// Place dans la suite, à partir de 1.
@override final  int rank;
/// Libellé affiché, relu par l'équipe.
@override final  String label;
/// Le verset qui porte l'événement : il devient « vu » à la réponse.
@override final  String keyVerseId;
 final  List<String> _verseIds;
@override@JsonKey() List<String> get verseIds {
  if (_verseIds is EqualUnmodifiableListView) return _verseIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_verseIds);
}


/// Create a copy of StoryEvent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StoryEventCopyWith<_StoryEvent> get copyWith => __$StoryEventCopyWithImpl<_StoryEvent>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$StoryEventToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StoryEvent&&(identical(other.id, id) || other.id == id)&&(identical(other.bookId, bookId) || other.bookId == bookId)&&(identical(other.sequence, sequence) || other.sequence == sequence)&&(identical(other.rank, rank) || other.rank == rank)&&(identical(other.label, label) || other.label == label)&&(identical(other.keyVerseId, keyVerseId) || other.keyVerseId == keyVerseId)&&const DeepCollectionEquality().equals(other.verseIds, _verseIds));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,bookId,sequence,rank,label,keyVerseId,const DeepCollectionEquality().hash(_verseIds));
}

@override
String toString() {
    return 'StoryEvent(id: $id, bookId: $bookId, sequence: $sequence, rank: $rank, label: $label, keyVerseId: $keyVerseId, verseIds: $verseIds)';
}


}

/// @nodoc
abstract mixin class _$StoryEventCopyWith<$Res> implements $StoryEventCopyWith<$Res> {
  factory _$StoryEventCopyWith(_StoryEvent value, $Res Function(_StoryEvent) _then) = __$StoryEventCopyWithImpl;
@override @useResult
$Res call({
 String id, String bookId, String sequence, int rank, String label, String keyVerseId, List<String> verseIds
});




}
/// @nodoc
class __$StoryEventCopyWithImpl<$Res>
    implements _$StoryEventCopyWith<$Res> {
  __$StoryEventCopyWithImpl(this._self, this._then);

  final _StoryEvent _self;
  final $Res Function(_StoryEvent) _then;

/// Create a copy of StoryEvent
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? bookId = null,Object? sequence = null,Object? rank = null,Object? label = null,Object? keyVerseId = null,Object? verseIds = null,}) {
  return _then(_StoryEvent(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,bookId: null == bookId ? _self.bookId : bookId // ignore: cast_nullable_to_non_nullable
as String,sequence: null == sequence ? _self.sequence : sequence // ignore: cast_nullable_to_non_nullable
as String,rank: null == rank ? _self.rank : rank // ignore: cast_nullable_to_non_nullable
as int,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,keyVerseId: null == keyVerseId ? _self.keyVerseId : keyVerseId // ignore: cast_nullable_to_non_nullable
as String,verseIds: null == verseIds ? _self._verseIds : verseIds // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}


/// @nodoc
mixin _$Pericope {

/// Par exemple `PER:mark-036`.
 String get id; String get bookId;/// Titre, par exemple « La tempête apaisée ».
 String get title; String get firstVerseId; String get lastVerseId;
/// Create a copy of Pericope
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PericopeCopyWith<Pericope> get copyWith => _$PericopeCopyWithImpl<Pericope>(this as Pericope, _$identity);

  /// Serializes this Pericope to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Pericope;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Pericope&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.bookId, _this.bookId) || other.bookId == _this.bookId)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.firstVerseId, _this.firstVerseId) || other.firstVerseId == _this.firstVerseId)&&(identical(other.lastVerseId, _this.lastVerseId) || other.lastVerseId == _this.lastVerseId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Pericope;
  return Object.hash(runtimeType,_this.id,_this.bookId,_this.title,_this.firstVerseId,_this.lastVerseId);
}

@override
String toString() {
  final _this = this as Pericope;
  return 'Pericope(id: ${_this.id}, bookId: ${_this.bookId}, title: ${_this.title}, firstVerseId: ${_this.firstVerseId}, lastVerseId: ${_this.lastVerseId})';
}


}

/// @nodoc
abstract mixin class $PericopeCopyWith<$Res>  {
  factory $PericopeCopyWith(Pericope value, $Res Function(Pericope) _then) = _$PericopeCopyWithImpl;
@useResult
$Res call({
 String id, String bookId, String title, String firstVerseId, String lastVerseId
});




}
/// @nodoc
class _$PericopeCopyWithImpl<$Res>
    implements $PericopeCopyWith<$Res> {
  _$PericopeCopyWithImpl(this._self, this._then);

  final Pericope _self;
  final $Res Function(Pericope) _then;

/// Create a copy of Pericope
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? bookId = null,Object? title = null,Object? firstVerseId = null,Object? lastVerseId = null,}) {
  return _then(Pericope(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,bookId: null == bookId ? _self.bookId : bookId // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,firstVerseId: null == firstVerseId ? _self.firstVerseId : firstVerseId // ignore: cast_nullable_to_non_nullable
as String,lastVerseId: null == lastVerseId ? _self.lastVerseId : lastVerseId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [Pericope].
extension PericopePatterns on Pericope {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Pericope value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Pericope() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Pericope value)  $default,){
final _that = this;
switch (_that) {
case _Pericope():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Pericope value)?  $default,){
final _that = this;
switch (_that) {
case _Pericope() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String bookId,  String title,  String firstVerseId,  String lastVerseId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Pericope() when $default != null:
return $default(_that.id,_that.bookId,_that.title,_that.firstVerseId,_that.lastVerseId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String bookId,  String title,  String firstVerseId,  String lastVerseId)  $default,) {final _that = this;
switch (_that) {
case _Pericope():
return $default(_that.id,_that.bookId,_that.title,_that.firstVerseId,_that.lastVerseId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String bookId,  String title,  String firstVerseId,  String lastVerseId)?  $default,) {final _that = this;
switch (_that) {
case _Pericope() when $default != null:
return $default(_that.id,_that.bookId,_that.title,_that.firstVerseId,_that.lastVerseId);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Pericope implements Pericope {
  const _Pericope({required this.id, required this.bookId, required this.title, required this.firstVerseId, required this.lastVerseId});
  factory _Pericope.fromJson(Map<String, dynamic> json) => _$PericopeFromJson(json);

/// Par exemple `PER:mark-036`.
@override final  String id;
@override final  String bookId;
/// Titre, par exemple « La tempête apaisée ».
@override final  String title;
@override final  String firstVerseId;
@override final  String lastVerseId;

/// Create a copy of Pericope
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PericopeCopyWith<_Pericope> get copyWith => __$PericopeCopyWithImpl<_Pericope>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PericopeToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Pericope&&(identical(other.id, id) || other.id == id)&&(identical(other.bookId, bookId) || other.bookId == bookId)&&(identical(other.title, title) || other.title == title)&&(identical(other.firstVerseId, firstVerseId) || other.firstVerseId == firstVerseId)&&(identical(other.lastVerseId, lastVerseId) || other.lastVerseId == lastVerseId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,bookId,title,firstVerseId,lastVerseId);
}

@override
String toString() {
    return 'Pericope(id: $id, bookId: $bookId, title: $title, firstVerseId: $firstVerseId, lastVerseId: $lastVerseId)';
}


}

/// @nodoc
abstract mixin class _$PericopeCopyWith<$Res> implements $PericopeCopyWith<$Res> {
  factory _$PericopeCopyWith(_Pericope value, $Res Function(_Pericope) _then) = __$PericopeCopyWithImpl;
@override @useResult
$Res call({
 String id, String bookId, String title, String firstVerseId, String lastVerseId
});




}
/// @nodoc
class __$PericopeCopyWithImpl<$Res>
    implements _$PericopeCopyWith<$Res> {
  __$PericopeCopyWithImpl(this._self, this._then);

  final _Pericope _self;
  final $Res Function(_Pericope) _then;

/// Create a copy of Pericope
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? bookId = null,Object? title = null,Object? firstVerseId = null,Object? lastVerseId = null,}) {
  return _then(_Pericope(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,bookId: null == bookId ? _self.bookId : bookId // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,firstVerseId: null == firstVerseId ? _self.firstVerseId : firstVerseId // ignore: cast_nullable_to_non_nullable
as String,lastVerseId: null == lastVerseId ? _self.lastVerseId : lastVerseId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
