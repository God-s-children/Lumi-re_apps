// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'corpus.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Category {

 String get id; String get name; Testament get testament;/// Ordre d'affichage, à partir de 1.
 int get rank;
/// Create a copy of Category
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CategoryCopyWith<Category> get copyWith => _$CategoryCopyWithImpl<Category>(this as Category, _$identity);

  /// Serializes this Category to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Category;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Category&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.testament, _this.testament) || other.testament == _this.testament)&&(identical(other.rank, _this.rank) || other.rank == _this.rank));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Category;
  return Object.hash(runtimeType,_this.id,_this.name,_this.testament,_this.rank);
}

@override
String toString() {
  final _this = this as Category;
  return 'Category(id: ${_this.id}, name: ${_this.name}, testament: ${_this.testament}, rank: ${_this.rank})';
}


}

/// @nodoc
abstract mixin class $CategoryCopyWith<$Res>  {
  factory $CategoryCopyWith(Category value, $Res Function(Category) _then) = _$CategoryCopyWithImpl;
@useResult
$Res call({
 String id, String name, Testament testament, int rank
});




}
/// @nodoc
class _$CategoryCopyWithImpl<$Res>
    implements $CategoryCopyWith<$Res> {
  _$CategoryCopyWithImpl(this._self, this._then);

  final Category _self;
  final $Res Function(Category) _then;

/// Create a copy of Category
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? testament = null,Object? rank = null,}) {
  return _then(Category(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,testament: null == testament ? _self.testament : testament // ignore: cast_nullable_to_non_nullable
as Testament,rank: null == rank ? _self.rank : rank // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [Category].
extension CategoryPatterns on Category {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Category value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Category() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Category value)  $default,){
final _that = this;
switch (_that) {
case _Category():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Category value)?  $default,){
final _that = this;
switch (_that) {
case _Category() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  Testament testament,  int rank)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Category() when $default != null:
return $default(_that.id,_that.name,_that.testament,_that.rank);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  Testament testament,  int rank)  $default,) {final _that = this;
switch (_that) {
case _Category():
return $default(_that.id,_that.name,_that.testament,_that.rank);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  Testament testament,  int rank)?  $default,) {final _that = this;
switch (_that) {
case _Category() when $default != null:
return $default(_that.id,_that.name,_that.testament,_that.rank);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Category implements Category {
  const _Category({required this.id, required this.name, required this.testament, required this.rank});
  factory _Category.fromJson(Map<String, dynamic> json) => _$CategoryFromJson(json);

@override final  String id;
@override final  String name;
@override final  Testament testament;
/// Ordre d'affichage, à partir de 1.
@override final  int rank;

/// Create a copy of Category
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CategoryCopyWith<_Category> get copyWith => __$CategoryCopyWithImpl<_Category>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CategoryToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Category&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.testament, testament) || other.testament == testament)&&(identical(other.rank, rank) || other.rank == rank));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,testament,rank);
}

@override
String toString() {
    return 'Category(id: $id, name: $name, testament: $testament, rank: $rank)';
}


}

/// @nodoc
abstract mixin class _$CategoryCopyWith<$Res> implements $CategoryCopyWith<$Res> {
  factory _$CategoryCopyWith(_Category value, $Res Function(_Category) _then) = __$CategoryCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, Testament testament, int rank
});




}
/// @nodoc
class __$CategoryCopyWithImpl<$Res>
    implements _$CategoryCopyWith<$Res> {
  __$CategoryCopyWithImpl(this._self, this._then);

  final _Category _self;
  final $Res Function(_Category) _then;

/// Create a copy of Category
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? testament = null,Object? rank = null,}) {
  return _then(_Category(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,testament: null == testament ? _self.testament : testament // ignore: cast_nullable_to_non_nullable
as Testament,rank: null == rank ? _self.rank : rank // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$Book {

/// Code OSIS, par exemple `Mark`.
 String get id;/// Rang canonique, de 1 à 66.
 int get rank;/// Nom court de la Segond, par exemple « Marc ».
 String get shortName;/// Nom long de la Segond, par exemple « Évangile selon Marc ».
 String get longName;/// « l'Évangile selon Marc », pour les encouragements.
 String get nominalForm;/// « de l'Évangile selon Marc », pour les encouragements.
 String get genitiveForm; Testament get testament; String get categoryId; int get chapterCount;/// Nombre de niveaux, de 1 à 10 (ANN-ALLOC-1).
 int get levelCount;/// Vrai si le livre est annoté à la main (palier B) : les patrons
/// `who`, `episode`, `order` et `trueFalse` deviennent possibles.
 bool get hasTierB;
/// Create a copy of Book
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BookCopyWith<Book> get copyWith => _$BookCopyWithImpl<Book>(this as Book, _$identity);

  /// Serializes this Book to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Book;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Book&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.rank, _this.rank) || other.rank == _this.rank)&&(identical(other.shortName, _this.shortName) || other.shortName == _this.shortName)&&(identical(other.longName, _this.longName) || other.longName == _this.longName)&&(identical(other.nominalForm, _this.nominalForm) || other.nominalForm == _this.nominalForm)&&(identical(other.genitiveForm, _this.genitiveForm) || other.genitiveForm == _this.genitiveForm)&&(identical(other.testament, _this.testament) || other.testament == _this.testament)&&(identical(other.categoryId, _this.categoryId) || other.categoryId == _this.categoryId)&&(identical(other.chapterCount, _this.chapterCount) || other.chapterCount == _this.chapterCount)&&(identical(other.levelCount, _this.levelCount) || other.levelCount == _this.levelCount)&&(identical(other.hasTierB, _this.hasTierB) || other.hasTierB == _this.hasTierB));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Book;
  return Object.hash(runtimeType,_this.id,_this.rank,_this.shortName,_this.longName,_this.nominalForm,_this.genitiveForm,_this.testament,_this.categoryId,_this.chapterCount,_this.levelCount,_this.hasTierB);
}

@override
String toString() {
  final _this = this as Book;
  return 'Book(id: ${_this.id}, rank: ${_this.rank}, shortName: ${_this.shortName}, longName: ${_this.longName}, nominalForm: ${_this.nominalForm}, genitiveForm: ${_this.genitiveForm}, testament: ${_this.testament}, categoryId: ${_this.categoryId}, chapterCount: ${_this.chapterCount}, levelCount: ${_this.levelCount}, hasTierB: ${_this.hasTierB})';
}


}

/// @nodoc
abstract mixin class $BookCopyWith<$Res>  {
  factory $BookCopyWith(Book value, $Res Function(Book) _then) = _$BookCopyWithImpl;
@useResult
$Res call({
 String id, int rank, String shortName, String longName, String nominalForm, String genitiveForm, Testament testament, String categoryId, int chapterCount, int levelCount, bool hasTierB
});




}
/// @nodoc
class _$BookCopyWithImpl<$Res>
    implements $BookCopyWith<$Res> {
  _$BookCopyWithImpl(this._self, this._then);

  final Book _self;
  final $Res Function(Book) _then;

/// Create a copy of Book
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? rank = null,Object? shortName = null,Object? longName = null,Object? nominalForm = null,Object? genitiveForm = null,Object? testament = null,Object? categoryId = null,Object? chapterCount = null,Object? levelCount = null,Object? hasTierB = null,}) {
  return _then(Book(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,rank: null == rank ? _self.rank : rank // ignore: cast_nullable_to_non_nullable
as int,shortName: null == shortName ? _self.shortName : shortName // ignore: cast_nullable_to_non_nullable
as String,longName: null == longName ? _self.longName : longName // ignore: cast_nullable_to_non_nullable
as String,nominalForm: null == nominalForm ? _self.nominalForm : nominalForm // ignore: cast_nullable_to_non_nullable
as String,genitiveForm: null == genitiveForm ? _self.genitiveForm : genitiveForm // ignore: cast_nullable_to_non_nullable
as String,testament: null == testament ? _self.testament : testament // ignore: cast_nullable_to_non_nullable
as Testament,categoryId: null == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String,chapterCount: null == chapterCount ? _self.chapterCount : chapterCount // ignore: cast_nullable_to_non_nullable
as int,levelCount: null == levelCount ? _self.levelCount : levelCount // ignore: cast_nullable_to_non_nullable
as int,hasTierB: null == hasTierB ? _self.hasTierB : hasTierB // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [Book].
extension BookPatterns on Book {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Book value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Book() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Book value)  $default,){
final _that = this;
switch (_that) {
case _Book():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Book value)?  $default,){
final _that = this;
switch (_that) {
case _Book() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  int rank,  String shortName,  String longName,  String nominalForm,  String genitiveForm,  Testament testament,  String categoryId,  int chapterCount,  int levelCount,  bool hasTierB)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Book() when $default != null:
return $default(_that.id,_that.rank,_that.shortName,_that.longName,_that.nominalForm,_that.genitiveForm,_that.testament,_that.categoryId,_that.chapterCount,_that.levelCount,_that.hasTierB);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  int rank,  String shortName,  String longName,  String nominalForm,  String genitiveForm,  Testament testament,  String categoryId,  int chapterCount,  int levelCount,  bool hasTierB)  $default,) {final _that = this;
switch (_that) {
case _Book():
return $default(_that.id,_that.rank,_that.shortName,_that.longName,_that.nominalForm,_that.genitiveForm,_that.testament,_that.categoryId,_that.chapterCount,_that.levelCount,_that.hasTierB);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  int rank,  String shortName,  String longName,  String nominalForm,  String genitiveForm,  Testament testament,  String categoryId,  int chapterCount,  int levelCount,  bool hasTierB)?  $default,) {final _that = this;
switch (_that) {
case _Book() when $default != null:
return $default(_that.id,_that.rank,_that.shortName,_that.longName,_that.nominalForm,_that.genitiveForm,_that.testament,_that.categoryId,_that.chapterCount,_that.levelCount,_that.hasTierB);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Book implements Book {
  const _Book({required this.id, required this.rank, required this.shortName, required this.longName, required this.nominalForm, required this.genitiveForm, required this.testament, required this.categoryId, required this.chapterCount, required this.levelCount, this.hasTierB = false});
  factory _Book.fromJson(Map<String, dynamic> json) => _$BookFromJson(json);

/// Code OSIS, par exemple `Mark`.
@override final  String id;
/// Rang canonique, de 1 à 66.
@override final  int rank;
/// Nom court de la Segond, par exemple « Marc ».
@override final  String shortName;
/// Nom long de la Segond, par exemple « Évangile selon Marc ».
@override final  String longName;
/// « l'Évangile selon Marc », pour les encouragements.
@override final  String nominalForm;
/// « de l'Évangile selon Marc », pour les encouragements.
@override final  String genitiveForm;
@override final  Testament testament;
@override final  String categoryId;
@override final  int chapterCount;
/// Nombre de niveaux, de 1 à 10 (ANN-ALLOC-1).
@override final  int levelCount;
/// Vrai si le livre est annoté à la main (palier B) : les patrons
/// `who`, `episode`, `order` et `trueFalse` deviennent possibles.
@override@JsonKey() final  bool hasTierB;

/// Create a copy of Book
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BookCopyWith<_Book> get copyWith => __$BookCopyWithImpl<_Book>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BookToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Book&&(identical(other.id, id) || other.id == id)&&(identical(other.rank, rank) || other.rank == rank)&&(identical(other.shortName, shortName) || other.shortName == shortName)&&(identical(other.longName, longName) || other.longName == longName)&&(identical(other.nominalForm, nominalForm) || other.nominalForm == nominalForm)&&(identical(other.genitiveForm, genitiveForm) || other.genitiveForm == genitiveForm)&&(identical(other.testament, testament) || other.testament == testament)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.chapterCount, chapterCount) || other.chapterCount == chapterCount)&&(identical(other.levelCount, levelCount) || other.levelCount == levelCount)&&(identical(other.hasTierB, hasTierB) || other.hasTierB == hasTierB));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,rank,shortName,longName,nominalForm,genitiveForm,testament,categoryId,chapterCount,levelCount,hasTierB);
}

@override
String toString() {
    return 'Book(id: $id, rank: $rank, shortName: $shortName, longName: $longName, nominalForm: $nominalForm, genitiveForm: $genitiveForm, testament: $testament, categoryId: $categoryId, chapterCount: $chapterCount, levelCount: $levelCount, hasTierB: $hasTierB)';
}


}

/// @nodoc
abstract mixin class _$BookCopyWith<$Res> implements $BookCopyWith<$Res> {
  factory _$BookCopyWith(_Book value, $Res Function(_Book) _then) = __$BookCopyWithImpl;
@override @useResult
$Res call({
 String id, int rank, String shortName, String longName, String nominalForm, String genitiveForm, Testament testament, String categoryId, int chapterCount, int levelCount, bool hasTierB
});




}
/// @nodoc
class __$BookCopyWithImpl<$Res>
    implements _$BookCopyWith<$Res> {
  __$BookCopyWithImpl(this._self, this._then);

  final _Book _self;
  final $Res Function(_Book) _then;

/// Create a copy of Book
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? rank = null,Object? shortName = null,Object? longName = null,Object? nominalForm = null,Object? genitiveForm = null,Object? testament = null,Object? categoryId = null,Object? chapterCount = null,Object? levelCount = null,Object? hasTierB = null,}) {
  return _then(_Book(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,rank: null == rank ? _self.rank : rank // ignore: cast_nullable_to_non_nullable
as int,shortName: null == shortName ? _self.shortName : shortName // ignore: cast_nullable_to_non_nullable
as String,longName: null == longName ? _self.longName : longName // ignore: cast_nullable_to_non_nullable
as String,nominalForm: null == nominalForm ? _self.nominalForm : nominalForm // ignore: cast_nullable_to_non_nullable
as String,genitiveForm: null == genitiveForm ? _self.genitiveForm : genitiveForm // ignore: cast_nullable_to_non_nullable
as String,testament: null == testament ? _self.testament : testament // ignore: cast_nullable_to_non_nullable
as Testament,categoryId: null == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String,chapterCount: null == chapterCount ? _self.chapterCount : chapterCount // ignore: cast_nullable_to_non_nullable
as int,levelCount: null == levelCount ? _self.levelCount : levelCount // ignore: cast_nullable_to_non_nullable
as int,hasTierB: null == hasTierB ? _self.hasTierB : hasTierB // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$Chapter {

 String get bookId; int get number; int get verseCount;
/// Create a copy of Chapter
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChapterCopyWith<Chapter> get copyWith => _$ChapterCopyWithImpl<Chapter>(this as Chapter, _$identity);

  /// Serializes this Chapter to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Chapter;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Chapter&&(identical(other.bookId, _this.bookId) || other.bookId == _this.bookId)&&(identical(other.number, _this.number) || other.number == _this.number)&&(identical(other.verseCount, _this.verseCount) || other.verseCount == _this.verseCount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Chapter;
  return Object.hash(runtimeType,_this.bookId,_this.number,_this.verseCount);
}

@override
String toString() {
  final _this = this as Chapter;
  return 'Chapter(bookId: ${_this.bookId}, number: ${_this.number}, verseCount: ${_this.verseCount})';
}


}

/// @nodoc
abstract mixin class $ChapterCopyWith<$Res>  {
  factory $ChapterCopyWith(Chapter value, $Res Function(Chapter) _then) = _$ChapterCopyWithImpl;
@useResult
$Res call({
 String bookId, int number, int verseCount
});




}
/// @nodoc
class _$ChapterCopyWithImpl<$Res>
    implements $ChapterCopyWith<$Res> {
  _$ChapterCopyWithImpl(this._self, this._then);

  final Chapter _self;
  final $Res Function(Chapter) _then;

/// Create a copy of Chapter
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? bookId = null,Object? number = null,Object? verseCount = null,}) {
  return _then(Chapter(
bookId: null == bookId ? _self.bookId : bookId // ignore: cast_nullable_to_non_nullable
as String,number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as int,verseCount: null == verseCount ? _self.verseCount : verseCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [Chapter].
extension ChapterPatterns on Chapter {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Chapter value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Chapter() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Chapter value)  $default,){
final _that = this;
switch (_that) {
case _Chapter():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Chapter value)?  $default,){
final _that = this;
switch (_that) {
case _Chapter() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String bookId,  int number,  int verseCount)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Chapter() when $default != null:
return $default(_that.bookId,_that.number,_that.verseCount);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String bookId,  int number,  int verseCount)  $default,) {final _that = this;
switch (_that) {
case _Chapter():
return $default(_that.bookId,_that.number,_that.verseCount);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String bookId,  int number,  int verseCount)?  $default,) {final _that = this;
switch (_that) {
case _Chapter() when $default != null:
return $default(_that.bookId,_that.number,_that.verseCount);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Chapter implements Chapter {
  const _Chapter({required this.bookId, required this.number, required this.verseCount});
  factory _Chapter.fromJson(Map<String, dynamic> json) => _$ChapterFromJson(json);

@override final  String bookId;
@override final  int number;
@override final  int verseCount;

/// Create a copy of Chapter
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ChapterCopyWith<_Chapter> get copyWith => __$ChapterCopyWithImpl<_Chapter>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ChapterToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Chapter&&(identical(other.bookId, bookId) || other.bookId == bookId)&&(identical(other.number, number) || other.number == number)&&(identical(other.verseCount, verseCount) || other.verseCount == verseCount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,bookId,number,verseCount);
}

@override
String toString() {
    return 'Chapter(bookId: $bookId, number: $number, verseCount: $verseCount)';
}


}

/// @nodoc
abstract mixin class _$ChapterCopyWith<$Res> implements $ChapterCopyWith<$Res> {
  factory _$ChapterCopyWith(_Chapter value, $Res Function(_Chapter) _then) = __$ChapterCopyWithImpl;
@override @useResult
$Res call({
 String bookId, int number, int verseCount
});




}
/// @nodoc
class __$ChapterCopyWithImpl<$Res>
    implements _$ChapterCopyWith<$Res> {
  __$ChapterCopyWithImpl(this._self, this._then);

  final _Chapter _self;
  final $Res Function(_Chapter) _then;

/// Create a copy of Chapter
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? bookId = null,Object? number = null,Object? verseCount = null,}) {
  return _then(_Chapter(
bookId: null == bookId ? _self.bookId : bookId // ignore: cast_nullable_to_non_nullable
as String,number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as int,verseCount: null == verseCount ? _self.verseCount : verseCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$Verse {

/// Identifiant stable `Livre.chapitre.verset`, par exemple `Mark.4.39`
/// (LUM-012).
 String get id; String get bookId; int get chapter; int get number;/// Texte affiché, en NFC, exactement celui de la Segond 1910.
 String get text;/// Texte normalisé (VAL-01), pour les comparaisons.
 String get normalizedText;
/// Create a copy of Verse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$VerseCopyWith<Verse> get copyWith => _$VerseCopyWithImpl<Verse>(this as Verse, _$identity);

  /// Serializes this Verse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Verse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Verse&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.bookId, _this.bookId) || other.bookId == _this.bookId)&&(identical(other.chapter, _this.chapter) || other.chapter == _this.chapter)&&(identical(other.number, _this.number) || other.number == _this.number)&&(identical(other.text, _this.text) || other.text == _this.text)&&(identical(other.normalizedText, _this.normalizedText) || other.normalizedText == _this.normalizedText));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Verse;
  return Object.hash(runtimeType,_this.id,_this.bookId,_this.chapter,_this.number,_this.text,_this.normalizedText);
}

@override
String toString() {
  final _this = this as Verse;
  return 'Verse(id: ${_this.id}, bookId: ${_this.bookId}, chapter: ${_this.chapter}, number: ${_this.number}, text: ${_this.text}, normalizedText: ${_this.normalizedText})';
}


}

/// @nodoc
abstract mixin class $VerseCopyWith<$Res>  {
  factory $VerseCopyWith(Verse value, $Res Function(Verse) _then) = _$VerseCopyWithImpl;
@useResult
$Res call({
 String id, String bookId, int chapter, int number, String text, String normalizedText
});




}
/// @nodoc
class _$VerseCopyWithImpl<$Res>
    implements $VerseCopyWith<$Res> {
  _$VerseCopyWithImpl(this._self, this._then);

  final Verse _self;
  final $Res Function(Verse) _then;

/// Create a copy of Verse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? bookId = null,Object? chapter = null,Object? number = null,Object? text = null,Object? normalizedText = null,}) {
  return _then(Verse(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,bookId: null == bookId ? _self.bookId : bookId // ignore: cast_nullable_to_non_nullable
as String,chapter: null == chapter ? _self.chapter : chapter // ignore: cast_nullable_to_non_nullable
as int,number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as int,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,normalizedText: null == normalizedText ? _self.normalizedText : normalizedText // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [Verse].
extension VersePatterns on Verse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Verse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Verse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Verse value)  $default,){
final _that = this;
switch (_that) {
case _Verse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Verse value)?  $default,){
final _that = this;
switch (_that) {
case _Verse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String bookId,  int chapter,  int number,  String text,  String normalizedText)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Verse() when $default != null:
return $default(_that.id,_that.bookId,_that.chapter,_that.number,_that.text,_that.normalizedText);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String bookId,  int chapter,  int number,  String text,  String normalizedText)  $default,) {final _that = this;
switch (_that) {
case _Verse():
return $default(_that.id,_that.bookId,_that.chapter,_that.number,_that.text,_that.normalizedText);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String bookId,  int chapter,  int number,  String text,  String normalizedText)?  $default,) {final _that = this;
switch (_that) {
case _Verse() when $default != null:
return $default(_that.id,_that.bookId,_that.chapter,_that.number,_that.text,_that.normalizedText);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Verse implements Verse {
  const _Verse({required this.id, required this.bookId, required this.chapter, required this.number, required this.text, required this.normalizedText});
  factory _Verse.fromJson(Map<String, dynamic> json) => _$VerseFromJson(json);

/// Identifiant stable `Livre.chapitre.verset`, par exemple `Mark.4.39`
/// (LUM-012).
@override final  String id;
@override final  String bookId;
@override final  int chapter;
@override final  int number;
/// Texte affiché, en NFC, exactement celui de la Segond 1910.
@override final  String text;
/// Texte normalisé (VAL-01), pour les comparaisons.
@override final  String normalizedText;

/// Create a copy of Verse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$VerseCopyWith<_Verse> get copyWith => __$VerseCopyWithImpl<_Verse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$VerseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Verse&&(identical(other.id, id) || other.id == id)&&(identical(other.bookId, bookId) || other.bookId == bookId)&&(identical(other.chapter, chapter) || other.chapter == chapter)&&(identical(other.number, number) || other.number == number)&&(identical(other.text, text) || other.text == text)&&(identical(other.normalizedText, normalizedText) || other.normalizedText == normalizedText));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,bookId,chapter,number,text,normalizedText);
}

@override
String toString() {
    return 'Verse(id: $id, bookId: $bookId, chapter: $chapter, number: $number, text: $text, normalizedText: $normalizedText)';
}


}

/// @nodoc
abstract mixin class _$VerseCopyWith<$Res> implements $VerseCopyWith<$Res> {
  factory _$VerseCopyWith(_Verse value, $Res Function(_Verse) _then) = __$VerseCopyWithImpl;
@override @useResult
$Res call({
 String id, String bookId, int chapter, int number, String text, String normalizedText
});




}
/// @nodoc
class __$VerseCopyWithImpl<$Res>
    implements _$VerseCopyWith<$Res> {
  __$VerseCopyWithImpl(this._self, this._then);

  final _Verse _self;
  final $Res Function(_Verse) _then;

/// Create a copy of Verse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? bookId = null,Object? chapter = null,Object? number = null,Object? text = null,Object? normalizedText = null,}) {
  return _then(_Verse(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,bookId: null == bookId ? _self.bookId : bookId // ignore: cast_nullable_to_non_nullable
as String,chapter: null == chapter ? _self.chapter : chapter // ignore: cast_nullable_to_non_nullable
as int,number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as int,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,normalizedText: null == normalizedText ? _self.normalizedText : normalizedText // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$MaskableWord {

/// Position du premier caractère du mot dans `Verse.text`.
 int get start;/// Position du dernier caractère, incluse : le mot est
/// `text.substring(start, end + 1)`.
 int get end; MaskableCategory get category;/// Intérêt du mot pour une question : plus il est élevé, plus le mot
/// est intéressant à masquer (LUM-024, arrondi au centième, de 0 à 3
/// environ).
 double get score;
/// Create a copy of MaskableWord
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MaskableWordCopyWith<MaskableWord> get copyWith => _$MaskableWordCopyWithImpl<MaskableWord>(this as MaskableWord, _$identity);

  /// Serializes this MaskableWord to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as MaskableWord;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MaskableWord&&(identical(other.start, _this.start) || other.start == _this.start)&&(identical(other.end, _this.end) || other.end == _this.end)&&(identical(other.category, _this.category) || other.category == _this.category)&&(identical(other.score, _this.score) || other.score == _this.score));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MaskableWord;
  return Object.hash(runtimeType,_this.start,_this.end,_this.category,_this.score);
}

@override
String toString() {
  final _this = this as MaskableWord;
  return 'MaskableWord(start: ${_this.start}, end: ${_this.end}, category: ${_this.category}, score: ${_this.score})';
}


}

/// @nodoc
abstract mixin class $MaskableWordCopyWith<$Res>  {
  factory $MaskableWordCopyWith(MaskableWord value, $Res Function(MaskableWord) _then) = _$MaskableWordCopyWithImpl;
@useResult
$Res call({
 int start, int end, MaskableCategory category, double score
});




}
/// @nodoc
class _$MaskableWordCopyWithImpl<$Res>
    implements $MaskableWordCopyWith<$Res> {
  _$MaskableWordCopyWithImpl(this._self, this._then);

  final MaskableWord _self;
  final $Res Function(MaskableWord) _then;

/// Create a copy of MaskableWord
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? start = null,Object? end = null,Object? category = null,Object? score = null,}) {
  return _then(MaskableWord(
start: null == start ? _self.start : start // ignore: cast_nullable_to_non_nullable
as int,end: null == end ? _self.end : end // ignore: cast_nullable_to_non_nullable
as int,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as MaskableCategory,score: null == score ? _self.score : score // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// Adds pattern-matching-related methods to [MaskableWord].
extension MaskableWordPatterns on MaskableWord {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MaskableWord value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MaskableWord() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MaskableWord value)  $default,){
final _that = this;
switch (_that) {
case _MaskableWord():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MaskableWord value)?  $default,){
final _that = this;
switch (_that) {
case _MaskableWord() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int start,  int end,  MaskableCategory category,  double score)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MaskableWord() when $default != null:
return $default(_that.start,_that.end,_that.category,_that.score);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int start,  int end,  MaskableCategory category,  double score)  $default,) {final _that = this;
switch (_that) {
case _MaskableWord():
return $default(_that.start,_that.end,_that.category,_that.score);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int start,  int end,  MaskableCategory category,  double score)?  $default,) {final _that = this;
switch (_that) {
case _MaskableWord() when $default != null:
return $default(_that.start,_that.end,_that.category,_that.score);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _MaskableWord implements MaskableWord {
  const _MaskableWord({required this.start, required this.end, required this.category, required this.score});
  factory _MaskableWord.fromJson(Map<String, dynamic> json) => _$MaskableWordFromJson(json);

/// Position du premier caractère du mot dans `Verse.text`.
@override final  int start;
/// Position du dernier caractère, incluse : le mot est
/// `text.substring(start, end + 1)`.
@override final  int end;
@override final  MaskableCategory category;
/// Intérêt du mot pour une question : plus il est élevé, plus le mot
/// est intéressant à masquer (LUM-024, arrondi au centième, de 0 à 3
/// environ).
@override final  double score;

/// Create a copy of MaskableWord
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MaskableWordCopyWith<_MaskableWord> get copyWith => __$MaskableWordCopyWithImpl<_MaskableWord>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MaskableWordToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MaskableWord&&(identical(other.start, start) || other.start == start)&&(identical(other.end, end) || other.end == end)&&(identical(other.category, category) || other.category == category)&&(identical(other.score, score) || other.score == score));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,start,end,category,score);
}

@override
String toString() {
    return 'MaskableWord(start: $start, end: $end, category: $category, score: $score)';
}


}

/// @nodoc
abstract mixin class _$MaskableWordCopyWith<$Res> implements $MaskableWordCopyWith<$Res> {
  factory _$MaskableWordCopyWith(_MaskableWord value, $Res Function(_MaskableWord) _then) = __$MaskableWordCopyWithImpl;
@override @useResult
$Res call({
 int start, int end, MaskableCategory category, double score
});




}
/// @nodoc
class __$MaskableWordCopyWithImpl<$Res>
    implements _$MaskableWordCopyWith<$Res> {
  __$MaskableWordCopyWithImpl(this._self, this._then);

  final _MaskableWord _self;
  final $Res Function(_MaskableWord) _then;

/// Create a copy of MaskableWord
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? start = null,Object? end = null,Object? category = null,Object? score = null,}) {
  return _then(_MaskableWord(
start: null == start ? _self.start : start // ignore: cast_nullable_to_non_nullable
as int,end: null == end ? _self.end : end // ignore: cast_nullable_to_non_nullable
as int,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as MaskableCategory,score: null == score ? _self.score : score // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}


/// @nodoc
mixin _$VerseAnnotation {

 String get verseId; bool get eligible;/// Raison de l'exclusion d'un verset non éligible (`trop_court`…).
 String? get exclusionReason;/// Mots masquables, du plus intéressant au moins intéressant.
 List<MaskableWord> get maskableWords;/// Notoriété, de 0 à 1 (LUM-025).
 double get notoriety;/// Difficulté, de 0 à 1 (LUM-026).
 double get difficulty;/// Niveau alloué ; `null` si le verset n'est pas éligible.
 int? get level;/// Vrai si le verset peut être mal compris sans son contexte : il est
/// toujours affiché avec des versets voisins (GEN-07).
 bool get sensitiveOutOfContext;/// Vrai si le verset convient aussi au titre d'un autre épisode : il ne
/// sert jamais à « De quel épisode ? » (LUM-110).
 bool get excludedFromEpisode;
/// Create a copy of VerseAnnotation
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$VerseAnnotationCopyWith<VerseAnnotation> get copyWith => _$VerseAnnotationCopyWithImpl<VerseAnnotation>(this as VerseAnnotation, _$identity);

  /// Serializes this VerseAnnotation to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as VerseAnnotation;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is VerseAnnotation&&(identical(other.verseId, _this.verseId) || other.verseId == _this.verseId)&&(identical(other.eligible, _this.eligible) || other.eligible == _this.eligible)&&(identical(other.exclusionReason, _this.exclusionReason) || other.exclusionReason == _this.exclusionReason)&&const DeepCollectionEquality().equals(other.maskableWords, _this.maskableWords)&&(identical(other.notoriety, _this.notoriety) || other.notoriety == _this.notoriety)&&(identical(other.difficulty, _this.difficulty) || other.difficulty == _this.difficulty)&&(identical(other.level, _this.level) || other.level == _this.level)&&(identical(other.sensitiveOutOfContext, _this.sensitiveOutOfContext) || other.sensitiveOutOfContext == _this.sensitiveOutOfContext)&&(identical(other.excludedFromEpisode, _this.excludedFromEpisode) || other.excludedFromEpisode == _this.excludedFromEpisode));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as VerseAnnotation;
  return Object.hash(runtimeType,_this.verseId,_this.eligible,_this.exclusionReason,const DeepCollectionEquality().hash(_this.maskableWords),_this.notoriety,_this.difficulty,_this.level,_this.sensitiveOutOfContext,_this.excludedFromEpisode);
}

@override
String toString() {
  final _this = this as VerseAnnotation;
  return 'VerseAnnotation(verseId: ${_this.verseId}, eligible: ${_this.eligible}, exclusionReason: ${_this.exclusionReason}, maskableWords: ${_this.maskableWords}, notoriety: ${_this.notoriety}, difficulty: ${_this.difficulty}, level: ${_this.level}, sensitiveOutOfContext: ${_this.sensitiveOutOfContext}, excludedFromEpisode: ${_this.excludedFromEpisode})';
}


}

/// @nodoc
abstract mixin class $VerseAnnotationCopyWith<$Res>  {
  factory $VerseAnnotationCopyWith(VerseAnnotation value, $Res Function(VerseAnnotation) _then) = _$VerseAnnotationCopyWithImpl;
@useResult
$Res call({
 String verseId, bool eligible, String? exclusionReason, List<MaskableWord> maskableWords, double notoriety, double difficulty, int? level, bool sensitiveOutOfContext, bool excludedFromEpisode
});




}
/// @nodoc
class _$VerseAnnotationCopyWithImpl<$Res>
    implements $VerseAnnotationCopyWith<$Res> {
  _$VerseAnnotationCopyWithImpl(this._self, this._then);

  final VerseAnnotation _self;
  final $Res Function(VerseAnnotation) _then;

/// Create a copy of VerseAnnotation
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? verseId = null,Object? eligible = null,Object? exclusionReason = freezed,Object? maskableWords = null,Object? notoriety = null,Object? difficulty = null,Object? level = freezed,Object? sensitiveOutOfContext = null,Object? excludedFromEpisode = null,}) {
  return _then(VerseAnnotation(
verseId: null == verseId ? _self.verseId : verseId // ignore: cast_nullable_to_non_nullable
as String,eligible: null == eligible ? _self.eligible : eligible // ignore: cast_nullable_to_non_nullable
as bool,exclusionReason: freezed == exclusionReason ? _self.exclusionReason : exclusionReason // ignore: cast_nullable_to_non_nullable
as String?,maskableWords: null == maskableWords ? _self.maskableWords : maskableWords // ignore: cast_nullable_to_non_nullable
as List<MaskableWord>,notoriety: null == notoriety ? _self.notoriety : notoriety // ignore: cast_nullable_to_non_nullable
as double,difficulty: null == difficulty ? _self.difficulty : difficulty // ignore: cast_nullable_to_non_nullable
as double,level: freezed == level ? _self.level : level // ignore: cast_nullable_to_non_nullable
as int?,sensitiveOutOfContext: null == sensitiveOutOfContext ? _self.sensitiveOutOfContext : sensitiveOutOfContext // ignore: cast_nullable_to_non_nullable
as bool,excludedFromEpisode: null == excludedFromEpisode ? _self.excludedFromEpisode : excludedFromEpisode // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [VerseAnnotation].
extension VerseAnnotationPatterns on VerseAnnotation {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _VerseAnnotation value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _VerseAnnotation() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _VerseAnnotation value)  $default,){
final _that = this;
switch (_that) {
case _VerseAnnotation():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _VerseAnnotation value)?  $default,){
final _that = this;
switch (_that) {
case _VerseAnnotation() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String verseId,  bool eligible,  String? exclusionReason,  List<MaskableWord> maskableWords,  double notoriety,  double difficulty,  int? level,  bool sensitiveOutOfContext,  bool excludedFromEpisode)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _VerseAnnotation() when $default != null:
return $default(_that.verseId,_that.eligible,_that.exclusionReason,_that.maskableWords,_that.notoriety,_that.difficulty,_that.level,_that.sensitiveOutOfContext,_that.excludedFromEpisode);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String verseId,  bool eligible,  String? exclusionReason,  List<MaskableWord> maskableWords,  double notoriety,  double difficulty,  int? level,  bool sensitiveOutOfContext,  bool excludedFromEpisode)  $default,) {final _that = this;
switch (_that) {
case _VerseAnnotation():
return $default(_that.verseId,_that.eligible,_that.exclusionReason,_that.maskableWords,_that.notoriety,_that.difficulty,_that.level,_that.sensitiveOutOfContext,_that.excludedFromEpisode);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String verseId,  bool eligible,  String? exclusionReason,  List<MaskableWord> maskableWords,  double notoriety,  double difficulty,  int? level,  bool sensitiveOutOfContext,  bool excludedFromEpisode)?  $default,) {final _that = this;
switch (_that) {
case _VerseAnnotation() when $default != null:
return $default(_that.verseId,_that.eligible,_that.exclusionReason,_that.maskableWords,_that.notoriety,_that.difficulty,_that.level,_that.sensitiveOutOfContext,_that.excludedFromEpisode);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _VerseAnnotation implements VerseAnnotation {
  const _VerseAnnotation({required this.verseId, required this.eligible, this.exclusionReason,  List<MaskableWord> maskableWords = const <MaskableWord>[], required this.notoriety, required this.difficulty, this.level, this.sensitiveOutOfContext = false, this.excludedFromEpisode = false}): _maskableWords = maskableWords;
  factory _VerseAnnotation.fromJson(Map<String, dynamic> json) => _$VerseAnnotationFromJson(json);

@override final  String verseId;
@override final  bool eligible;
/// Raison de l'exclusion d'un verset non éligible (`trop_court`…).
@override final  String? exclusionReason;
/// Mots masquables, du plus intéressant au moins intéressant.
 final  List<MaskableWord> _maskableWords;
/// Mots masquables, du plus intéressant au moins intéressant.
@override@JsonKey() List<MaskableWord> get maskableWords {
  if (_maskableWords is EqualUnmodifiableListView) return _maskableWords;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_maskableWords);
}

/// Notoriété, de 0 à 1 (LUM-025).
@override final  double notoriety;
/// Difficulté, de 0 à 1 (LUM-026).
@override final  double difficulty;
/// Niveau alloué ; `null` si le verset n'est pas éligible.
@override final  int? level;
/// Vrai si le verset peut être mal compris sans son contexte : il est
/// toujours affiché avec des versets voisins (GEN-07).
@override@JsonKey() final  bool sensitiveOutOfContext;
/// Vrai si le verset convient aussi au titre d'un autre épisode : il ne
/// sert jamais à « De quel épisode ? » (LUM-110).
@override@JsonKey() final  bool excludedFromEpisode;

/// Create a copy of VerseAnnotation
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$VerseAnnotationCopyWith<_VerseAnnotation> get copyWith => __$VerseAnnotationCopyWithImpl<_VerseAnnotation>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$VerseAnnotationToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _VerseAnnotation&&(identical(other.verseId, verseId) || other.verseId == verseId)&&(identical(other.eligible, eligible) || other.eligible == eligible)&&(identical(other.exclusionReason, exclusionReason) || other.exclusionReason == exclusionReason)&&const DeepCollectionEquality().equals(other.maskableWords, _maskableWords)&&(identical(other.notoriety, notoriety) || other.notoriety == notoriety)&&(identical(other.difficulty, difficulty) || other.difficulty == difficulty)&&(identical(other.level, level) || other.level == level)&&(identical(other.sensitiveOutOfContext, sensitiveOutOfContext) || other.sensitiveOutOfContext == sensitiveOutOfContext)&&(identical(other.excludedFromEpisode, excludedFromEpisode) || other.excludedFromEpisode == excludedFromEpisode));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,verseId,eligible,exclusionReason,const DeepCollectionEquality().hash(_maskableWords),notoriety,difficulty,level,sensitiveOutOfContext,excludedFromEpisode);
}

@override
String toString() {
    return 'VerseAnnotation(verseId: $verseId, eligible: $eligible, exclusionReason: $exclusionReason, maskableWords: $maskableWords, notoriety: $notoriety, difficulty: $difficulty, level: $level, sensitiveOutOfContext: $sensitiveOutOfContext, excludedFromEpisode: $excludedFromEpisode)';
}


}

/// @nodoc
abstract mixin class _$VerseAnnotationCopyWith<$Res> implements $VerseAnnotationCopyWith<$Res> {
  factory _$VerseAnnotationCopyWith(_VerseAnnotation value, $Res Function(_VerseAnnotation) _then) = __$VerseAnnotationCopyWithImpl;
@override @useResult
$Res call({
 String verseId, bool eligible, String? exclusionReason, List<MaskableWord> maskableWords, double notoriety, double difficulty, int? level, bool sensitiveOutOfContext, bool excludedFromEpisode
});




}
/// @nodoc
class __$VerseAnnotationCopyWithImpl<$Res>
    implements _$VerseAnnotationCopyWith<$Res> {
  __$VerseAnnotationCopyWithImpl(this._self, this._then);

  final _VerseAnnotation _self;
  final $Res Function(_VerseAnnotation) _then;

/// Create a copy of VerseAnnotation
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? verseId = null,Object? eligible = null,Object? exclusionReason = freezed,Object? maskableWords = null,Object? notoriety = null,Object? difficulty = null,Object? level = freezed,Object? sensitiveOutOfContext = null,Object? excludedFromEpisode = null,}) {
  return _then(_VerseAnnotation(
verseId: null == verseId ? _self.verseId : verseId // ignore: cast_nullable_to_non_nullable
as String,eligible: null == eligible ? _self.eligible : eligible // ignore: cast_nullable_to_non_nullable
as bool,exclusionReason: freezed == exclusionReason ? _self.exclusionReason : exclusionReason // ignore: cast_nullable_to_non_nullable
as String?,maskableWords: null == maskableWords ? _self._maskableWords : maskableWords // ignore: cast_nullable_to_non_nullable
as List<MaskableWord>,notoriety: null == notoriety ? _self.notoriety : notoriety // ignore: cast_nullable_to_non_nullable
as double,difficulty: null == difficulty ? _self.difficulty : difficulty // ignore: cast_nullable_to_non_nullable
as double,level: freezed == level ? _self.level : level // ignore: cast_nullable_to_non_nullable
as int?,sensitiveOutOfContext: null == sensitiveOutOfContext ? _self.sensitiveOutOfContext : sensitiveOutOfContext // ignore: cast_nullable_to_non_nullable
as bool,excludedFromEpisode: null == excludedFromEpisode ? _self.excludedFromEpisode : excludedFromEpisode // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$LevelAllocation {

 String get bookId; int get level;/// Ligne de la grille des niveaux (section 9), de 1 à 10.
 int get gridRow; int get verseCount;
/// Create a copy of LevelAllocation
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LevelAllocationCopyWith<LevelAllocation> get copyWith => _$LevelAllocationCopyWithImpl<LevelAllocation>(this as LevelAllocation, _$identity);

  /// Serializes this LevelAllocation to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as LevelAllocation;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LevelAllocation&&(identical(other.bookId, _this.bookId) || other.bookId == _this.bookId)&&(identical(other.level, _this.level) || other.level == _this.level)&&(identical(other.gridRow, _this.gridRow) || other.gridRow == _this.gridRow)&&(identical(other.verseCount, _this.verseCount) || other.verseCount == _this.verseCount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as LevelAllocation;
  return Object.hash(runtimeType,_this.bookId,_this.level,_this.gridRow,_this.verseCount);
}

@override
String toString() {
  final _this = this as LevelAllocation;
  return 'LevelAllocation(bookId: ${_this.bookId}, level: ${_this.level}, gridRow: ${_this.gridRow}, verseCount: ${_this.verseCount})';
}


}

/// @nodoc
abstract mixin class $LevelAllocationCopyWith<$Res>  {
  factory $LevelAllocationCopyWith(LevelAllocation value, $Res Function(LevelAllocation) _then) = _$LevelAllocationCopyWithImpl;
@useResult
$Res call({
 String bookId, int level, int gridRow, int verseCount
});




}
/// @nodoc
class _$LevelAllocationCopyWithImpl<$Res>
    implements $LevelAllocationCopyWith<$Res> {
  _$LevelAllocationCopyWithImpl(this._self, this._then);

  final LevelAllocation _self;
  final $Res Function(LevelAllocation) _then;

/// Create a copy of LevelAllocation
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? bookId = null,Object? level = null,Object? gridRow = null,Object? verseCount = null,}) {
  return _then(LevelAllocation(
bookId: null == bookId ? _self.bookId : bookId // ignore: cast_nullable_to_non_nullable
as String,level: null == level ? _self.level : level // ignore: cast_nullable_to_non_nullable
as int,gridRow: null == gridRow ? _self.gridRow : gridRow // ignore: cast_nullable_to_non_nullable
as int,verseCount: null == verseCount ? _self.verseCount : verseCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [LevelAllocation].
extension LevelAllocationPatterns on LevelAllocation {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LevelAllocation value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LevelAllocation() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LevelAllocation value)  $default,){
final _that = this;
switch (_that) {
case _LevelAllocation():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LevelAllocation value)?  $default,){
final _that = this;
switch (_that) {
case _LevelAllocation() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String bookId,  int level,  int gridRow,  int verseCount)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LevelAllocation() when $default != null:
return $default(_that.bookId,_that.level,_that.gridRow,_that.verseCount);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String bookId,  int level,  int gridRow,  int verseCount)  $default,) {final _that = this;
switch (_that) {
case _LevelAllocation():
return $default(_that.bookId,_that.level,_that.gridRow,_that.verseCount);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String bookId,  int level,  int gridRow,  int verseCount)?  $default,) {final _that = this;
switch (_that) {
case _LevelAllocation() when $default != null:
return $default(_that.bookId,_that.level,_that.gridRow,_that.verseCount);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _LevelAllocation implements LevelAllocation {
  const _LevelAllocation({required this.bookId, required this.level, required this.gridRow, required this.verseCount});
  factory _LevelAllocation.fromJson(Map<String, dynamic> json) => _$LevelAllocationFromJson(json);

@override final  String bookId;
@override final  int level;
/// Ligne de la grille des niveaux (section 9), de 1 à 10.
@override final  int gridRow;
@override final  int verseCount;

/// Create a copy of LevelAllocation
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LevelAllocationCopyWith<_LevelAllocation> get copyWith => __$LevelAllocationCopyWithImpl<_LevelAllocation>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$LevelAllocationToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LevelAllocation&&(identical(other.bookId, bookId) || other.bookId == bookId)&&(identical(other.level, level) || other.level == level)&&(identical(other.gridRow, gridRow) || other.gridRow == gridRow)&&(identical(other.verseCount, verseCount) || other.verseCount == verseCount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,bookId,level,gridRow,verseCount);
}

@override
String toString() {
    return 'LevelAllocation(bookId: $bookId, level: $level, gridRow: $gridRow, verseCount: $verseCount)';
}


}

/// @nodoc
abstract mixin class _$LevelAllocationCopyWith<$Res> implements $LevelAllocationCopyWith<$Res> {
  factory _$LevelAllocationCopyWith(_LevelAllocation value, $Res Function(_LevelAllocation) _then) = __$LevelAllocationCopyWithImpl;
@override @useResult
$Res call({
 String bookId, int level, int gridRow, int verseCount
});




}
/// @nodoc
class __$LevelAllocationCopyWithImpl<$Res>
    implements _$LevelAllocationCopyWith<$Res> {
  __$LevelAllocationCopyWithImpl(this._self, this._then);

  final _LevelAllocation _self;
  final $Res Function(_LevelAllocation) _then;

/// Create a copy of LevelAllocation
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? bookId = null,Object? level = null,Object? gridRow = null,Object? verseCount = null,}) {
  return _then(_LevelAllocation(
bookId: null == bookId ? _self.bookId : bookId // ignore: cast_nullable_to_non_nullable
as String,level: null == level ? _self.level : level // ignore: cast_nullable_to_non_nullable
as int,gridRow: null == gridRow ? _self.gridRow : gridRow // ignore: cast_nullable_to_non_nullable
as int,verseCount: null == verseCount ? _self.verseCount : verseCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$ProperName {

/// Forme normalisée, par exemple `jean`.
 String get normalizedForm;/// Forme de référence, par exemple « Jean ».
 String get canonicalForm;/// Type : personne, lieu, peuple…
 String get type;
/// Create a copy of ProperName
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProperNameCopyWith<ProperName> get copyWith => _$ProperNameCopyWithImpl<ProperName>(this as ProperName, _$identity);

  /// Serializes this ProperName to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ProperName;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProperName&&(identical(other.normalizedForm, _this.normalizedForm) || other.normalizedForm == _this.normalizedForm)&&(identical(other.canonicalForm, _this.canonicalForm) || other.canonicalForm == _this.canonicalForm)&&(identical(other.type, _this.type) || other.type == _this.type));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ProperName;
  return Object.hash(runtimeType,_this.normalizedForm,_this.canonicalForm,_this.type);
}

@override
String toString() {
  final _this = this as ProperName;
  return 'ProperName(normalizedForm: ${_this.normalizedForm}, canonicalForm: ${_this.canonicalForm}, type: ${_this.type})';
}


}

/// @nodoc
abstract mixin class $ProperNameCopyWith<$Res>  {
  factory $ProperNameCopyWith(ProperName value, $Res Function(ProperName) _then) = _$ProperNameCopyWithImpl;
@useResult
$Res call({
 String normalizedForm, String canonicalForm, String type
});




}
/// @nodoc
class _$ProperNameCopyWithImpl<$Res>
    implements $ProperNameCopyWith<$Res> {
  _$ProperNameCopyWithImpl(this._self, this._then);

  final ProperName _self;
  final $Res Function(ProperName) _then;

/// Create a copy of ProperName
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? normalizedForm = null,Object? canonicalForm = null,Object? type = null,}) {
  return _then(ProperName(
normalizedForm: null == normalizedForm ? _self.normalizedForm : normalizedForm // ignore: cast_nullable_to_non_nullable
as String,canonicalForm: null == canonicalForm ? _self.canonicalForm : canonicalForm // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [ProperName].
extension ProperNamePatterns on ProperName {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProperName value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProperName() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProperName value)  $default,){
final _that = this;
switch (_that) {
case _ProperName():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProperName value)?  $default,){
final _that = this;
switch (_that) {
case _ProperName() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String normalizedForm,  String canonicalForm,  String type)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ProperName() when $default != null:
return $default(_that.normalizedForm,_that.canonicalForm,_that.type);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String normalizedForm,  String canonicalForm,  String type)  $default,) {final _that = this;
switch (_that) {
case _ProperName():
return $default(_that.normalizedForm,_that.canonicalForm,_that.type);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String normalizedForm,  String canonicalForm,  String type)?  $default,) {final _that = this;
switch (_that) {
case _ProperName() when $default != null:
return $default(_that.normalizedForm,_that.canonicalForm,_that.type);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ProperName implements ProperName {
  const _ProperName({required this.normalizedForm, required this.canonicalForm, required this.type});
  factory _ProperName.fromJson(Map<String, dynamic> json) => _$ProperNameFromJson(json);

/// Forme normalisée, par exemple `jean`.
@override final  String normalizedForm;
/// Forme de référence, par exemple « Jean ».
@override final  String canonicalForm;
/// Type : personne, lieu, peuple…
@override final  String type;

/// Create a copy of ProperName
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProperNameCopyWith<_ProperName> get copyWith => __$ProperNameCopyWithImpl<_ProperName>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ProperNameToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProperName&&(identical(other.normalizedForm, normalizedForm) || other.normalizedForm == normalizedForm)&&(identical(other.canonicalForm, canonicalForm) || other.canonicalForm == canonicalForm)&&(identical(other.type, type) || other.type == type));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,normalizedForm,canonicalForm,type);
}

@override
String toString() {
    return 'ProperName(normalizedForm: $normalizedForm, canonicalForm: $canonicalForm, type: $type)';
}


}

/// @nodoc
abstract mixin class _$ProperNameCopyWith<$Res> implements $ProperNameCopyWith<$Res> {
  factory _$ProperNameCopyWith(_ProperName value, $Res Function(_ProperName) _then) = __$ProperNameCopyWithImpl;
@override @useResult
$Res call({
 String normalizedForm, String canonicalForm, String type
});




}
/// @nodoc
class __$ProperNameCopyWithImpl<$Res>
    implements _$ProperNameCopyWith<$Res> {
  __$ProperNameCopyWithImpl(this._self, this._then);

  final _ProperName _self;
  final $Res Function(_ProperName) _then;

/// Create a copy of ProperName
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? normalizedForm = null,Object? canonicalForm = null,Object? type = null,}) {
  return _then(_ProperName(
normalizedForm: null == normalizedForm ? _self.normalizedForm : normalizedForm // ignore: cast_nullable_to_non_nullable
as String,canonicalForm: null == canonicalForm ? _self.canonicalForm : canonicalForm // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$CorpusManifest {

 String get corpusVersion;/// Somme SHA-256 de `corpus.sqlite`.
 String get checksum; String get allocationVersion;
/// Create a copy of CorpusManifest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CorpusManifestCopyWith<CorpusManifest> get copyWith => _$CorpusManifestCopyWithImpl<CorpusManifest>(this as CorpusManifest, _$identity);

  /// Serializes this CorpusManifest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CorpusManifest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CorpusManifest&&(identical(other.corpusVersion, _this.corpusVersion) || other.corpusVersion == _this.corpusVersion)&&(identical(other.checksum, _this.checksum) || other.checksum == _this.checksum)&&(identical(other.allocationVersion, _this.allocationVersion) || other.allocationVersion == _this.allocationVersion));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CorpusManifest;
  return Object.hash(runtimeType,_this.corpusVersion,_this.checksum,_this.allocationVersion);
}

@override
String toString() {
  final _this = this as CorpusManifest;
  return 'CorpusManifest(corpusVersion: ${_this.corpusVersion}, checksum: ${_this.checksum}, allocationVersion: ${_this.allocationVersion})';
}


}

/// @nodoc
abstract mixin class $CorpusManifestCopyWith<$Res>  {
  factory $CorpusManifestCopyWith(CorpusManifest value, $Res Function(CorpusManifest) _then) = _$CorpusManifestCopyWithImpl;
@useResult
$Res call({
 String corpusVersion, String checksum, String allocationVersion
});




}
/// @nodoc
class _$CorpusManifestCopyWithImpl<$Res>
    implements $CorpusManifestCopyWith<$Res> {
  _$CorpusManifestCopyWithImpl(this._self, this._then);

  final CorpusManifest _self;
  final $Res Function(CorpusManifest) _then;

/// Create a copy of CorpusManifest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? corpusVersion = null,Object? checksum = null,Object? allocationVersion = null,}) {
  return _then(CorpusManifest(
corpusVersion: null == corpusVersion ? _self.corpusVersion : corpusVersion // ignore: cast_nullable_to_non_nullable
as String,checksum: null == checksum ? _self.checksum : checksum // ignore: cast_nullable_to_non_nullable
as String,allocationVersion: null == allocationVersion ? _self.allocationVersion : allocationVersion // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [CorpusManifest].
extension CorpusManifestPatterns on CorpusManifest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CorpusManifest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CorpusManifest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CorpusManifest value)  $default,){
final _that = this;
switch (_that) {
case _CorpusManifest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CorpusManifest value)?  $default,){
final _that = this;
switch (_that) {
case _CorpusManifest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String corpusVersion,  String checksum,  String allocationVersion)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CorpusManifest() when $default != null:
return $default(_that.corpusVersion,_that.checksum,_that.allocationVersion);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String corpusVersion,  String checksum,  String allocationVersion)  $default,) {final _that = this;
switch (_that) {
case _CorpusManifest():
return $default(_that.corpusVersion,_that.checksum,_that.allocationVersion);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String corpusVersion,  String checksum,  String allocationVersion)?  $default,) {final _that = this;
switch (_that) {
case _CorpusManifest() when $default != null:
return $default(_that.corpusVersion,_that.checksum,_that.allocationVersion);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CorpusManifest implements CorpusManifest {
  const _CorpusManifest({required this.corpusVersion, required this.checksum, required this.allocationVersion});
  factory _CorpusManifest.fromJson(Map<String, dynamic> json) => _$CorpusManifestFromJson(json);

@override final  String corpusVersion;
/// Somme SHA-256 de `corpus.sqlite`.
@override final  String checksum;
@override final  String allocationVersion;

/// Create a copy of CorpusManifest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CorpusManifestCopyWith<_CorpusManifest> get copyWith => __$CorpusManifestCopyWithImpl<_CorpusManifest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CorpusManifestToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CorpusManifest&&(identical(other.corpusVersion, corpusVersion) || other.corpusVersion == corpusVersion)&&(identical(other.checksum, checksum) || other.checksum == checksum)&&(identical(other.allocationVersion, allocationVersion) || other.allocationVersion == allocationVersion));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,corpusVersion,checksum,allocationVersion);
}

@override
String toString() {
    return 'CorpusManifest(corpusVersion: $corpusVersion, checksum: $checksum, allocationVersion: $allocationVersion)';
}


}

/// @nodoc
abstract mixin class _$CorpusManifestCopyWith<$Res> implements $CorpusManifestCopyWith<$Res> {
  factory _$CorpusManifestCopyWith(_CorpusManifest value, $Res Function(_CorpusManifest) _then) = __$CorpusManifestCopyWithImpl;
@override @useResult
$Res call({
 String corpusVersion, String checksum, String allocationVersion
});




}
/// @nodoc
class __$CorpusManifestCopyWithImpl<$Res>
    implements _$CorpusManifestCopyWith<$Res> {
  __$CorpusManifestCopyWithImpl(this._self, this._then);

  final _CorpusManifest _self;
  final $Res Function(_CorpusManifest) _then;

/// Create a copy of CorpusManifest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? corpusVersion = null,Object? checksum = null,Object? allocationVersion = null,}) {
  return _then(_CorpusManifest(
corpusVersion: null == corpusVersion ? _self.corpusVersion : corpusVersion // ignore: cast_nullable_to_non_nullable
as String,checksum: null == checksum ? _self.checksum : checksum // ignore: cast_nullable_to_non_nullable
as String,allocationVersion: null == allocationVersion ? _self.allocationVersion : allocationVersion // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
