// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'answer.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
UserAnswer _$UserAnswerFromJson(
  Map<String, dynamic> json
) {
        switch (json['mode']) {
                  case 'choice':
          return ChoiceUserAnswer.fromJson(
            json
          );
                case 'typing':
          return TypingUserAnswer.fromJson(
            json
          );
                case 'ordering':
          return OrderingUserAnswer.fromJson(
            json
          );
                case 'true_false':
          return TrueFalseUserAnswer.fromJson(
            json
          );
                case 'matching':
          return MatchingUserAnswer.fromJson(
            json
          );
        
          default:
            throw CheckedFromJsonException(
  json,
  'mode',
  'UserAnswer',
  'Invalid union type "${json['mode']}"!'
);
        }
      
}

/// @nodoc
mixin _$UserAnswer {



  /// Serializes this UserAnswer to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is UserAnswer);
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'UserAnswer()';
}


}

/// @nodoc
class $UserAnswerCopyWith<$Res>  {
$UserAnswerCopyWith(UserAnswer _, $Res Function(UserAnswer) __);
}


/// Adds pattern-matching-related methods to [UserAnswer].
extension UserAnswerPatterns on UserAnswer {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( ChoiceUserAnswer value)?  choice,TResult Function( TypingUserAnswer value)?  typing,TResult Function( OrderingUserAnswer value)?  ordering,TResult Function( TrueFalseUserAnswer value)?  trueFalse,TResult Function( MatchingUserAnswer value)?  matching,required TResult orElse(),}){
final _that = this;
switch (_that) {
case ChoiceUserAnswer() when choice != null:
return choice(_that);case TypingUserAnswer() when typing != null:
return typing(_that);case OrderingUserAnswer() when ordering != null:
return ordering(_that);case TrueFalseUserAnswer() when trueFalse != null:
return trueFalse(_that);case MatchingUserAnswer() when matching != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( ChoiceUserAnswer value)  choice,required TResult Function( TypingUserAnswer value)  typing,required TResult Function( OrderingUserAnswer value)  ordering,required TResult Function( TrueFalseUserAnswer value)  trueFalse,required TResult Function( MatchingUserAnswer value)  matching,}){
final _that = this;
switch (_that) {
case ChoiceUserAnswer():
return choice(_that);case TypingUserAnswer():
return typing(_that);case OrderingUserAnswer():
return ordering(_that);case TrueFalseUserAnswer():
return trueFalse(_that);case MatchingUserAnswer():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( ChoiceUserAnswer value)?  choice,TResult? Function( TypingUserAnswer value)?  typing,TResult? Function( OrderingUserAnswer value)?  ordering,TResult? Function( TrueFalseUserAnswer value)?  trueFalse,TResult? Function( MatchingUserAnswer value)?  matching,}){
final _that = this;
switch (_that) {
case ChoiceUserAnswer() when choice != null:
return choice(_that);case TypingUserAnswer() when typing != null:
return typing(_that);case OrderingUserAnswer() when ordering != null:
return ordering(_that);case TrueFalseUserAnswer() when trueFalse != null:
return trueFalse(_that);case MatchingUserAnswer() when matching != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( int choiceIndex)?  choice,TResult Function( List<String> blanks)?  typing,TResult Function( List<int> order)?  ordering,TResult Function( bool value)?  trueFalse,TResult Function( List<int> rightIndices)?  matching,required TResult orElse(),}) {final _that = this;
switch (_that) {
case ChoiceUserAnswer() when choice != null:
return choice(_that.choiceIndex);case TypingUserAnswer() when typing != null:
return typing(_that.blanks);case OrderingUserAnswer() when ordering != null:
return ordering(_that.order);case TrueFalseUserAnswer() when trueFalse != null:
return trueFalse(_that.value);case MatchingUserAnswer() when matching != null:
return matching(_that.rightIndices);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( int choiceIndex)  choice,required TResult Function( List<String> blanks)  typing,required TResult Function( List<int> order)  ordering,required TResult Function( bool value)  trueFalse,required TResult Function( List<int> rightIndices)  matching,}) {final _that = this;
switch (_that) {
case ChoiceUserAnswer():
return choice(_that.choiceIndex);case TypingUserAnswer():
return typing(_that.blanks);case OrderingUserAnswer():
return ordering(_that.order);case TrueFalseUserAnswer():
return trueFalse(_that.value);case MatchingUserAnswer():
return matching(_that.rightIndices);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( int choiceIndex)?  choice,TResult? Function( List<String> blanks)?  typing,TResult? Function( List<int> order)?  ordering,TResult? Function( bool value)?  trueFalse,TResult? Function( List<int> rightIndices)?  matching,}) {final _that = this;
switch (_that) {
case ChoiceUserAnswer() when choice != null:
return choice(_that.choiceIndex);case TypingUserAnswer() when typing != null:
return typing(_that.blanks);case OrderingUserAnswer() when ordering != null:
return ordering(_that.order);case TrueFalseUserAnswer() when trueFalse != null:
return trueFalse(_that.value);case MatchingUserAnswer() when matching != null:
return matching(_that.rightIndices);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class ChoiceUserAnswer implements UserAnswer {
  const ChoiceUserAnswer({required this.choiceIndex,  String? $type}): $type = $type ?? 'choice';
  factory ChoiceUserAnswer.fromJson(Map<String, dynamic> json) => _$ChoiceUserAnswerFromJson(json);

 final  int choiceIndex;

@JsonKey(name: 'mode')
final String $type;


/// Create a copy of UserAnswer
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChoiceUserAnswerCopyWith<ChoiceUserAnswer> get copyWith => _$ChoiceUserAnswerCopyWithImpl<ChoiceUserAnswer>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ChoiceUserAnswerToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ChoiceUserAnswer&&(identical(other.choiceIndex, choiceIndex) || other.choiceIndex == choiceIndex));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,choiceIndex);
}

@override
String toString() {
    return 'UserAnswer.choice(choiceIndex: $choiceIndex)';
}


}

/// @nodoc
abstract mixin class $ChoiceUserAnswerCopyWith<$Res> implements $UserAnswerCopyWith<$Res> {
  factory $ChoiceUserAnswerCopyWith(ChoiceUserAnswer value, $Res Function(ChoiceUserAnswer) _then) = _$ChoiceUserAnswerCopyWithImpl;
@useResult
$Res call({
 int choiceIndex
});




}
/// @nodoc
class _$ChoiceUserAnswerCopyWithImpl<$Res>
    implements $ChoiceUserAnswerCopyWith<$Res> {
  _$ChoiceUserAnswerCopyWithImpl(this._self, this._then);

  final ChoiceUserAnswer _self;
  final $Res Function(ChoiceUserAnswer) _then;

/// Create a copy of UserAnswer
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? choiceIndex = null,}) {
  return _then(ChoiceUserAnswer(
choiceIndex: null == choiceIndex ? _self.choiceIndex : choiceIndex // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc
@JsonSerializable()

class TypingUserAnswer implements UserAnswer {
  const TypingUserAnswer({required  List<String> blanks,  String? $type}): _blanks = blanks,$type = $type ?? 'typing';
  factory TypingUserAnswer.fromJson(Map<String, dynamic> json) => _$TypingUserAnswerFromJson(json);

 final  List<String> _blanks;
 List<String> get blanks {
  if (_blanks is EqualUnmodifiableListView) return _blanks;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_blanks);
}


@JsonKey(name: 'mode')
final String $type;


/// Create a copy of UserAnswer
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TypingUserAnswerCopyWith<TypingUserAnswer> get copyWith => _$TypingUserAnswerCopyWithImpl<TypingUserAnswer>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TypingUserAnswerToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TypingUserAnswer&&const DeepCollectionEquality().equals(other.blanks, _blanks));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_blanks));
}

@override
String toString() {
    return 'UserAnswer.typing(blanks: $blanks)';
}


}

/// @nodoc
abstract mixin class $TypingUserAnswerCopyWith<$Res> implements $UserAnswerCopyWith<$Res> {
  factory $TypingUserAnswerCopyWith(TypingUserAnswer value, $Res Function(TypingUserAnswer) _then) = _$TypingUserAnswerCopyWithImpl;
@useResult
$Res call({
 List<String> blanks
});




}
/// @nodoc
class _$TypingUserAnswerCopyWithImpl<$Res>
    implements $TypingUserAnswerCopyWith<$Res> {
  _$TypingUserAnswerCopyWithImpl(this._self, this._then);

  final TypingUserAnswer _self;
  final $Res Function(TypingUserAnswer) _then;

/// Create a copy of UserAnswer
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? blanks = null,}) {
  return _then(TypingUserAnswer(
blanks: null == blanks ? _self._blanks : blanks // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}

/// @nodoc
@JsonSerializable()

class OrderingUserAnswer implements UserAnswer {
  const OrderingUserAnswer({required  List<int> order,  String? $type}): _order = order,$type = $type ?? 'ordering';
  factory OrderingUserAnswer.fromJson(Map<String, dynamic> json) => _$OrderingUserAnswerFromJson(json);

 final  List<int> _order;
 List<int> get order {
  if (_order is EqualUnmodifiableListView) return _order;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_order);
}


@JsonKey(name: 'mode')
final String $type;


/// Create a copy of UserAnswer
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OrderingUserAnswerCopyWith<OrderingUserAnswer> get copyWith => _$OrderingUserAnswerCopyWithImpl<OrderingUserAnswer>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$OrderingUserAnswerToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is OrderingUserAnswer&&const DeepCollectionEquality().equals(other.order, _order));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_order));
}

@override
String toString() {
    return 'UserAnswer.ordering(order: $order)';
}


}

/// @nodoc
abstract mixin class $OrderingUserAnswerCopyWith<$Res> implements $UserAnswerCopyWith<$Res> {
  factory $OrderingUserAnswerCopyWith(OrderingUserAnswer value, $Res Function(OrderingUserAnswer) _then) = _$OrderingUserAnswerCopyWithImpl;
@useResult
$Res call({
 List<int> order
});




}
/// @nodoc
class _$OrderingUserAnswerCopyWithImpl<$Res>
    implements $OrderingUserAnswerCopyWith<$Res> {
  _$OrderingUserAnswerCopyWithImpl(this._self, this._then);

  final OrderingUserAnswer _self;
  final $Res Function(OrderingUserAnswer) _then;

/// Create a copy of UserAnswer
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? order = null,}) {
  return _then(OrderingUserAnswer(
order: null == order ? _self._order : order // ignore: cast_nullable_to_non_nullable
as List<int>,
  ));
}


}

/// @nodoc
@JsonSerializable()

class TrueFalseUserAnswer implements UserAnswer {
  const TrueFalseUserAnswer({required this.value,  String? $type}): $type = $type ?? 'true_false';
  factory TrueFalseUserAnswer.fromJson(Map<String, dynamic> json) => _$TrueFalseUserAnswerFromJson(json);

 final  bool value;

@JsonKey(name: 'mode')
final String $type;


/// Create a copy of UserAnswer
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TrueFalseUserAnswerCopyWith<TrueFalseUserAnswer> get copyWith => _$TrueFalseUserAnswerCopyWithImpl<TrueFalseUserAnswer>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TrueFalseUserAnswerToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TrueFalseUserAnswer&&(identical(other.value, value) || other.value == value));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,value);
}

@override
String toString() {
    return 'UserAnswer.trueFalse(value: $value)';
}


}

/// @nodoc
abstract mixin class $TrueFalseUserAnswerCopyWith<$Res> implements $UserAnswerCopyWith<$Res> {
  factory $TrueFalseUserAnswerCopyWith(TrueFalseUserAnswer value, $Res Function(TrueFalseUserAnswer) _then) = _$TrueFalseUserAnswerCopyWithImpl;
@useResult
$Res call({
 bool value
});




}
/// @nodoc
class _$TrueFalseUserAnswerCopyWithImpl<$Res>
    implements $TrueFalseUserAnswerCopyWith<$Res> {
  _$TrueFalseUserAnswerCopyWithImpl(this._self, this._then);

  final TrueFalseUserAnswer _self;
  final $Res Function(TrueFalseUserAnswer) _then;

/// Create a copy of UserAnswer
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? value = null,}) {
  return _then(TrueFalseUserAnswer(
value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc
@JsonSerializable()

class MatchingUserAnswer implements UserAnswer {
  const MatchingUserAnswer({required  List<int> rightIndices,  String? $type}): _rightIndices = rightIndices,$type = $type ?? 'matching';
  factory MatchingUserAnswer.fromJson(Map<String, dynamic> json) => _$MatchingUserAnswerFromJson(json);

 final  List<int> _rightIndices;
 List<int> get rightIndices {
  if (_rightIndices is EqualUnmodifiableListView) return _rightIndices;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_rightIndices);
}


@JsonKey(name: 'mode')
final String $type;


/// Create a copy of UserAnswer
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MatchingUserAnswerCopyWith<MatchingUserAnswer> get copyWith => _$MatchingUserAnswerCopyWithImpl<MatchingUserAnswer>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MatchingUserAnswerToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is MatchingUserAnswer&&const DeepCollectionEquality().equals(other.rightIndices, _rightIndices));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_rightIndices));
}

@override
String toString() {
    return 'UserAnswer.matching(rightIndices: $rightIndices)';
}


}

/// @nodoc
abstract mixin class $MatchingUserAnswerCopyWith<$Res> implements $UserAnswerCopyWith<$Res> {
  factory $MatchingUserAnswerCopyWith(MatchingUserAnswer value, $Res Function(MatchingUserAnswer) _then) = _$MatchingUserAnswerCopyWithImpl;
@useResult
$Res call({
 List<int> rightIndices
});




}
/// @nodoc
class _$MatchingUserAnswerCopyWithImpl<$Res>
    implements $MatchingUserAnswerCopyWith<$Res> {
  _$MatchingUserAnswerCopyWithImpl(this._self, this._then);

  final MatchingUserAnswer _self;
  final $Res Function(MatchingUserAnswer) _then;

/// Create a copy of UserAnswer
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? rightIndices = null,}) {
  return _then(MatchingUserAnswer(
rightIndices: null == rightIndices ? _self._rightIndices : rightIndices // ignore: cast_nullable_to_non_nullable
as List<int>,
  ));
}


}


/// @nodoc
mixin _$ValidationResult {

 AnswerStatus get status;/// La bonne réponse, telle qu'elle est affichée (par exemple « mer »).
 String get expectedAnswer;/// Pour une question à trous : juste ou faux, trou par trou.
 List<bool> get correctBlanks;/// Mots attendus qui manquent dans la saisie.
 List<String> get missingWords;/// Mots en trop qui changent le sens (une négation, un autre nom).
 List<String> get extraWords;/// Versets à afficher en entier avec leur référence, pour apprendre.
 List<String> get referenceVerseIds;
/// Create a copy of ValidationResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ValidationResultCopyWith<ValidationResult> get copyWith => _$ValidationResultCopyWithImpl<ValidationResult>(this as ValidationResult, _$identity);

  /// Serializes this ValidationResult to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ValidationResult;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ValidationResult&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.expectedAnswer, _this.expectedAnswer) || other.expectedAnswer == _this.expectedAnswer)&&const DeepCollectionEquality().equals(other.correctBlanks, _this.correctBlanks)&&const DeepCollectionEquality().equals(other.missingWords, _this.missingWords)&&const DeepCollectionEquality().equals(other.extraWords, _this.extraWords)&&const DeepCollectionEquality().equals(other.referenceVerseIds, _this.referenceVerseIds));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ValidationResult;
  return Object.hash(runtimeType,_this.status,_this.expectedAnswer,const DeepCollectionEquality().hash(_this.correctBlanks),const DeepCollectionEquality().hash(_this.missingWords),const DeepCollectionEquality().hash(_this.extraWords),const DeepCollectionEquality().hash(_this.referenceVerseIds));
}

@override
String toString() {
  final _this = this as ValidationResult;
  return 'ValidationResult(status: ${_this.status}, expectedAnswer: ${_this.expectedAnswer}, correctBlanks: ${_this.correctBlanks}, missingWords: ${_this.missingWords}, extraWords: ${_this.extraWords}, referenceVerseIds: ${_this.referenceVerseIds})';
}


}

/// @nodoc
abstract mixin class $ValidationResultCopyWith<$Res>  {
  factory $ValidationResultCopyWith(ValidationResult value, $Res Function(ValidationResult) _then) = _$ValidationResultCopyWithImpl;
@useResult
$Res call({
 AnswerStatus status, String expectedAnswer, List<bool> correctBlanks, List<String> missingWords, List<String> extraWords, List<String> referenceVerseIds
});




}
/// @nodoc
class _$ValidationResultCopyWithImpl<$Res>
    implements $ValidationResultCopyWith<$Res> {
  _$ValidationResultCopyWithImpl(this._self, this._then);

  final ValidationResult _self;
  final $Res Function(ValidationResult) _then;

/// Create a copy of ValidationResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? expectedAnswer = null,Object? correctBlanks = null,Object? missingWords = null,Object? extraWords = null,Object? referenceVerseIds = null,}) {
  return _then(ValidationResult(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AnswerStatus,expectedAnswer: null == expectedAnswer ? _self.expectedAnswer : expectedAnswer // ignore: cast_nullable_to_non_nullable
as String,correctBlanks: null == correctBlanks ? _self.correctBlanks : correctBlanks // ignore: cast_nullable_to_non_nullable
as List<bool>,missingWords: null == missingWords ? _self.missingWords : missingWords // ignore: cast_nullable_to_non_nullable
as List<String>,extraWords: null == extraWords ? _self.extraWords : extraWords // ignore: cast_nullable_to_non_nullable
as List<String>,referenceVerseIds: null == referenceVerseIds ? _self.referenceVerseIds : referenceVerseIds // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [ValidationResult].
extension ValidationResultPatterns on ValidationResult {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ValidationResult value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ValidationResult() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ValidationResult value)  $default,){
final _that = this;
switch (_that) {
case _ValidationResult():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ValidationResult value)?  $default,){
final _that = this;
switch (_that) {
case _ValidationResult() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( AnswerStatus status,  String expectedAnswer,  List<bool> correctBlanks,  List<String> missingWords,  List<String> extraWords,  List<String> referenceVerseIds)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ValidationResult() when $default != null:
return $default(_that.status,_that.expectedAnswer,_that.correctBlanks,_that.missingWords,_that.extraWords,_that.referenceVerseIds);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( AnswerStatus status,  String expectedAnswer,  List<bool> correctBlanks,  List<String> missingWords,  List<String> extraWords,  List<String> referenceVerseIds)  $default,) {final _that = this;
switch (_that) {
case _ValidationResult():
return $default(_that.status,_that.expectedAnswer,_that.correctBlanks,_that.missingWords,_that.extraWords,_that.referenceVerseIds);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( AnswerStatus status,  String expectedAnswer,  List<bool> correctBlanks,  List<String> missingWords,  List<String> extraWords,  List<String> referenceVerseIds)?  $default,) {final _that = this;
switch (_that) {
case _ValidationResult() when $default != null:
return $default(_that.status,_that.expectedAnswer,_that.correctBlanks,_that.missingWords,_that.extraWords,_that.referenceVerseIds);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ValidationResult implements ValidationResult {
  const _ValidationResult({required this.status, required this.expectedAnswer,  List<bool> correctBlanks = const <bool>[],  List<String> missingWords = const <String>[],  List<String> extraWords = const <String>[], required  List<String> referenceVerseIds}): _correctBlanks = correctBlanks,_missingWords = missingWords,_extraWords = extraWords,_referenceVerseIds = referenceVerseIds;
  factory _ValidationResult.fromJson(Map<String, dynamic> json) => _$ValidationResultFromJson(json);

@override final  AnswerStatus status;
/// La bonne réponse, telle qu'elle est affichée (par exemple « mer »).
@override final  String expectedAnswer;
/// Pour une question à trous : juste ou faux, trou par trou.
 final  List<bool> _correctBlanks;
/// Pour une question à trous : juste ou faux, trou par trou.
@override@JsonKey() List<bool> get correctBlanks {
  if (_correctBlanks is EqualUnmodifiableListView) return _correctBlanks;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_correctBlanks);
}

/// Mots attendus qui manquent dans la saisie.
 final  List<String> _missingWords;
/// Mots attendus qui manquent dans la saisie.
@override@JsonKey() List<String> get missingWords {
  if (_missingWords is EqualUnmodifiableListView) return _missingWords;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_missingWords);
}

/// Mots en trop qui changent le sens (une négation, un autre nom).
 final  List<String> _extraWords;
/// Mots en trop qui changent le sens (une négation, un autre nom).
@override@JsonKey() List<String> get extraWords {
  if (_extraWords is EqualUnmodifiableListView) return _extraWords;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_extraWords);
}

/// Versets à afficher en entier avec leur référence, pour apprendre.
 final  List<String> _referenceVerseIds;
/// Versets à afficher en entier avec leur référence, pour apprendre.
@override List<String> get referenceVerseIds {
  if (_referenceVerseIds is EqualUnmodifiableListView) return _referenceVerseIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_referenceVerseIds);
}


/// Create a copy of ValidationResult
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ValidationResultCopyWith<_ValidationResult> get copyWith => __$ValidationResultCopyWithImpl<_ValidationResult>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ValidationResultToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ValidationResult&&(identical(other.status, status) || other.status == status)&&(identical(other.expectedAnswer, expectedAnswer) || other.expectedAnswer == expectedAnswer)&&const DeepCollectionEquality().equals(other.correctBlanks, _correctBlanks)&&const DeepCollectionEquality().equals(other.missingWords, _missingWords)&&const DeepCollectionEquality().equals(other.extraWords, _extraWords)&&const DeepCollectionEquality().equals(other.referenceVerseIds, _referenceVerseIds));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,status,expectedAnswer,const DeepCollectionEquality().hash(_correctBlanks),const DeepCollectionEquality().hash(_missingWords),const DeepCollectionEquality().hash(_extraWords),const DeepCollectionEquality().hash(_referenceVerseIds));
}

@override
String toString() {
    return 'ValidationResult(status: $status, expectedAnswer: $expectedAnswer, correctBlanks: $correctBlanks, missingWords: $missingWords, extraWords: $extraWords, referenceVerseIds: $referenceVerseIds)';
}


}

/// @nodoc
abstract mixin class _$ValidationResultCopyWith<$Res> implements $ValidationResultCopyWith<$Res> {
  factory _$ValidationResultCopyWith(_ValidationResult value, $Res Function(_ValidationResult) _then) = __$ValidationResultCopyWithImpl;
@override @useResult
$Res call({
 AnswerStatus status, String expectedAnswer, List<bool> correctBlanks, List<String> missingWords, List<String> extraWords, List<String> referenceVerseIds
});




}
/// @nodoc
class __$ValidationResultCopyWithImpl<$Res>
    implements _$ValidationResultCopyWith<$Res> {
  __$ValidationResultCopyWithImpl(this._self, this._then);

  final _ValidationResult _self;
  final $Res Function(_ValidationResult) _then;

/// Create a copy of ValidationResult
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? expectedAnswer = null,Object? correctBlanks = null,Object? missingWords = null,Object? extraWords = null,Object? referenceVerseIds = null,}) {
  return _then(_ValidationResult(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AnswerStatus,expectedAnswer: null == expectedAnswer ? _self.expectedAnswer : expectedAnswer // ignore: cast_nullable_to_non_nullable
as String,correctBlanks: null == correctBlanks ? _self._correctBlanks : correctBlanks // ignore: cast_nullable_to_non_nullable
as List<bool>,missingWords: null == missingWords ? _self._missingWords : missingWords // ignore: cast_nullable_to_non_nullable
as List<String>,extraWords: null == extraWords ? _self._extraWords : extraWords // ignore: cast_nullable_to_non_nullable
as List<String>,referenceVerseIds: null == referenceVerseIds ? _self._referenceVerseIds : referenceVerseIds // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}

// dart format on
