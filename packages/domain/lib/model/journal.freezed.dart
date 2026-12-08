// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'journal.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
JournalEvent _$JournalEventFromJson(
  Map<String, dynamic> json
) {
        switch (json['type']) {
                  case 'answer':
          return AnswerEvent.fromJson(
            json
          );
                case 'series':
          return SeriesEvent.fromJson(
            json
          );
                case 'milestone':
          return MilestoneEvent.fromJson(
            json
          );
                case 'encouragement_shown':
          return EncouragementShownEvent.fromJson(
            json
          );
                case 'book_reset':
          return BookResetEvent.fromJson(
            json
          );
        
          default:
            throw CheckedFromJsonException(
  json,
  'type',
  'JournalEvent',
  'Invalid union type "${json['type']}"!'
);
        }
      
}

/// @nodoc
mixin _$JournalEvent {

 String get eventId; String get profileId; String get deviceId;@UtcDateTimeConverter() DateTime get occurredAt; String get corpusVersion; String get generatorVersion;
/// Create a copy of JournalEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$JournalEventCopyWith<JournalEvent> get copyWith => _$JournalEventCopyWithImpl<JournalEvent>(this as JournalEvent, _$identity);

  /// Serializes this JournalEvent to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as JournalEvent;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is JournalEvent&&(identical(other.eventId, _this.eventId) || other.eventId == _this.eventId)&&(identical(other.profileId, _this.profileId) || other.profileId == _this.profileId)&&(identical(other.deviceId, _this.deviceId) || other.deviceId == _this.deviceId)&&(identical(other.occurredAt, _this.occurredAt) || other.occurredAt == _this.occurredAt)&&(identical(other.corpusVersion, _this.corpusVersion) || other.corpusVersion == _this.corpusVersion)&&(identical(other.generatorVersion, _this.generatorVersion) || other.generatorVersion == _this.generatorVersion));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as JournalEvent;
  return Object.hash(runtimeType,_this.eventId,_this.profileId,_this.deviceId,_this.occurredAt,_this.corpusVersion,_this.generatorVersion);
}

@override
String toString() {
  final _this = this as JournalEvent;
  return 'JournalEvent(eventId: ${_this.eventId}, profileId: ${_this.profileId}, deviceId: ${_this.deviceId}, occurredAt: ${_this.occurredAt}, corpusVersion: ${_this.corpusVersion}, generatorVersion: ${_this.generatorVersion})';
}


}

/// @nodoc
abstract mixin class $JournalEventCopyWith<$Res>  {
  factory $JournalEventCopyWith(JournalEvent value, $Res Function(JournalEvent) _then) = _$JournalEventCopyWithImpl;
@useResult
$Res call({
 String eventId, String profileId, String deviceId,@UtcDateTimeConverter() DateTime occurredAt, String corpusVersion, String generatorVersion
});




}
/// @nodoc
class _$JournalEventCopyWithImpl<$Res>
    implements $JournalEventCopyWith<$Res> {
  _$JournalEventCopyWithImpl(this._self, this._then);

  final JournalEvent _self;
  final $Res Function(JournalEvent) _then;

/// Create a copy of JournalEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? eventId = null,Object? profileId = null,Object? deviceId = null,Object? occurredAt = null,Object? corpusVersion = null,Object? generatorVersion = null,}) {
  return _then(_self.copyWith(
eventId: null == eventId ? _self.eventId : eventId // ignore: cast_nullable_to_non_nullable
as String,profileId: null == profileId ? _self.profileId : profileId // ignore: cast_nullable_to_non_nullable
as String,deviceId: null == deviceId ? _self.deviceId : deviceId // ignore: cast_nullable_to_non_nullable
as String,occurredAt: null == occurredAt ? _self.occurredAt : occurredAt // ignore: cast_nullable_to_non_nullable
as DateTime,corpusVersion: null == corpusVersion ? _self.corpusVersion : corpusVersion // ignore: cast_nullable_to_non_nullable
as String,generatorVersion: null == generatorVersion ? _self.generatorVersion : generatorVersion // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [JournalEvent].
extension JournalEventPatterns on JournalEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( AnswerEvent value)?  answer,TResult Function( SeriesEvent value)?  series,TResult Function( MilestoneEvent value)?  milestone,TResult Function( EncouragementShownEvent value)?  encouragementShown,TResult Function( BookResetEvent value)?  bookReset,required TResult orElse(),}){
final _that = this;
switch (_that) {
case AnswerEvent() when answer != null:
return answer(_that);case SeriesEvent() when series != null:
return series(_that);case MilestoneEvent() when milestone != null:
return milestone(_that);case EncouragementShownEvent() when encouragementShown != null:
return encouragementShown(_that);case BookResetEvent() when bookReset != null:
return bookReset(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( AnswerEvent value)  answer,required TResult Function( SeriesEvent value)  series,required TResult Function( MilestoneEvent value)  milestone,required TResult Function( EncouragementShownEvent value)  encouragementShown,required TResult Function( BookResetEvent value)  bookReset,}){
final _that = this;
switch (_that) {
case AnswerEvent():
return answer(_that);case SeriesEvent():
return series(_that);case MilestoneEvent():
return milestone(_that);case EncouragementShownEvent():
return encouragementShown(_that);case BookResetEvent():
return bookReset(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( AnswerEvent value)?  answer,TResult? Function( SeriesEvent value)?  series,TResult? Function( MilestoneEvent value)?  milestone,TResult? Function( EncouragementShownEvent value)?  encouragementShown,TResult? Function( BookResetEvent value)?  bookReset,}){
final _that = this;
switch (_that) {
case AnswerEvent() when answer != null:
return answer(_that);case SeriesEvent() when series != null:
return series(_that);case MilestoneEvent() when milestone != null:
return milestone(_that);case EncouragementShownEvent() when encouragementShown != null:
return encouragementShown(_that);case BookResetEvent() when bookReset != null:
return bookReset(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( String eventId,  String profileId,  String deviceId, @UtcDateTimeConverter()  DateTime occurredAt,  String corpusVersion,  String generatorVersion,  String seriesId,  SeriesKind seriesKind,  String bookId,  int level,  String fingerprint,  PatternId patternId,  List<String> supportVerseIds,  AnswerStatus status)?  answer,TResult Function( String eventId,  String profileId,  String deviceId, @UtcDateTimeConverter()  DateTime occurredAt,  String corpusVersion,  String generatorVersion,  String seriesId,  SeriesEventType seriesEventType,  String bookId,  int level,  SeriesKind seriesKind,  int seriesIndex,  int? seed,  int? questionCount)?  series,TResult Function( String eventId,  String profileId,  String deviceId, @UtcDateTimeConverter()  DateTime occurredAt,  String corpusVersion,  String generatorVersion,  String bookId,  int threshold)?  milestone,TResult Function( String eventId,  String profileId,  String deviceId, @UtcDateTimeConverter()  DateTime occurredAt,  String corpusVersion,  String generatorVersion,  String messageId,  EncouragementTrigger trigger)?  encouragementShown,TResult Function( String eventId,  String profileId,  String deviceId, @UtcDateTimeConverter()  DateTime occurredAt,  String corpusVersion,  String generatorVersion,  String bookId)?  bookReset,required TResult orElse(),}) {final _that = this;
switch (_that) {
case AnswerEvent() when answer != null:
return answer(_that.eventId,_that.profileId,_that.deviceId,_that.occurredAt,_that.corpusVersion,_that.generatorVersion,_that.seriesId,_that.seriesKind,_that.bookId,_that.level,_that.fingerprint,_that.patternId,_that.supportVerseIds,_that.status);case SeriesEvent() when series != null:
return series(_that.eventId,_that.profileId,_that.deviceId,_that.occurredAt,_that.corpusVersion,_that.generatorVersion,_that.seriesId,_that.seriesEventType,_that.bookId,_that.level,_that.seriesKind,_that.seriesIndex,_that.seed,_that.questionCount);case MilestoneEvent() when milestone != null:
return milestone(_that.eventId,_that.profileId,_that.deviceId,_that.occurredAt,_that.corpusVersion,_that.generatorVersion,_that.bookId,_that.threshold);case EncouragementShownEvent() when encouragementShown != null:
return encouragementShown(_that.eventId,_that.profileId,_that.deviceId,_that.occurredAt,_that.corpusVersion,_that.generatorVersion,_that.messageId,_that.trigger);case BookResetEvent() when bookReset != null:
return bookReset(_that.eventId,_that.profileId,_that.deviceId,_that.occurredAt,_that.corpusVersion,_that.generatorVersion,_that.bookId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( String eventId,  String profileId,  String deviceId, @UtcDateTimeConverter()  DateTime occurredAt,  String corpusVersion,  String generatorVersion,  String seriesId,  SeriesKind seriesKind,  String bookId,  int level,  String fingerprint,  PatternId patternId,  List<String> supportVerseIds,  AnswerStatus status)  answer,required TResult Function( String eventId,  String profileId,  String deviceId, @UtcDateTimeConverter()  DateTime occurredAt,  String corpusVersion,  String generatorVersion,  String seriesId,  SeriesEventType seriesEventType,  String bookId,  int level,  SeriesKind seriesKind,  int seriesIndex,  int? seed,  int? questionCount)  series,required TResult Function( String eventId,  String profileId,  String deviceId, @UtcDateTimeConverter()  DateTime occurredAt,  String corpusVersion,  String generatorVersion,  String bookId,  int threshold)  milestone,required TResult Function( String eventId,  String profileId,  String deviceId, @UtcDateTimeConverter()  DateTime occurredAt,  String corpusVersion,  String generatorVersion,  String messageId,  EncouragementTrigger trigger)  encouragementShown,required TResult Function( String eventId,  String profileId,  String deviceId, @UtcDateTimeConverter()  DateTime occurredAt,  String corpusVersion,  String generatorVersion,  String bookId)  bookReset,}) {final _that = this;
switch (_that) {
case AnswerEvent():
return answer(_that.eventId,_that.profileId,_that.deviceId,_that.occurredAt,_that.corpusVersion,_that.generatorVersion,_that.seriesId,_that.seriesKind,_that.bookId,_that.level,_that.fingerprint,_that.patternId,_that.supportVerseIds,_that.status);case SeriesEvent():
return series(_that.eventId,_that.profileId,_that.deviceId,_that.occurredAt,_that.corpusVersion,_that.generatorVersion,_that.seriesId,_that.seriesEventType,_that.bookId,_that.level,_that.seriesKind,_that.seriesIndex,_that.seed,_that.questionCount);case MilestoneEvent():
return milestone(_that.eventId,_that.profileId,_that.deviceId,_that.occurredAt,_that.corpusVersion,_that.generatorVersion,_that.bookId,_that.threshold);case EncouragementShownEvent():
return encouragementShown(_that.eventId,_that.profileId,_that.deviceId,_that.occurredAt,_that.corpusVersion,_that.generatorVersion,_that.messageId,_that.trigger);case BookResetEvent():
return bookReset(_that.eventId,_that.profileId,_that.deviceId,_that.occurredAt,_that.corpusVersion,_that.generatorVersion,_that.bookId);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( String eventId,  String profileId,  String deviceId, @UtcDateTimeConverter()  DateTime occurredAt,  String corpusVersion,  String generatorVersion,  String seriesId,  SeriesKind seriesKind,  String bookId,  int level,  String fingerprint,  PatternId patternId,  List<String> supportVerseIds,  AnswerStatus status)?  answer,TResult? Function( String eventId,  String profileId,  String deviceId, @UtcDateTimeConverter()  DateTime occurredAt,  String corpusVersion,  String generatorVersion,  String seriesId,  SeriesEventType seriesEventType,  String bookId,  int level,  SeriesKind seriesKind,  int seriesIndex,  int? seed,  int? questionCount)?  series,TResult? Function( String eventId,  String profileId,  String deviceId, @UtcDateTimeConverter()  DateTime occurredAt,  String corpusVersion,  String generatorVersion,  String bookId,  int threshold)?  milestone,TResult? Function( String eventId,  String profileId,  String deviceId, @UtcDateTimeConverter()  DateTime occurredAt,  String corpusVersion,  String generatorVersion,  String messageId,  EncouragementTrigger trigger)?  encouragementShown,TResult? Function( String eventId,  String profileId,  String deviceId, @UtcDateTimeConverter()  DateTime occurredAt,  String corpusVersion,  String generatorVersion,  String bookId)?  bookReset,}) {final _that = this;
switch (_that) {
case AnswerEvent() when answer != null:
return answer(_that.eventId,_that.profileId,_that.deviceId,_that.occurredAt,_that.corpusVersion,_that.generatorVersion,_that.seriesId,_that.seriesKind,_that.bookId,_that.level,_that.fingerprint,_that.patternId,_that.supportVerseIds,_that.status);case SeriesEvent() when series != null:
return series(_that.eventId,_that.profileId,_that.deviceId,_that.occurredAt,_that.corpusVersion,_that.generatorVersion,_that.seriesId,_that.seriesEventType,_that.bookId,_that.level,_that.seriesKind,_that.seriesIndex,_that.seed,_that.questionCount);case MilestoneEvent() when milestone != null:
return milestone(_that.eventId,_that.profileId,_that.deviceId,_that.occurredAt,_that.corpusVersion,_that.generatorVersion,_that.bookId,_that.threshold);case EncouragementShownEvent() when encouragementShown != null:
return encouragementShown(_that.eventId,_that.profileId,_that.deviceId,_that.occurredAt,_that.corpusVersion,_that.generatorVersion,_that.messageId,_that.trigger);case BookResetEvent() when bookReset != null:
return bookReset(_that.eventId,_that.profileId,_that.deviceId,_that.occurredAt,_that.corpusVersion,_that.generatorVersion,_that.bookId);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class AnswerEvent implements JournalEvent {
  const AnswerEvent({required this.eventId, required this.profileId, required this.deviceId, @UtcDateTimeConverter() required this.occurredAt, required this.corpusVersion, required this.generatorVersion, required this.seriesId, required this.seriesKind, required this.bookId, required this.level, required this.fingerprint, required this.patternId, required  List<String> supportVerseIds, required this.status,  String? $type}): _supportVerseIds = supportVerseIds,$type = $type ?? 'answer';
  factory AnswerEvent.fromJson(Map<String, dynamic> json) => _$AnswerEventFromJson(json);

@override final  String eventId;
@override final  String profileId;
@override final  String deviceId;
@override@UtcDateTimeConverter() final  DateTime occurredAt;
@override final  String corpusVersion;
@override final  String generatorVersion;
 final  String seriesId;
 final  SeriesKind seriesKind;
 final  String bookId;
 final  int level;
 final  String fingerprint;
 final  PatternId patternId;
 final  List<String> _supportVerseIds;
 List<String> get supportVerseIds {
  if (_supportVerseIds is EqualUnmodifiableListView) return _supportVerseIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_supportVerseIds);
}

 final  AnswerStatus status;

@JsonKey(name: 'type')
final String $type;


/// Create a copy of JournalEvent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AnswerEventCopyWith<AnswerEvent> get copyWith => _$AnswerEventCopyWithImpl<AnswerEvent>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AnswerEventToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AnswerEvent&&(identical(other.eventId, eventId) || other.eventId == eventId)&&(identical(other.profileId, profileId) || other.profileId == profileId)&&(identical(other.deviceId, deviceId) || other.deviceId == deviceId)&&(identical(other.occurredAt, occurredAt) || other.occurredAt == occurredAt)&&(identical(other.corpusVersion, corpusVersion) || other.corpusVersion == corpusVersion)&&(identical(other.generatorVersion, generatorVersion) || other.generatorVersion == generatorVersion)&&(identical(other.seriesId, seriesId) || other.seriesId == seriesId)&&(identical(other.seriesKind, seriesKind) || other.seriesKind == seriesKind)&&(identical(other.bookId, bookId) || other.bookId == bookId)&&(identical(other.level, level) || other.level == level)&&(identical(other.fingerprint, fingerprint) || other.fingerprint == fingerprint)&&(identical(other.patternId, patternId) || other.patternId == patternId)&&const DeepCollectionEquality().equals(other.supportVerseIds, _supportVerseIds)&&(identical(other.status, status) || other.status == status));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,eventId,profileId,deviceId,occurredAt,corpusVersion,generatorVersion,seriesId,seriesKind,bookId,level,fingerprint,patternId,const DeepCollectionEquality().hash(_supportVerseIds),status);
}

@override
String toString() {
    return 'JournalEvent.answer(eventId: $eventId, profileId: $profileId, deviceId: $deviceId, occurredAt: $occurredAt, corpusVersion: $corpusVersion, generatorVersion: $generatorVersion, seriesId: $seriesId, seriesKind: $seriesKind, bookId: $bookId, level: $level, fingerprint: $fingerprint, patternId: $patternId, supportVerseIds: $supportVerseIds, status: $status)';
}


}

/// @nodoc
abstract mixin class $AnswerEventCopyWith<$Res> implements $JournalEventCopyWith<$Res> {
  factory $AnswerEventCopyWith(AnswerEvent value, $Res Function(AnswerEvent) _then) = _$AnswerEventCopyWithImpl;
@override @useResult
$Res call({
 String eventId, String profileId, String deviceId,@UtcDateTimeConverter() DateTime occurredAt, String corpusVersion, String generatorVersion, String seriesId, SeriesKind seriesKind, String bookId, int level, String fingerprint, PatternId patternId, List<String> supportVerseIds, AnswerStatus status
});




}
/// @nodoc
class _$AnswerEventCopyWithImpl<$Res>
    implements $AnswerEventCopyWith<$Res> {
  _$AnswerEventCopyWithImpl(this._self, this._then);

  final AnswerEvent _self;
  final $Res Function(AnswerEvent) _then;

/// Create a copy of JournalEvent
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? eventId = null,Object? profileId = null,Object? deviceId = null,Object? occurredAt = null,Object? corpusVersion = null,Object? generatorVersion = null,Object? seriesId = null,Object? seriesKind = null,Object? bookId = null,Object? level = null,Object? fingerprint = null,Object? patternId = null,Object? supportVerseIds = null,Object? status = null,}) {
  return _then(AnswerEvent(
eventId: null == eventId ? _self.eventId : eventId // ignore: cast_nullable_to_non_nullable
as String,profileId: null == profileId ? _self.profileId : profileId // ignore: cast_nullable_to_non_nullable
as String,deviceId: null == deviceId ? _self.deviceId : deviceId // ignore: cast_nullable_to_non_nullable
as String,occurredAt: null == occurredAt ? _self.occurredAt : occurredAt // ignore: cast_nullable_to_non_nullable
as DateTime,corpusVersion: null == corpusVersion ? _self.corpusVersion : corpusVersion // ignore: cast_nullable_to_non_nullable
as String,generatorVersion: null == generatorVersion ? _self.generatorVersion : generatorVersion // ignore: cast_nullable_to_non_nullable
as String,seriesId: null == seriesId ? _self.seriesId : seriesId // ignore: cast_nullable_to_non_nullable
as String,seriesKind: null == seriesKind ? _self.seriesKind : seriesKind // ignore: cast_nullable_to_non_nullable
as SeriesKind,bookId: null == bookId ? _self.bookId : bookId // ignore: cast_nullable_to_non_nullable
as String,level: null == level ? _self.level : level // ignore: cast_nullable_to_non_nullable
as int,fingerprint: null == fingerprint ? _self.fingerprint : fingerprint // ignore: cast_nullable_to_non_nullable
as String,patternId: null == patternId ? _self.patternId : patternId // ignore: cast_nullable_to_non_nullable
as PatternId,supportVerseIds: null == supportVerseIds ? _self._supportVerseIds : supportVerseIds // ignore: cast_nullable_to_non_nullable
as List<String>,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AnswerStatus,
  ));
}


}

/// @nodoc
@JsonSerializable()

class SeriesEvent implements JournalEvent {
  const SeriesEvent({required this.eventId, required this.profileId, required this.deviceId, @UtcDateTimeConverter() required this.occurredAt, required this.corpusVersion, required this.generatorVersion, required this.seriesId, required this.seriesEventType, required this.bookId, required this.level, required this.seriesKind, required this.seriesIndex, this.seed, this.questionCount,  String? $type}): $type = $type ?? 'series';
  factory SeriesEvent.fromJson(Map<String, dynamic> json) => _$SeriesEventFromJson(json);

@override final  String eventId;
@override final  String profileId;
@override final  String deviceId;
@override@UtcDateTimeConverter() final  DateTime occurredAt;
@override final  String corpusVersion;
@override final  String generatorVersion;
 final  String seriesId;
 final  SeriesEventType seriesEventType;
 final  String bookId;
 final  int level;
 final  SeriesKind seriesKind;
 final  int seriesIndex;
/// La graine, pour `started` seulement.
 final  int? seed;
/// Le nombre de questions de la série, pour `started` seulement : une
/// série n'est validée que si toutes ont reçu une réponse, et son score
/// est divisé par ce nombre (PROG-06, LUM-072).
 final  int? questionCount;

@JsonKey(name: 'type')
final String $type;


/// Create a copy of JournalEvent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SeriesEventCopyWith<SeriesEvent> get copyWith => _$SeriesEventCopyWithImpl<SeriesEvent>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SeriesEventToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SeriesEvent&&(identical(other.eventId, eventId) || other.eventId == eventId)&&(identical(other.profileId, profileId) || other.profileId == profileId)&&(identical(other.deviceId, deviceId) || other.deviceId == deviceId)&&(identical(other.occurredAt, occurredAt) || other.occurredAt == occurredAt)&&(identical(other.corpusVersion, corpusVersion) || other.corpusVersion == corpusVersion)&&(identical(other.generatorVersion, generatorVersion) || other.generatorVersion == generatorVersion)&&(identical(other.seriesId, seriesId) || other.seriesId == seriesId)&&(identical(other.seriesEventType, seriesEventType) || other.seriesEventType == seriesEventType)&&(identical(other.bookId, bookId) || other.bookId == bookId)&&(identical(other.level, level) || other.level == level)&&(identical(other.seriesKind, seriesKind) || other.seriesKind == seriesKind)&&(identical(other.seriesIndex, seriesIndex) || other.seriesIndex == seriesIndex)&&(identical(other.seed, seed) || other.seed == seed)&&(identical(other.questionCount, questionCount) || other.questionCount == questionCount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,eventId,profileId,deviceId,occurredAt,corpusVersion,generatorVersion,seriesId,seriesEventType,bookId,level,seriesKind,seriesIndex,seed,questionCount);
}

@override
String toString() {
    return 'JournalEvent.series(eventId: $eventId, profileId: $profileId, deviceId: $deviceId, occurredAt: $occurredAt, corpusVersion: $corpusVersion, generatorVersion: $generatorVersion, seriesId: $seriesId, seriesEventType: $seriesEventType, bookId: $bookId, level: $level, seriesKind: $seriesKind, seriesIndex: $seriesIndex, seed: $seed, questionCount: $questionCount)';
}


}

/// @nodoc
abstract mixin class $SeriesEventCopyWith<$Res> implements $JournalEventCopyWith<$Res> {
  factory $SeriesEventCopyWith(SeriesEvent value, $Res Function(SeriesEvent) _then) = _$SeriesEventCopyWithImpl;
@override @useResult
$Res call({
 String eventId, String profileId, String deviceId,@UtcDateTimeConverter() DateTime occurredAt, String corpusVersion, String generatorVersion, String seriesId, SeriesEventType seriesEventType, String bookId, int level, SeriesKind seriesKind, int seriesIndex, int? seed, int? questionCount
});




}
/// @nodoc
class _$SeriesEventCopyWithImpl<$Res>
    implements $SeriesEventCopyWith<$Res> {
  _$SeriesEventCopyWithImpl(this._self, this._then);

  final SeriesEvent _self;
  final $Res Function(SeriesEvent) _then;

/// Create a copy of JournalEvent
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? eventId = null,Object? profileId = null,Object? deviceId = null,Object? occurredAt = null,Object? corpusVersion = null,Object? generatorVersion = null,Object? seriesId = null,Object? seriesEventType = null,Object? bookId = null,Object? level = null,Object? seriesKind = null,Object? seriesIndex = null,Object? seed = freezed,Object? questionCount = freezed,}) {
  return _then(SeriesEvent(
eventId: null == eventId ? _self.eventId : eventId // ignore: cast_nullable_to_non_nullable
as String,profileId: null == profileId ? _self.profileId : profileId // ignore: cast_nullable_to_non_nullable
as String,deviceId: null == deviceId ? _self.deviceId : deviceId // ignore: cast_nullable_to_non_nullable
as String,occurredAt: null == occurredAt ? _self.occurredAt : occurredAt // ignore: cast_nullable_to_non_nullable
as DateTime,corpusVersion: null == corpusVersion ? _self.corpusVersion : corpusVersion // ignore: cast_nullable_to_non_nullable
as String,generatorVersion: null == generatorVersion ? _self.generatorVersion : generatorVersion // ignore: cast_nullable_to_non_nullable
as String,seriesId: null == seriesId ? _self.seriesId : seriesId // ignore: cast_nullable_to_non_nullable
as String,seriesEventType: null == seriesEventType ? _self.seriesEventType : seriesEventType // ignore: cast_nullable_to_non_nullable
as SeriesEventType,bookId: null == bookId ? _self.bookId : bookId // ignore: cast_nullable_to_non_nullable
as String,level: null == level ? _self.level : level // ignore: cast_nullable_to_non_nullable
as int,seriesKind: null == seriesKind ? _self.seriesKind : seriesKind // ignore: cast_nullable_to_non_nullable
as SeriesKind,seriesIndex: null == seriesIndex ? _self.seriesIndex : seriesIndex // ignore: cast_nullable_to_non_nullable
as int,seed: freezed == seed ? _self.seed : seed // ignore: cast_nullable_to_non_nullable
as int?,questionCount: freezed == questionCount ? _self.questionCount : questionCount // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

/// @nodoc
@JsonSerializable()

class MilestoneEvent implements JournalEvent {
  const MilestoneEvent({required this.eventId, required this.profileId, required this.deviceId, @UtcDateTimeConverter() required this.occurredAt, required this.corpusVersion, required this.generatorVersion, required this.bookId, required this.threshold,  String? $type}): $type = $type ?? 'milestone';
  factory MilestoneEvent.fromJson(Map<String, dynamic> json) => _$MilestoneEventFromJson(json);

@override final  String eventId;
@override final  String profileId;
@override final  String deviceId;
@override@UtcDateTimeConverter() final  DateTime occurredAt;
@override final  String corpusVersion;
@override final  String generatorVersion;
 final  String bookId;
/// Le seuil, en pourcentage : 10, 25, 50, 75 ou 100.
 final  int threshold;

@JsonKey(name: 'type')
final String $type;


/// Create a copy of JournalEvent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MilestoneEventCopyWith<MilestoneEvent> get copyWith => _$MilestoneEventCopyWithImpl<MilestoneEvent>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MilestoneEventToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is MilestoneEvent&&(identical(other.eventId, eventId) || other.eventId == eventId)&&(identical(other.profileId, profileId) || other.profileId == profileId)&&(identical(other.deviceId, deviceId) || other.deviceId == deviceId)&&(identical(other.occurredAt, occurredAt) || other.occurredAt == occurredAt)&&(identical(other.corpusVersion, corpusVersion) || other.corpusVersion == corpusVersion)&&(identical(other.generatorVersion, generatorVersion) || other.generatorVersion == generatorVersion)&&(identical(other.bookId, bookId) || other.bookId == bookId)&&(identical(other.threshold, threshold) || other.threshold == threshold));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,eventId,profileId,deviceId,occurredAt,corpusVersion,generatorVersion,bookId,threshold);
}

@override
String toString() {
    return 'JournalEvent.milestone(eventId: $eventId, profileId: $profileId, deviceId: $deviceId, occurredAt: $occurredAt, corpusVersion: $corpusVersion, generatorVersion: $generatorVersion, bookId: $bookId, threshold: $threshold)';
}


}

/// @nodoc
abstract mixin class $MilestoneEventCopyWith<$Res> implements $JournalEventCopyWith<$Res> {
  factory $MilestoneEventCopyWith(MilestoneEvent value, $Res Function(MilestoneEvent) _then) = _$MilestoneEventCopyWithImpl;
@override @useResult
$Res call({
 String eventId, String profileId, String deviceId,@UtcDateTimeConverter() DateTime occurredAt, String corpusVersion, String generatorVersion, String bookId, int threshold
});




}
/// @nodoc
class _$MilestoneEventCopyWithImpl<$Res>
    implements $MilestoneEventCopyWith<$Res> {
  _$MilestoneEventCopyWithImpl(this._self, this._then);

  final MilestoneEvent _self;
  final $Res Function(MilestoneEvent) _then;

/// Create a copy of JournalEvent
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? eventId = null,Object? profileId = null,Object? deviceId = null,Object? occurredAt = null,Object? corpusVersion = null,Object? generatorVersion = null,Object? bookId = null,Object? threshold = null,}) {
  return _then(MilestoneEvent(
eventId: null == eventId ? _self.eventId : eventId // ignore: cast_nullable_to_non_nullable
as String,profileId: null == profileId ? _self.profileId : profileId // ignore: cast_nullable_to_non_nullable
as String,deviceId: null == deviceId ? _self.deviceId : deviceId // ignore: cast_nullable_to_non_nullable
as String,occurredAt: null == occurredAt ? _self.occurredAt : occurredAt // ignore: cast_nullable_to_non_nullable
as DateTime,corpusVersion: null == corpusVersion ? _self.corpusVersion : corpusVersion // ignore: cast_nullable_to_non_nullable
as String,generatorVersion: null == generatorVersion ? _self.generatorVersion : generatorVersion // ignore: cast_nullable_to_non_nullable
as String,bookId: null == bookId ? _self.bookId : bookId // ignore: cast_nullable_to_non_nullable
as String,threshold: null == threshold ? _self.threshold : threshold // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc
@JsonSerializable()

class EncouragementShownEvent implements JournalEvent {
  const EncouragementShownEvent({required this.eventId, required this.profileId, required this.deviceId, @UtcDateTimeConverter() required this.occurredAt, required this.corpusVersion, required this.generatorVersion, required this.messageId, required this.trigger,  String? $type}): $type = $type ?? 'encouragement_shown';
  factory EncouragementShownEvent.fromJson(Map<String, dynamic> json) => _$EncouragementShownEventFromJson(json);

@override final  String eventId;
@override final  String profileId;
@override final  String deviceId;
@override@UtcDateTimeConverter() final  DateTime occurredAt;
@override final  String corpusVersion;
@override final  String generatorVersion;
 final  String messageId;
 final  EncouragementTrigger trigger;

@JsonKey(name: 'type')
final String $type;


/// Create a copy of JournalEvent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EncouragementShownEventCopyWith<EncouragementShownEvent> get copyWith => _$EncouragementShownEventCopyWithImpl<EncouragementShownEvent>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$EncouragementShownEventToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is EncouragementShownEvent&&(identical(other.eventId, eventId) || other.eventId == eventId)&&(identical(other.profileId, profileId) || other.profileId == profileId)&&(identical(other.deviceId, deviceId) || other.deviceId == deviceId)&&(identical(other.occurredAt, occurredAt) || other.occurredAt == occurredAt)&&(identical(other.corpusVersion, corpusVersion) || other.corpusVersion == corpusVersion)&&(identical(other.generatorVersion, generatorVersion) || other.generatorVersion == generatorVersion)&&(identical(other.messageId, messageId) || other.messageId == messageId)&&(identical(other.trigger, trigger) || other.trigger == trigger));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,eventId,profileId,deviceId,occurredAt,corpusVersion,generatorVersion,messageId,trigger);
}

@override
String toString() {
    return 'JournalEvent.encouragementShown(eventId: $eventId, profileId: $profileId, deviceId: $deviceId, occurredAt: $occurredAt, corpusVersion: $corpusVersion, generatorVersion: $generatorVersion, messageId: $messageId, trigger: $trigger)';
}


}

/// @nodoc
abstract mixin class $EncouragementShownEventCopyWith<$Res> implements $JournalEventCopyWith<$Res> {
  factory $EncouragementShownEventCopyWith(EncouragementShownEvent value, $Res Function(EncouragementShownEvent) _then) = _$EncouragementShownEventCopyWithImpl;
@override @useResult
$Res call({
 String eventId, String profileId, String deviceId,@UtcDateTimeConverter() DateTime occurredAt, String corpusVersion, String generatorVersion, String messageId, EncouragementTrigger trigger
});




}
/// @nodoc
class _$EncouragementShownEventCopyWithImpl<$Res>
    implements $EncouragementShownEventCopyWith<$Res> {
  _$EncouragementShownEventCopyWithImpl(this._self, this._then);

  final EncouragementShownEvent _self;
  final $Res Function(EncouragementShownEvent) _then;

/// Create a copy of JournalEvent
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? eventId = null,Object? profileId = null,Object? deviceId = null,Object? occurredAt = null,Object? corpusVersion = null,Object? generatorVersion = null,Object? messageId = null,Object? trigger = null,}) {
  return _then(EncouragementShownEvent(
eventId: null == eventId ? _self.eventId : eventId // ignore: cast_nullable_to_non_nullable
as String,profileId: null == profileId ? _self.profileId : profileId // ignore: cast_nullable_to_non_nullable
as String,deviceId: null == deviceId ? _self.deviceId : deviceId // ignore: cast_nullable_to_non_nullable
as String,occurredAt: null == occurredAt ? _self.occurredAt : occurredAt // ignore: cast_nullable_to_non_nullable
as DateTime,corpusVersion: null == corpusVersion ? _self.corpusVersion : corpusVersion // ignore: cast_nullable_to_non_nullable
as String,generatorVersion: null == generatorVersion ? _self.generatorVersion : generatorVersion // ignore: cast_nullable_to_non_nullable
as String,messageId: null == messageId ? _self.messageId : messageId // ignore: cast_nullable_to_non_nullable
as String,trigger: null == trigger ? _self.trigger : trigger // ignore: cast_nullable_to_non_nullable
as EncouragementTrigger,
  ));
}


}

/// @nodoc
@JsonSerializable()

class BookResetEvent implements JournalEvent {
  const BookResetEvent({required this.eventId, required this.profileId, required this.deviceId, @UtcDateTimeConverter() required this.occurredAt, required this.corpusVersion, required this.generatorVersion, required this.bookId,  String? $type}): $type = $type ?? 'book_reset';
  factory BookResetEvent.fromJson(Map<String, dynamic> json) => _$BookResetEventFromJson(json);

@override final  String eventId;
@override final  String profileId;
@override final  String deviceId;
@override@UtcDateTimeConverter() final  DateTime occurredAt;
@override final  String corpusVersion;
@override final  String generatorVersion;
 final  String bookId;

@JsonKey(name: 'type')
final String $type;


/// Create a copy of JournalEvent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BookResetEventCopyWith<BookResetEvent> get copyWith => _$BookResetEventCopyWithImpl<BookResetEvent>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BookResetEventToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is BookResetEvent&&(identical(other.eventId, eventId) || other.eventId == eventId)&&(identical(other.profileId, profileId) || other.profileId == profileId)&&(identical(other.deviceId, deviceId) || other.deviceId == deviceId)&&(identical(other.occurredAt, occurredAt) || other.occurredAt == occurredAt)&&(identical(other.corpusVersion, corpusVersion) || other.corpusVersion == corpusVersion)&&(identical(other.generatorVersion, generatorVersion) || other.generatorVersion == generatorVersion)&&(identical(other.bookId, bookId) || other.bookId == bookId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,eventId,profileId,deviceId,occurredAt,corpusVersion,generatorVersion,bookId);
}

@override
String toString() {
    return 'JournalEvent.bookReset(eventId: $eventId, profileId: $profileId, deviceId: $deviceId, occurredAt: $occurredAt, corpusVersion: $corpusVersion, generatorVersion: $generatorVersion, bookId: $bookId)';
}


}

/// @nodoc
abstract mixin class $BookResetEventCopyWith<$Res> implements $JournalEventCopyWith<$Res> {
  factory $BookResetEventCopyWith(BookResetEvent value, $Res Function(BookResetEvent) _then) = _$BookResetEventCopyWithImpl;
@override @useResult
$Res call({
 String eventId, String profileId, String deviceId,@UtcDateTimeConverter() DateTime occurredAt, String corpusVersion, String generatorVersion, String bookId
});




}
/// @nodoc
class _$BookResetEventCopyWithImpl<$Res>
    implements $BookResetEventCopyWith<$Res> {
  _$BookResetEventCopyWithImpl(this._self, this._then);

  final BookResetEvent _self;
  final $Res Function(BookResetEvent) _then;

/// Create a copy of JournalEvent
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? eventId = null,Object? profileId = null,Object? deviceId = null,Object? occurredAt = null,Object? corpusVersion = null,Object? generatorVersion = null,Object? bookId = null,}) {
  return _then(BookResetEvent(
eventId: null == eventId ? _self.eventId : eventId // ignore: cast_nullable_to_non_nullable
as String,profileId: null == profileId ? _self.profileId : profileId // ignore: cast_nullable_to_non_nullable
as String,deviceId: null == deviceId ? _self.deviceId : deviceId // ignore: cast_nullable_to_non_nullable
as String,occurredAt: null == occurredAt ? _self.occurredAt : occurredAt // ignore: cast_nullable_to_non_nullable
as DateTime,corpusVersion: null == corpusVersion ? _self.corpusVersion : corpusVersion // ignore: cast_nullable_to_non_nullable
as String,generatorVersion: null == generatorVersion ? _self.generatorVersion : generatorVersion // ignore: cast_nullable_to_non_nullable
as String,bookId: null == bookId ? _self.bookId : bookId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
