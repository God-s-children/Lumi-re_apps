// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'question.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
PassageSegment _$PassageSegmentFromJson(
  Map<String, dynamic> json
) {
        switch (json['kind']) {
                  case 'text':
          return TextSegment.fromJson(
            json
          );
                case 'blank':
          return BlankSegment.fromJson(
            json
          );
        
          default:
            throw CheckedFromJsonException(
  json,
  'kind',
  'PassageSegment',
  'Invalid union type "${json['kind']}"!'
);
        }
      
}

/// @nodoc
mixin _$PassageSegment {



  /// Serializes this PassageSegment to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PassageSegment);
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'PassageSegment()';
}


}

/// @nodoc
class $PassageSegmentCopyWith<$Res>  {
$PassageSegmentCopyWith(PassageSegment _, $Res Function(PassageSegment) __);
}


/// Adds pattern-matching-related methods to [PassageSegment].
extension PassageSegmentPatterns on PassageSegment {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( TextSegment value)?  text,TResult Function( BlankSegment value)?  blank,required TResult orElse(),}){
final _that = this;
switch (_that) {
case TextSegment() when text != null:
return text(_that);case BlankSegment() when blank != null:
return blank(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( TextSegment value)  text,required TResult Function( BlankSegment value)  blank,}){
final _that = this;
switch (_that) {
case TextSegment():
return text(_that);case BlankSegment():
return blank(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( TextSegment value)?  text,TResult? Function( BlankSegment value)?  blank,}){
final _that = this;
switch (_that) {
case TextSegment() when text != null:
return text(_that);case BlankSegment() when blank != null:
return blank(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( String text)?  text,TResult Function( int blankIndex)?  blank,required TResult orElse(),}) {final _that = this;
switch (_that) {
case TextSegment() when text != null:
return text(_that.text);case BlankSegment() when blank != null:
return blank(_that.blankIndex);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( String text)  text,required TResult Function( int blankIndex)  blank,}) {final _that = this;
switch (_that) {
case TextSegment():
return text(_that.text);case BlankSegment():
return blank(_that.blankIndex);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( String text)?  text,TResult? Function( int blankIndex)?  blank,}) {final _that = this;
switch (_that) {
case TextSegment() when text != null:
return text(_that.text);case BlankSegment() when blank != null:
return blank(_that.blankIndex);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class TextSegment implements PassageSegment {
  const TextSegment(this.text, { String? $type}): $type = $type ?? 'text';
  factory TextSegment.fromJson(Map<String, dynamic> json) => _$TextSegmentFromJson(json);

 final  String text;

@JsonKey(name: 'kind')
final String $type;


/// Create a copy of PassageSegment
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TextSegmentCopyWith<TextSegment> get copyWith => _$TextSegmentCopyWithImpl<TextSegment>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TextSegmentToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TextSegment&&(identical(other.text, text) || other.text == text));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,text);
}

@override
String toString() {
    return 'PassageSegment.text(text: $text)';
}


}

/// @nodoc
abstract mixin class $TextSegmentCopyWith<$Res> implements $PassageSegmentCopyWith<$Res> {
  factory $TextSegmentCopyWith(TextSegment value, $Res Function(TextSegment) _then) = _$TextSegmentCopyWithImpl;
@useResult
$Res call({
 String text
});




}
/// @nodoc
class _$TextSegmentCopyWithImpl<$Res>
    implements $TextSegmentCopyWith<$Res> {
  _$TextSegmentCopyWithImpl(this._self, this._then);

  final TextSegment _self;
  final $Res Function(TextSegment) _then;

/// Create a copy of PassageSegment
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? text = null,}) {
  return _then(TextSegment(
null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
@JsonSerializable()

class BlankSegment implements PassageSegment {
  const BlankSegment(this.blankIndex, { String? $type}): $type = $type ?? 'blank';
  factory BlankSegment.fromJson(Map<String, dynamic> json) => _$BlankSegmentFromJson(json);

 final  int blankIndex;

@JsonKey(name: 'kind')
final String $type;


/// Create a copy of PassageSegment
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BlankSegmentCopyWith<BlankSegment> get copyWith => _$BlankSegmentCopyWithImpl<BlankSegment>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BlankSegmentToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is BlankSegment&&(identical(other.blankIndex, blankIndex) || other.blankIndex == blankIndex));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,blankIndex);
}

@override
String toString() {
    return 'PassageSegment.blank(blankIndex: $blankIndex)';
}


}

/// @nodoc
abstract mixin class $BlankSegmentCopyWith<$Res> implements $PassageSegmentCopyWith<$Res> {
  factory $BlankSegmentCopyWith(BlankSegment value, $Res Function(BlankSegment) _then) = _$BlankSegmentCopyWithImpl;
@useResult
$Res call({
 int blankIndex
});




}
/// @nodoc
class _$BlankSegmentCopyWithImpl<$Res>
    implements $BlankSegmentCopyWith<$Res> {
  _$BlankSegmentCopyWithImpl(this._self, this._then);

  final BlankSegment _self;
  final $Res Function(BlankSegment) _then;

/// Create a copy of PassageSegment
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? blankIndex = null,}) {
  return _then(BlankSegment(
null == blankIndex ? _self.blankIndex : blankIndex // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$Choice {

/// Le texte du choix ; pour un verset à plusieurs trous, un texte par
/// trou, dans l'ordre des trous.
 List<String> get parts;
/// Create a copy of Choice
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChoiceCopyWith<Choice> get copyWith => _$ChoiceCopyWithImpl<Choice>(this as Choice, _$identity);

  /// Serializes this Choice to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Choice;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Choice&&const DeepCollectionEquality().equals(other.parts, _this.parts));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Choice;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.parts));
}

@override
String toString() {
  final _this = this as Choice;
  return 'Choice(parts: ${_this.parts})';
}


}

/// @nodoc
abstract mixin class $ChoiceCopyWith<$Res>  {
  factory $ChoiceCopyWith(Choice value, $Res Function(Choice) _then) = _$ChoiceCopyWithImpl;
@useResult
$Res call({
 List<String> parts
});




}
/// @nodoc
class _$ChoiceCopyWithImpl<$Res>
    implements $ChoiceCopyWith<$Res> {
  _$ChoiceCopyWithImpl(this._self, this._then);

  final Choice _self;
  final $Res Function(Choice) _then;

/// Create a copy of Choice
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? parts = null,}) {
  return _then(Choice(
parts: null == parts ? _self.parts : parts // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [Choice].
extension ChoicePatterns on Choice {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Choice value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Choice() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Choice value)  $default,){
final _that = this;
switch (_that) {
case _Choice():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Choice value)?  $default,){
final _that = this;
switch (_that) {
case _Choice() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<String> parts)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Choice() when $default != null:
return $default(_that.parts);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<String> parts)  $default,) {final _that = this;
switch (_that) {
case _Choice():
return $default(_that.parts);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<String> parts)?  $default,) {final _that = this;
switch (_that) {
case _Choice() when $default != null:
return $default(_that.parts);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Choice extends Choice {
  const _Choice({required  List<String> parts}): _parts = parts,super._();
  factory _Choice.fromJson(Map<String, dynamic> json) => _$ChoiceFromJson(json);

/// Le texte du choix ; pour un verset à plusieurs trous, un texte par
/// trou, dans l'ordre des trous.
 final  List<String> _parts;
/// Le texte du choix ; pour un verset à plusieurs trous, un texte par
/// trou, dans l'ordre des trous.
@override List<String> get parts {
  if (_parts is EqualUnmodifiableListView) return _parts;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_parts);
}


/// Create a copy of Choice
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ChoiceCopyWith<_Choice> get copyWith => __$ChoiceCopyWithImpl<_Choice>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ChoiceToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Choice&&const DeepCollectionEquality().equals(other.parts, _parts));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_parts));
}

@override
String toString() {
    return 'Choice(parts: $parts)';
}


}

/// @nodoc
abstract mixin class _$ChoiceCopyWith<$Res> implements $ChoiceCopyWith<$Res> {
  factory _$ChoiceCopyWith(_Choice value, $Res Function(_Choice) _then) = __$ChoiceCopyWithImpl;
@override @useResult
$Res call({
 List<String> parts
});




}
/// @nodoc
class __$ChoiceCopyWithImpl<$Res>
    implements _$ChoiceCopyWith<$Res> {
  __$ChoiceCopyWithImpl(this._self, this._then);

  final _Choice _self;
  final $Res Function(_Choice) _then;

/// Create a copy of Choice
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? parts = null,}) {
  return _then(_Choice(
parts: null == parts ? _self._parts : parts // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}


/// @nodoc
mixin _$Blank {

/// Les formes acceptées. La première est **exactement** le texte masqué
/// du verset ; les suivantes sont des variantes du lexique (par exemple
/// une autre graphie d'un nom propre, VAL-04).
 List<String> get acceptedForms;
/// Create a copy of Blank
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BlankCopyWith<Blank> get copyWith => _$BlankCopyWithImpl<Blank>(this as Blank, _$identity);

  /// Serializes this Blank to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Blank;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Blank&&const DeepCollectionEquality().equals(other.acceptedForms, _this.acceptedForms));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Blank;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.acceptedForms));
}

@override
String toString() {
  final _this = this as Blank;
  return 'Blank(acceptedForms: ${_this.acceptedForms})';
}


}

/// @nodoc
abstract mixin class $BlankCopyWith<$Res>  {
  factory $BlankCopyWith(Blank value, $Res Function(Blank) _then) = _$BlankCopyWithImpl;
@useResult
$Res call({
 List<String> acceptedForms
});




}
/// @nodoc
class _$BlankCopyWithImpl<$Res>
    implements $BlankCopyWith<$Res> {
  _$BlankCopyWithImpl(this._self, this._then);

  final Blank _self;
  final $Res Function(Blank) _then;

/// Create a copy of Blank
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? acceptedForms = null,}) {
  return _then(Blank(
acceptedForms: null == acceptedForms ? _self.acceptedForms : acceptedForms // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [Blank].
extension BlankPatterns on Blank {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Blank value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Blank() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Blank value)  $default,){
final _that = this;
switch (_that) {
case _Blank():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Blank value)?  $default,){
final _that = this;
switch (_that) {
case _Blank() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<String> acceptedForms)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Blank() when $default != null:
return $default(_that.acceptedForms);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<String> acceptedForms)  $default,) {final _that = this;
switch (_that) {
case _Blank():
return $default(_that.acceptedForms);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<String> acceptedForms)?  $default,) {final _that = this;
switch (_that) {
case _Blank() when $default != null:
return $default(_that.acceptedForms);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Blank implements Blank {
  const _Blank({required  List<String> acceptedForms}): _acceptedForms = acceptedForms;
  factory _Blank.fromJson(Map<String, dynamic> json) => _$BlankFromJson(json);

/// Les formes acceptées. La première est **exactement** le texte masqué
/// du verset ; les suivantes sont des variantes du lexique (par exemple
/// une autre graphie d'un nom propre, VAL-04).
 final  List<String> _acceptedForms;
/// Les formes acceptées. La première est **exactement** le texte masqué
/// du verset ; les suivantes sont des variantes du lexique (par exemple
/// une autre graphie d'un nom propre, VAL-04).
@override List<String> get acceptedForms {
  if (_acceptedForms is EqualUnmodifiableListView) return _acceptedForms;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_acceptedForms);
}


/// Create a copy of Blank
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BlankCopyWith<_Blank> get copyWith => __$BlankCopyWithImpl<_Blank>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BlankToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Blank&&const DeepCollectionEquality().equals(other.acceptedForms, _acceptedForms));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_acceptedForms));
}

@override
String toString() {
    return 'Blank(acceptedForms: $acceptedForms)';
}


}

/// @nodoc
abstract mixin class _$BlankCopyWith<$Res> implements $BlankCopyWith<$Res> {
  factory _$BlankCopyWith(_Blank value, $Res Function(_Blank) _then) = __$BlankCopyWithImpl;
@override @useResult
$Res call({
 List<String> acceptedForms
});




}
/// @nodoc
class __$BlankCopyWithImpl<$Res>
    implements _$BlankCopyWith<$Res> {
  __$BlankCopyWithImpl(this._self, this._then);

  final _Blank _self;
  final $Res Function(_Blank) _then;

/// Create a copy of Blank
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? acceptedForms = null,}) {
  return _then(_Blank(
acceptedForms: null == acceptedForms ? _self._acceptedForms : acceptedForms // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}

AnswerKey _$AnswerKeyFromJson(
  Map<String, dynamic> json
) {
        switch (json['mode']) {
                  case 'choice':
          return ChoiceAnswerKey.fromJson(
            json
          );
                case 'typing':
          return TypingAnswerKey.fromJson(
            json
          );
                case 'ordering':
          return OrderingAnswerKey.fromJson(
            json
          );
                case 'true_false':
          return TrueFalseAnswerKey.fromJson(
            json
          );
                case 'matching':
          return MatchingAnswerKey.fromJson(
            json
          );
        
          default:
            throw CheckedFromJsonException(
  json,
  'mode',
  'AnswerKey',
  'Invalid union type "${json['mode']}"!'
);
        }
      
}

/// @nodoc
mixin _$AnswerKey {



  /// Serializes this AnswerKey to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AnswerKey);
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'AnswerKey()';
}


}

/// @nodoc
class $AnswerKeyCopyWith<$Res>  {
$AnswerKeyCopyWith(AnswerKey _, $Res Function(AnswerKey) __);
}


/// Adds pattern-matching-related methods to [AnswerKey].
extension AnswerKeyPatterns on AnswerKey {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( ChoiceAnswerKey value)?  choice,TResult Function( TypingAnswerKey value)?  typing,TResult Function( OrderingAnswerKey value)?  ordering,TResult Function( TrueFalseAnswerKey value)?  trueFalse,TResult Function( MatchingAnswerKey value)?  matching,required TResult orElse(),}){
final _that = this;
switch (_that) {
case ChoiceAnswerKey() when choice != null:
return choice(_that);case TypingAnswerKey() when typing != null:
return typing(_that);case OrderingAnswerKey() when ordering != null:
return ordering(_that);case TrueFalseAnswerKey() when trueFalse != null:
return trueFalse(_that);case MatchingAnswerKey() when matching != null:
return matching(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( ChoiceAnswerKey value)  choice,required TResult Function( TypingAnswerKey value)  typing,required TResult Function( OrderingAnswerKey value)  ordering,required TResult Function( TrueFalseAnswerKey value)  trueFalse,required TResult Function( MatchingAnswerKey value)  matching,}){
final _that = this;
switch (_that) {
case ChoiceAnswerKey():
return choice(_that);case TypingAnswerKey():
return typing(_that);case OrderingAnswerKey():
return ordering(_that);case TrueFalseAnswerKey():
return trueFalse(_that);case MatchingAnswerKey():
return matching(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( ChoiceAnswerKey value)?  choice,TResult? Function( TypingAnswerKey value)?  typing,TResult? Function( OrderingAnswerKey value)?  ordering,TResult? Function( TrueFalseAnswerKey value)?  trueFalse,TResult? Function( MatchingAnswerKey value)?  matching,}){
final _that = this;
switch (_that) {
case ChoiceAnswerKey() when choice != null:
return choice(_that);case TypingAnswerKey() when typing != null:
return typing(_that);case OrderingAnswerKey() when ordering != null:
return ordering(_that);case TrueFalseAnswerKey() when trueFalse != null:
return trueFalse(_that);case MatchingAnswerKey() when matching != null:
return matching(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( List<Choice> choices,  int correctIndex)?  choice,TResult Function( List<Blank> blanks,  Severity severity)?  typing,TResult Function( List<String> items,  List<int> correctOrder)?  ordering,TResult Function( bool isTrue)?  trueFalse,TResult Function( List<String> left,  List<String> right,  List<int> correctRightIndices)?  matching,required TResult orElse(),}) {final _that = this;
switch (_that) {
case ChoiceAnswerKey() when choice != null:
return choice(_that.choices,_that.correctIndex);case TypingAnswerKey() when typing != null:
return typing(_that.blanks,_that.severity);case OrderingAnswerKey() when ordering != null:
return ordering(_that.items,_that.correctOrder);case TrueFalseAnswerKey() when trueFalse != null:
return trueFalse(_that.isTrue);case MatchingAnswerKey() when matching != null:
return matching(_that.left,_that.right,_that.correctRightIndices);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( List<Choice> choices,  int correctIndex)  choice,required TResult Function( List<Blank> blanks,  Severity severity)  typing,required TResult Function( List<String> items,  List<int> correctOrder)  ordering,required TResult Function( bool isTrue)  trueFalse,required TResult Function( List<String> left,  List<String> right,  List<int> correctRightIndices)  matching,}) {final _that = this;
switch (_that) {
case ChoiceAnswerKey():
return choice(_that.choices,_that.correctIndex);case TypingAnswerKey():
return typing(_that.blanks,_that.severity);case OrderingAnswerKey():
return ordering(_that.items,_that.correctOrder);case TrueFalseAnswerKey():
return trueFalse(_that.isTrue);case MatchingAnswerKey():
return matching(_that.left,_that.right,_that.correctRightIndices);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( List<Choice> choices,  int correctIndex)?  choice,TResult? Function( List<Blank> blanks,  Severity severity)?  typing,TResult? Function( List<String> items,  List<int> correctOrder)?  ordering,TResult? Function( bool isTrue)?  trueFalse,TResult? Function( List<String> left,  List<String> right,  List<int> correctRightIndices)?  matching,}) {final _that = this;
switch (_that) {
case ChoiceAnswerKey() when choice != null:
return choice(_that.choices,_that.correctIndex);case TypingAnswerKey() when typing != null:
return typing(_that.blanks,_that.severity);case OrderingAnswerKey() when ordering != null:
return ordering(_that.items,_that.correctOrder);case TrueFalseAnswerKey() when trueFalse != null:
return trueFalse(_that.isTrue);case MatchingAnswerKey() when matching != null:
return matching(_that.left,_that.right,_that.correctRightIndices);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class ChoiceAnswerKey extends AnswerKey {
  const ChoiceAnswerKey({required  List<Choice> choices, required this.correctIndex,  String? $type}): _choices = choices,$type = $type ?? 'choice',super._();
  factory ChoiceAnswerKey.fromJson(Map<String, dynamic> json) => _$ChoiceAnswerKeyFromJson(json);

 final  List<Choice> _choices;
 List<Choice> get choices {
  if (_choices is EqualUnmodifiableListView) return _choices;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_choices);
}

 final  int correctIndex;

@JsonKey(name: 'mode')
final String $type;


/// Create a copy of AnswerKey
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChoiceAnswerKeyCopyWith<ChoiceAnswerKey> get copyWith => _$ChoiceAnswerKeyCopyWithImpl<ChoiceAnswerKey>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ChoiceAnswerKeyToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ChoiceAnswerKey&&const DeepCollectionEquality().equals(other.choices, _choices)&&(identical(other.correctIndex, correctIndex) || other.correctIndex == correctIndex));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_choices),correctIndex);
}

@override
String toString() {
    return 'AnswerKey.choice(choices: $choices, correctIndex: $correctIndex)';
}


}

/// @nodoc
abstract mixin class $ChoiceAnswerKeyCopyWith<$Res> implements $AnswerKeyCopyWith<$Res> {
  factory $ChoiceAnswerKeyCopyWith(ChoiceAnswerKey value, $Res Function(ChoiceAnswerKey) _then) = _$ChoiceAnswerKeyCopyWithImpl;
@useResult
$Res call({
 List<Choice> choices, int correctIndex
});




}
/// @nodoc
class _$ChoiceAnswerKeyCopyWithImpl<$Res>
    implements $ChoiceAnswerKeyCopyWith<$Res> {
  _$ChoiceAnswerKeyCopyWithImpl(this._self, this._then);

  final ChoiceAnswerKey _self;
  final $Res Function(ChoiceAnswerKey) _then;

/// Create a copy of AnswerKey
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? choices = null,Object? correctIndex = null,}) {
  return _then(ChoiceAnswerKey(
choices: null == choices ? _self._choices : choices // ignore: cast_nullable_to_non_nullable
as List<Choice>,correctIndex: null == correctIndex ? _self.correctIndex : correctIndex // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc
@JsonSerializable()

class TypingAnswerKey extends AnswerKey {
  const TypingAnswerKey({required  List<Blank> blanks, required this.severity,  String? $type}): _blanks = blanks,$type = $type ?? 'typing',super._();
  factory TypingAnswerKey.fromJson(Map<String, dynamic> json) => _$TypingAnswerKeyFromJson(json);

 final  List<Blank> _blanks;
 List<Blank> get blanks {
  if (_blanks is EqualUnmodifiableListView) return _blanks;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_blanks);
}

 final  Severity severity;

@JsonKey(name: 'mode')
final String $type;


/// Create a copy of AnswerKey
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TypingAnswerKeyCopyWith<TypingAnswerKey> get copyWith => _$TypingAnswerKeyCopyWithImpl<TypingAnswerKey>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TypingAnswerKeyToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TypingAnswerKey&&const DeepCollectionEquality().equals(other.blanks, _blanks)&&(identical(other.severity, severity) || other.severity == severity));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_blanks),severity);
}

@override
String toString() {
    return 'AnswerKey.typing(blanks: $blanks, severity: $severity)';
}


}

/// @nodoc
abstract mixin class $TypingAnswerKeyCopyWith<$Res> implements $AnswerKeyCopyWith<$Res> {
  factory $TypingAnswerKeyCopyWith(TypingAnswerKey value, $Res Function(TypingAnswerKey) _then) = _$TypingAnswerKeyCopyWithImpl;
@useResult
$Res call({
 List<Blank> blanks, Severity severity
});




}
/// @nodoc
class _$TypingAnswerKeyCopyWithImpl<$Res>
    implements $TypingAnswerKeyCopyWith<$Res> {
  _$TypingAnswerKeyCopyWithImpl(this._self, this._then);

  final TypingAnswerKey _self;
  final $Res Function(TypingAnswerKey) _then;

/// Create a copy of AnswerKey
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? blanks = null,Object? severity = null,}) {
  return _then(TypingAnswerKey(
blanks: null == blanks ? _self._blanks : blanks // ignore: cast_nullable_to_non_nullable
as List<Blank>,severity: null == severity ? _self.severity : severity // ignore: cast_nullable_to_non_nullable
as Severity,
  ));
}


}

/// @nodoc
@JsonSerializable()

class OrderingAnswerKey extends AnswerKey {
  const OrderingAnswerKey({required  List<String> items, required  List<int> correctOrder,  String? $type}): _items = items,_correctOrder = correctOrder,$type = $type ?? 'ordering',super._();
  factory OrderingAnswerKey.fromJson(Map<String, dynamic> json) => _$OrderingAnswerKeyFromJson(json);

 final  List<String> _items;
 List<String> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

 final  List<int> _correctOrder;
 List<int> get correctOrder {
  if (_correctOrder is EqualUnmodifiableListView) return _correctOrder;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_correctOrder);
}


@JsonKey(name: 'mode')
final String $type;


/// Create a copy of AnswerKey
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OrderingAnswerKeyCopyWith<OrderingAnswerKey> get copyWith => _$OrderingAnswerKeyCopyWithImpl<OrderingAnswerKey>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$OrderingAnswerKeyToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is OrderingAnswerKey&&const DeepCollectionEquality().equals(other.items, _items)&&const DeepCollectionEquality().equals(other.correctOrder, _correctOrder));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_items),const DeepCollectionEquality().hash(_correctOrder));
}

@override
String toString() {
    return 'AnswerKey.ordering(items: $items, correctOrder: $correctOrder)';
}


}

/// @nodoc
abstract mixin class $OrderingAnswerKeyCopyWith<$Res> implements $AnswerKeyCopyWith<$Res> {
  factory $OrderingAnswerKeyCopyWith(OrderingAnswerKey value, $Res Function(OrderingAnswerKey) _then) = _$OrderingAnswerKeyCopyWithImpl;
@useResult
$Res call({
 List<String> items, List<int> correctOrder
});




}
/// @nodoc
class _$OrderingAnswerKeyCopyWithImpl<$Res>
    implements $OrderingAnswerKeyCopyWith<$Res> {
  _$OrderingAnswerKeyCopyWithImpl(this._self, this._then);

  final OrderingAnswerKey _self;
  final $Res Function(OrderingAnswerKey) _then;

/// Create a copy of AnswerKey
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? items = null,Object? correctOrder = null,}) {
  return _then(OrderingAnswerKey(
items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<String>,correctOrder: null == correctOrder ? _self._correctOrder : correctOrder // ignore: cast_nullable_to_non_nullable
as List<int>,
  ));
}


}

/// @nodoc
@JsonSerializable()

class TrueFalseAnswerKey extends AnswerKey {
  const TrueFalseAnswerKey({required this.isTrue,  String? $type}): $type = $type ?? 'true_false',super._();
  factory TrueFalseAnswerKey.fromJson(Map<String, dynamic> json) => _$TrueFalseAnswerKeyFromJson(json);

 final  bool isTrue;

@JsonKey(name: 'mode')
final String $type;


/// Create a copy of AnswerKey
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TrueFalseAnswerKeyCopyWith<TrueFalseAnswerKey> get copyWith => _$TrueFalseAnswerKeyCopyWithImpl<TrueFalseAnswerKey>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TrueFalseAnswerKeyToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TrueFalseAnswerKey&&(identical(other.isTrue, isTrue) || other.isTrue == isTrue));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,isTrue);
}

@override
String toString() {
    return 'AnswerKey.trueFalse(isTrue: $isTrue)';
}


}

/// @nodoc
abstract mixin class $TrueFalseAnswerKeyCopyWith<$Res> implements $AnswerKeyCopyWith<$Res> {
  factory $TrueFalseAnswerKeyCopyWith(TrueFalseAnswerKey value, $Res Function(TrueFalseAnswerKey) _then) = _$TrueFalseAnswerKeyCopyWithImpl;
@useResult
$Res call({
 bool isTrue
});




}
/// @nodoc
class _$TrueFalseAnswerKeyCopyWithImpl<$Res>
    implements $TrueFalseAnswerKeyCopyWith<$Res> {
  _$TrueFalseAnswerKeyCopyWithImpl(this._self, this._then);

  final TrueFalseAnswerKey _self;
  final $Res Function(TrueFalseAnswerKey) _then;

/// Create a copy of AnswerKey
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? isTrue = null,}) {
  return _then(TrueFalseAnswerKey(
isTrue: null == isTrue ? _self.isTrue : isTrue // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc
@JsonSerializable()

class MatchingAnswerKey extends AnswerKey {
  const MatchingAnswerKey({required  List<String> left, required  List<String> right, required  List<int> correctRightIndices,  String? $type}): _left = left,_right = right,_correctRightIndices = correctRightIndices,$type = $type ?? 'matching',super._();
  factory MatchingAnswerKey.fromJson(Map<String, dynamic> json) => _$MatchingAnswerKeyFromJson(json);

 final  List<String> _left;
 List<String> get left {
  if (_left is EqualUnmodifiableListView) return _left;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_left);
}

 final  List<String> _right;
 List<String> get right {
  if (_right is EqualUnmodifiableListView) return _right;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_right);
}

 final  List<int> _correctRightIndices;
 List<int> get correctRightIndices {
  if (_correctRightIndices is EqualUnmodifiableListView) return _correctRightIndices;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_correctRightIndices);
}


@JsonKey(name: 'mode')
final String $type;


/// Create a copy of AnswerKey
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MatchingAnswerKeyCopyWith<MatchingAnswerKey> get copyWith => _$MatchingAnswerKeyCopyWithImpl<MatchingAnswerKey>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MatchingAnswerKeyToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is MatchingAnswerKey&&const DeepCollectionEquality().equals(other.left, _left)&&const DeepCollectionEquality().equals(other.right, _right)&&const DeepCollectionEquality().equals(other.correctRightIndices, _correctRightIndices));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_left),const DeepCollectionEquality().hash(_right),const DeepCollectionEquality().hash(_correctRightIndices));
}

@override
String toString() {
    return 'AnswerKey.matching(left: $left, right: $right, correctRightIndices: $correctRightIndices)';
}


}

/// @nodoc
abstract mixin class $MatchingAnswerKeyCopyWith<$Res> implements $AnswerKeyCopyWith<$Res> {
  factory $MatchingAnswerKeyCopyWith(MatchingAnswerKey value, $Res Function(MatchingAnswerKey) _then) = _$MatchingAnswerKeyCopyWithImpl;
@useResult
$Res call({
 List<String> left, List<String> right, List<int> correctRightIndices
});




}
/// @nodoc
class _$MatchingAnswerKeyCopyWithImpl<$Res>
    implements $MatchingAnswerKeyCopyWith<$Res> {
  _$MatchingAnswerKeyCopyWithImpl(this._self, this._then);

  final MatchingAnswerKey _self;
  final $Res Function(MatchingAnswerKey) _then;

/// Create a copy of AnswerKey
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? left = null,Object? right = null,Object? correctRightIndices = null,}) {
  return _then(MatchingAnswerKey(
left: null == left ? _self._left : left // ignore: cast_nullable_to_non_nullable
as List<String>,right: null == right ? _self._right : right // ignore: cast_nullable_to_non_nullable
as List<String>,correctRightIndices: null == correctRightIndices ? _self._correctRightIndices : correctRightIndices // ignore: cast_nullable_to_non_nullable
as List<int>,
  ));
}


}


/// @nodoc
mixin _$Question {

/// Empreinte de la question (GEN-03) : voir [questionFingerprint].
 String get fingerprint; PatternId get patternId;/// Ligne de la grille des niveaux, de 1 à 10 (section 9).
 int get gridRow;/// L'énoncé, par exemple « Complétez le verset. ».
 String get prompt;/// Le verset affiché, découpé en texte exact et en trous. Vide pour le
/// patron `order` ; seulement le début du verset pour `verseEnding`.
 List<PassageSegment> get passage;/// Le verset dont vient [passage] ; `null` pour le patron `order`.
 String? get passageVerseId;/// Versets voisins affichés pour le contexte (GEN-07). Ils ne deviennent
/// pas « vus ». Pour `order`, les versets clés d'un autre niveau : ils
/// donneraient l'ordre, l'écran ne les montre pas.
 List<String> get contextVerseIds;/// Versets sur lesquels porte la question : ils deviennent « vus » à la
/// réponse (PROG-02), et ils sont affichés en entier, avec leur
/// référence, après la réponse.
 List<String> get supportVerseIds; AnswerKey get answerKey;/// Graine de la question, dérivée de celle de la série (GEN-02).
 int get seed; String get generatorVersion; String get corpusVersion;/// Explication courte après la réponse (banque préparée) ; absente pour
/// les patrons générés à la volée.
 String? get explanation;
/// Create a copy of Question
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$QuestionCopyWith<Question> get copyWith => _$QuestionCopyWithImpl<Question>(this as Question, _$identity);

  /// Serializes this Question to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Question;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Question&&(identical(other.fingerprint, _this.fingerprint) || other.fingerprint == _this.fingerprint)&&(identical(other.patternId, _this.patternId) || other.patternId == _this.patternId)&&(identical(other.gridRow, _this.gridRow) || other.gridRow == _this.gridRow)&&(identical(other.prompt, _this.prompt) || other.prompt == _this.prompt)&&const DeepCollectionEquality().equals(other.passage, _this.passage)&&(identical(other.passageVerseId, _this.passageVerseId) || other.passageVerseId == _this.passageVerseId)&&const DeepCollectionEquality().equals(other.contextVerseIds, _this.contextVerseIds)&&const DeepCollectionEquality().equals(other.supportVerseIds, _this.supportVerseIds)&&(identical(other.answerKey, _this.answerKey) || other.answerKey == _this.answerKey)&&(identical(other.seed, _this.seed) || other.seed == _this.seed)&&(identical(other.generatorVersion, _this.generatorVersion) || other.generatorVersion == _this.generatorVersion)&&(identical(other.corpusVersion, _this.corpusVersion) || other.corpusVersion == _this.corpusVersion)&&(identical(other.explanation, _this.explanation) || other.explanation == _this.explanation));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Question;
  return Object.hash(runtimeType,_this.fingerprint,_this.patternId,_this.gridRow,_this.prompt,const DeepCollectionEquality().hash(_this.passage),_this.passageVerseId,const DeepCollectionEquality().hash(_this.contextVerseIds),const DeepCollectionEquality().hash(_this.supportVerseIds),_this.answerKey,_this.seed,_this.generatorVersion,_this.corpusVersion,_this.explanation);
}

@override
String toString() {
  final _this = this as Question;
  return 'Question(fingerprint: ${_this.fingerprint}, patternId: ${_this.patternId}, gridRow: ${_this.gridRow}, prompt: ${_this.prompt}, passage: ${_this.passage}, passageVerseId: ${_this.passageVerseId}, contextVerseIds: ${_this.contextVerseIds}, supportVerseIds: ${_this.supportVerseIds}, answerKey: ${_this.answerKey}, seed: ${_this.seed}, generatorVersion: ${_this.generatorVersion}, corpusVersion: ${_this.corpusVersion}, explanation: ${_this.explanation})';
}


}

/// @nodoc
abstract mixin class $QuestionCopyWith<$Res>  {
  factory $QuestionCopyWith(Question value, $Res Function(Question) _then) = _$QuestionCopyWithImpl;
@useResult
$Res call({
 String fingerprint, PatternId patternId, int gridRow, String prompt, List<PassageSegment> passage, String? passageVerseId, List<String> contextVerseIds, List<String> supportVerseIds, AnswerKey answerKey, int seed, String generatorVersion, String corpusVersion, String? explanation
});


$AnswerKeyCopyWith<$Res> get answerKey;

}
/// @nodoc
class _$QuestionCopyWithImpl<$Res>
    implements $QuestionCopyWith<$Res> {
  _$QuestionCopyWithImpl(this._self, this._then);

  final Question _self;
  final $Res Function(Question) _then;

/// Create a copy of Question
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? fingerprint = null,Object? patternId = null,Object? gridRow = null,Object? prompt = null,Object? passage = null,Object? passageVerseId = freezed,Object? contextVerseIds = null,Object? supportVerseIds = null,Object? answerKey = null,Object? seed = null,Object? generatorVersion = null,Object? corpusVersion = null,Object? explanation = freezed,}) {
  return _then(Question(
fingerprint: null == fingerprint ? _self.fingerprint : fingerprint // ignore: cast_nullable_to_non_nullable
as String,patternId: null == patternId ? _self.patternId : patternId // ignore: cast_nullable_to_non_nullable
as PatternId,gridRow: null == gridRow ? _self.gridRow : gridRow // ignore: cast_nullable_to_non_nullable
as int,prompt: null == prompt ? _self.prompt : prompt // ignore: cast_nullable_to_non_nullable
as String,passage: null == passage ? _self.passage : passage // ignore: cast_nullable_to_non_nullable
as List<PassageSegment>,passageVerseId: freezed == passageVerseId ? _self.passageVerseId : passageVerseId // ignore: cast_nullable_to_non_nullable
as String?,contextVerseIds: null == contextVerseIds ? _self.contextVerseIds : contextVerseIds // ignore: cast_nullable_to_non_nullable
as List<String>,supportVerseIds: null == supportVerseIds ? _self.supportVerseIds : supportVerseIds // ignore: cast_nullable_to_non_nullable
as List<String>,answerKey: null == answerKey ? _self.answerKey : answerKey // ignore: cast_nullable_to_non_nullable
as AnswerKey,seed: null == seed ? _self.seed : seed // ignore: cast_nullable_to_non_nullable
as int,generatorVersion: null == generatorVersion ? _self.generatorVersion : generatorVersion // ignore: cast_nullable_to_non_nullable
as String,corpusVersion: null == corpusVersion ? _self.corpusVersion : corpusVersion // ignore: cast_nullable_to_non_nullable
as String,explanation: freezed == explanation ? _self.explanation : explanation // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of Question
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AnswerKeyCopyWith<$Res> get answerKey {
  
  return $AnswerKeyCopyWith<$Res>(_self.answerKey, (value) {
    return _then(_self.copyWith(answerKey: value));
  });
}
}


/// Adds pattern-matching-related methods to [Question].
extension QuestionPatterns on Question {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Question value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Question() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Question value)  $default,){
final _that = this;
switch (_that) {
case _Question():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Question value)?  $default,){
final _that = this;
switch (_that) {
case _Question() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String fingerprint,  PatternId patternId,  int gridRow,  String prompt,  List<PassageSegment> passage,  String? passageVerseId,  List<String> contextVerseIds,  List<String> supportVerseIds,  AnswerKey answerKey,  int seed,  String generatorVersion,  String corpusVersion,  String? explanation)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Question() when $default != null:
return $default(_that.fingerprint,_that.patternId,_that.gridRow,_that.prompt,_that.passage,_that.passageVerseId,_that.contextVerseIds,_that.supportVerseIds,_that.answerKey,_that.seed,_that.generatorVersion,_that.corpusVersion,_that.explanation);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String fingerprint,  PatternId patternId,  int gridRow,  String prompt,  List<PassageSegment> passage,  String? passageVerseId,  List<String> contextVerseIds,  List<String> supportVerseIds,  AnswerKey answerKey,  int seed,  String generatorVersion,  String corpusVersion,  String? explanation)  $default,) {final _that = this;
switch (_that) {
case _Question():
return $default(_that.fingerprint,_that.patternId,_that.gridRow,_that.prompt,_that.passage,_that.passageVerseId,_that.contextVerseIds,_that.supportVerseIds,_that.answerKey,_that.seed,_that.generatorVersion,_that.corpusVersion,_that.explanation);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String fingerprint,  PatternId patternId,  int gridRow,  String prompt,  List<PassageSegment> passage,  String? passageVerseId,  List<String> contextVerseIds,  List<String> supportVerseIds,  AnswerKey answerKey,  int seed,  String generatorVersion,  String corpusVersion,  String? explanation)?  $default,) {final _that = this;
switch (_that) {
case _Question() when $default != null:
return $default(_that.fingerprint,_that.patternId,_that.gridRow,_that.prompt,_that.passage,_that.passageVerseId,_that.contextVerseIds,_that.supportVerseIds,_that.answerKey,_that.seed,_that.generatorVersion,_that.corpusVersion,_that.explanation);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Question extends Question {
  const _Question({required this.fingerprint, required this.patternId, required this.gridRow, required this.prompt,  List<PassageSegment> passage = const <PassageSegment>[], this.passageVerseId,  List<String> contextVerseIds = const <String>[], required  List<String> supportVerseIds, required this.answerKey, required this.seed, required this.generatorVersion, required this.corpusVersion, this.explanation}): _passage = passage,_contextVerseIds = contextVerseIds,_supportVerseIds = supportVerseIds,super._();
  factory _Question.fromJson(Map<String, dynamic> json) => _$QuestionFromJson(json);

/// Empreinte de la question (GEN-03) : voir [questionFingerprint].
@override final  String fingerprint;
@override final  PatternId patternId;
/// Ligne de la grille des niveaux, de 1 à 10 (section 9).
@override final  int gridRow;
/// L'énoncé, par exemple « Complétez le verset. ».
@override final  String prompt;
/// Le verset affiché, découpé en texte exact et en trous. Vide pour le
/// patron `order` ; seulement le début du verset pour `verseEnding`.
 final  List<PassageSegment> _passage;
/// Le verset affiché, découpé en texte exact et en trous. Vide pour le
/// patron `order` ; seulement le début du verset pour `verseEnding`.
@override@JsonKey() List<PassageSegment> get passage {
  if (_passage is EqualUnmodifiableListView) return _passage;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_passage);
}

/// Le verset dont vient [passage] ; `null` pour le patron `order`.
@override final  String? passageVerseId;
/// Versets voisins affichés pour le contexte (GEN-07). Ils ne deviennent
/// pas « vus ». Pour `order`, les versets clés d'un autre niveau : ils
/// donneraient l'ordre, l'écran ne les montre pas.
 final  List<String> _contextVerseIds;
/// Versets voisins affichés pour le contexte (GEN-07). Ils ne deviennent
/// pas « vus ». Pour `order`, les versets clés d'un autre niveau : ils
/// donneraient l'ordre, l'écran ne les montre pas.
@override@JsonKey() List<String> get contextVerseIds {
  if (_contextVerseIds is EqualUnmodifiableListView) return _contextVerseIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_contextVerseIds);
}

/// Versets sur lesquels porte la question : ils deviennent « vus » à la
/// réponse (PROG-02), et ils sont affichés en entier, avec leur
/// référence, après la réponse.
 final  List<String> _supportVerseIds;
/// Versets sur lesquels porte la question : ils deviennent « vus » à la
/// réponse (PROG-02), et ils sont affichés en entier, avec leur
/// référence, après la réponse.
@override List<String> get supportVerseIds {
  if (_supportVerseIds is EqualUnmodifiableListView) return _supportVerseIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_supportVerseIds);
}

@override final  AnswerKey answerKey;
/// Graine de la question, dérivée de celle de la série (GEN-02).
@override final  int seed;
@override final  String generatorVersion;
@override final  String corpusVersion;
/// Explication courte après la réponse (banque préparée) ; absente pour
/// les patrons générés à la volée.
@override final  String? explanation;

/// Create a copy of Question
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$QuestionCopyWith<_Question> get copyWith => __$QuestionCopyWithImpl<_Question>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$QuestionToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Question&&(identical(other.fingerprint, fingerprint) || other.fingerprint == fingerprint)&&(identical(other.patternId, patternId) || other.patternId == patternId)&&(identical(other.gridRow, gridRow) || other.gridRow == gridRow)&&(identical(other.prompt, prompt) || other.prompt == prompt)&&const DeepCollectionEquality().equals(other.passage, _passage)&&(identical(other.passageVerseId, passageVerseId) || other.passageVerseId == passageVerseId)&&const DeepCollectionEquality().equals(other.contextVerseIds, _contextVerseIds)&&const DeepCollectionEquality().equals(other.supportVerseIds, _supportVerseIds)&&(identical(other.answerKey, answerKey) || other.answerKey == answerKey)&&(identical(other.seed, seed) || other.seed == seed)&&(identical(other.generatorVersion, generatorVersion) || other.generatorVersion == generatorVersion)&&(identical(other.corpusVersion, corpusVersion) || other.corpusVersion == corpusVersion)&&(identical(other.explanation, explanation) || other.explanation == explanation));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,fingerprint,patternId,gridRow,prompt,const DeepCollectionEquality().hash(_passage),passageVerseId,const DeepCollectionEquality().hash(_contextVerseIds),const DeepCollectionEquality().hash(_supportVerseIds),answerKey,seed,generatorVersion,corpusVersion,explanation);
}

@override
String toString() {
    return 'Question(fingerprint: $fingerprint, patternId: $patternId, gridRow: $gridRow, prompt: $prompt, passage: $passage, passageVerseId: $passageVerseId, contextVerseIds: $contextVerseIds, supportVerseIds: $supportVerseIds, answerKey: $answerKey, seed: $seed, generatorVersion: $generatorVersion, corpusVersion: $corpusVersion, explanation: $explanation)';
}


}

/// @nodoc
abstract mixin class _$QuestionCopyWith<$Res> implements $QuestionCopyWith<$Res> {
  factory _$QuestionCopyWith(_Question value, $Res Function(_Question) _then) = __$QuestionCopyWithImpl;
@override @useResult
$Res call({
 String fingerprint, PatternId patternId, int gridRow, String prompt, List<PassageSegment> passage, String? passageVerseId, List<String> contextVerseIds, List<String> supportVerseIds, AnswerKey answerKey, int seed, String generatorVersion, String corpusVersion, String? explanation
});


@override $AnswerKeyCopyWith<$Res> get answerKey;

}
/// @nodoc
class __$QuestionCopyWithImpl<$Res>
    implements _$QuestionCopyWith<$Res> {
  __$QuestionCopyWithImpl(this._self, this._then);

  final _Question _self;
  final $Res Function(_Question) _then;

/// Create a copy of Question
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? fingerprint = null,Object? patternId = null,Object? gridRow = null,Object? prompt = null,Object? passage = null,Object? passageVerseId = freezed,Object? contextVerseIds = null,Object? supportVerseIds = null,Object? answerKey = null,Object? seed = null,Object? generatorVersion = null,Object? corpusVersion = null,Object? explanation = freezed,}) {
  return _then(_Question(
fingerprint: null == fingerprint ? _self.fingerprint : fingerprint // ignore: cast_nullable_to_non_nullable
as String,patternId: null == patternId ? _self.patternId : patternId // ignore: cast_nullable_to_non_nullable
as PatternId,gridRow: null == gridRow ? _self.gridRow : gridRow // ignore: cast_nullable_to_non_nullable
as int,prompt: null == prompt ? _self.prompt : prompt // ignore: cast_nullable_to_non_nullable
as String,passage: null == passage ? _self._passage : passage // ignore: cast_nullable_to_non_nullable
as List<PassageSegment>,passageVerseId: freezed == passageVerseId ? _self.passageVerseId : passageVerseId // ignore: cast_nullable_to_non_nullable
as String?,contextVerseIds: null == contextVerseIds ? _self._contextVerseIds : contextVerseIds // ignore: cast_nullable_to_non_nullable
as List<String>,supportVerseIds: null == supportVerseIds ? _self._supportVerseIds : supportVerseIds // ignore: cast_nullable_to_non_nullable
as List<String>,answerKey: null == answerKey ? _self.answerKey : answerKey // ignore: cast_nullable_to_non_nullable
as AnswerKey,seed: null == seed ? _self.seed : seed // ignore: cast_nullable_to_non_nullable
as int,generatorVersion: null == generatorVersion ? _self.generatorVersion : generatorVersion // ignore: cast_nullable_to_non_nullable
as String,corpusVersion: null == corpusVersion ? _self.corpusVersion : corpusVersion // ignore: cast_nullable_to_non_nullable
as String,explanation: freezed == explanation ? _self.explanation : explanation // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of Question
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AnswerKeyCopyWith<$Res> get answerKey {
  
  return $AnswerKeyCopyWith<$Res>(_self.answerKey, (value) {
    return _then(_self.copyWith(answerKey: value));
  });
}
}

// dart format on
