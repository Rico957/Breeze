// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'comic_edit_provider.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ComicEditState {

 bool get loading; bool get busy; Object get imageRevision; bool get locked; String get error; UnifiedComicDownload? get record; ComicEditDocument? get document; String get selectedChapterId; Set<String> get selectedImagePaths;
/// Create a copy of ComicEditState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ComicEditStateCopyWith<ComicEditState> get copyWith => _$ComicEditStateCopyWithImpl<ComicEditState>(this as ComicEditState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ComicEditState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ComicEditState&&(identical(other.loading, _this.loading) || other.loading == _this.loading)&&(identical(other.busy, _this.busy) || other.busy == _this.busy)&&const DeepCollectionEquality().equals(other.imageRevision, _this.imageRevision)&&(identical(other.locked, _this.locked) || other.locked == _this.locked)&&(identical(other.error, _this.error) || other.error == _this.error)&&(identical(other.record, _this.record) || other.record == _this.record)&&(identical(other.document, _this.document) || other.document == _this.document)&&(identical(other.selectedChapterId, _this.selectedChapterId) || other.selectedChapterId == _this.selectedChapterId)&&const DeepCollectionEquality().equals(other.selectedImagePaths, _this.selectedImagePaths));
}


@override
int get hashCode {
  final _this = this as ComicEditState;
  return Object.hash(runtimeType,_this.loading,_this.busy,const DeepCollectionEquality().hash(_this.imageRevision),_this.locked,_this.error,_this.record,_this.document,_this.selectedChapterId,const DeepCollectionEquality().hash(_this.selectedImagePaths));
}

@override
String toString() {
  final _this = this as ComicEditState;
  return 'ComicEditState(loading: ${_this.loading}, busy: ${_this.busy}, imageRevision: ${_this.imageRevision}, locked: ${_this.locked}, error: ${_this.error}, record: ${_this.record}, document: ${_this.document}, selectedChapterId: ${_this.selectedChapterId}, selectedImagePaths: ${_this.selectedImagePaths})';
}


}

/// @nodoc
abstract mixin class $ComicEditStateCopyWith<$Res>  {
  factory $ComicEditStateCopyWith(ComicEditState value, $Res Function(ComicEditState) _then) = _$ComicEditStateCopyWithImpl;
@useResult
$Res call({
 bool loading, bool busy, Object imageRevision, bool locked, String error, UnifiedComicDownload? record, ComicEditDocument? document, String selectedChapterId, Set<String> selectedImagePaths
});




}
/// @nodoc
class _$ComicEditStateCopyWithImpl<$Res>
    implements $ComicEditStateCopyWith<$Res> {
  _$ComicEditStateCopyWithImpl(this._self, this._then);

  final ComicEditState _self;
  final $Res Function(ComicEditState) _then;

/// Create a copy of ComicEditState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? loading = null,Object? busy = null,Object? imageRevision = null,Object? locked = null,Object? error = null,Object? record = freezed,Object? document = freezed,Object? selectedChapterId = null,Object? selectedImagePaths = null,}) {
  return _then(ComicEditState(
loading: null == loading ? _self.loading : loading // ignore: cast_nullable_to_non_nullable
as bool,busy: null == busy ? _self.busy : busy // ignore: cast_nullable_to_non_nullable
as bool,imageRevision: null == imageRevision ? _self.imageRevision : imageRevision ,locked: null == locked ? _self.locked : locked // ignore: cast_nullable_to_non_nullable
as bool,error: null == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as String,record: freezed == record ? _self.record : record // ignore: cast_nullable_to_non_nullable
as UnifiedComicDownload?,document: freezed == document ? _self.document : document // ignore: cast_nullable_to_non_nullable
as ComicEditDocument?,selectedChapterId: null == selectedChapterId ? _self.selectedChapterId : selectedChapterId // ignore: cast_nullable_to_non_nullable
as String,selectedImagePaths: null == selectedImagePaths ? _self.selectedImagePaths : selectedImagePaths // ignore: cast_nullable_to_non_nullable
as Set<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [ComicEditState].
extension ComicEditStatePatterns on ComicEditState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ComicEditState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ComicEditState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ComicEditState value)  $default,){
final _that = this;
switch (_that) {
case _ComicEditState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ComicEditState value)?  $default,){
final _that = this;
switch (_that) {
case _ComicEditState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool loading,  bool busy,  Object imageRevision,  bool locked,  String error,  UnifiedComicDownload? record,  ComicEditDocument? document,  String selectedChapterId,  Set<String> selectedImagePaths)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ComicEditState() when $default != null:
return $default(_that.loading,_that.busy,_that.imageRevision,_that.locked,_that.error,_that.record,_that.document,_that.selectedChapterId,_that.selectedImagePaths);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool loading,  bool busy,  Object imageRevision,  bool locked,  String error,  UnifiedComicDownload? record,  ComicEditDocument? document,  String selectedChapterId,  Set<String> selectedImagePaths)  $default,) {final _that = this;
switch (_that) {
case _ComicEditState():
return $default(_that.loading,_that.busy,_that.imageRevision,_that.locked,_that.error,_that.record,_that.document,_that.selectedChapterId,_that.selectedImagePaths);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool loading,  bool busy,  Object imageRevision,  bool locked,  String error,  UnifiedComicDownload? record,  ComicEditDocument? document,  String selectedChapterId,  Set<String> selectedImagePaths)?  $default,) {final _that = this;
switch (_that) {
case _ComicEditState() when $default != null:
return $default(_that.loading,_that.busy,_that.imageRevision,_that.locked,_that.error,_that.record,_that.document,_that.selectedChapterId,_that.selectedImagePaths);case _:
  return null;

}
}

}

/// @nodoc


class _ComicEditState extends ComicEditState {
  const _ComicEditState({this.loading = true, this.busy = false, this.imageRevision = 0, this.locked = false, this.error = '', this.record, this.document, this.selectedChapterId = '',  Set<String> selectedImagePaths = const <String>{}}): _selectedImagePaths = selectedImagePaths,super._();
  

@override@JsonKey() final  bool loading;
@override@JsonKey() final  bool busy;
@override@JsonKey() final  Object imageRevision;
@override@JsonKey() final  bool locked;
@override@JsonKey() final  String error;
@override final  UnifiedComicDownload? record;
@override final  ComicEditDocument? document;
@override@JsonKey() final  String selectedChapterId;
 final  Set<String> _selectedImagePaths;
@override@JsonKey() Set<String> get selectedImagePaths {
  if (_selectedImagePaths is EqualUnmodifiableSetView) return _selectedImagePaths;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_selectedImagePaths);
}


/// Create a copy of ComicEditState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ComicEditStateCopyWith<_ComicEditState> get copyWith => __$ComicEditStateCopyWithImpl<_ComicEditState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ComicEditState&&(identical(other.loading, loading) || other.loading == loading)&&(identical(other.busy, busy) || other.busy == busy)&&const DeepCollectionEquality().equals(other.imageRevision, imageRevision)&&(identical(other.locked, locked) || other.locked == locked)&&(identical(other.error, error) || other.error == error)&&(identical(other.record, record) || other.record == record)&&(identical(other.document, document) || other.document == document)&&(identical(other.selectedChapterId, selectedChapterId) || other.selectedChapterId == selectedChapterId)&&const DeepCollectionEquality().equals(other.selectedImagePaths, _selectedImagePaths));
}


@override
int get hashCode {
    return Object.hash(runtimeType,loading,busy,const DeepCollectionEquality().hash(imageRevision),locked,error,record,document,selectedChapterId,const DeepCollectionEquality().hash(_selectedImagePaths));
}

@override
String toString() {
    return 'ComicEditState(loading: $loading, busy: $busy, imageRevision: $imageRevision, locked: $locked, error: $error, record: $record, document: $document, selectedChapterId: $selectedChapterId, selectedImagePaths: $selectedImagePaths)';
}


}

/// @nodoc
abstract mixin class _$ComicEditStateCopyWith<$Res> implements $ComicEditStateCopyWith<$Res> {
  factory _$ComicEditStateCopyWith(_ComicEditState value, $Res Function(_ComicEditState) _then) = __$ComicEditStateCopyWithImpl;
@override @useResult
$Res call({
 bool loading, bool busy, Object imageRevision, bool locked, String error, UnifiedComicDownload? record, ComicEditDocument? document, String selectedChapterId, Set<String> selectedImagePaths
});




}
/// @nodoc
class __$ComicEditStateCopyWithImpl<$Res>
    implements _$ComicEditStateCopyWith<$Res> {
  __$ComicEditStateCopyWithImpl(this._self, this._then);

  final _ComicEditState _self;
  final $Res Function(_ComicEditState) _then;

/// Create a copy of ComicEditState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? loading = null,Object? busy = null,Object? imageRevision = null,Object? locked = null,Object? error = null,Object? record = freezed,Object? document = freezed,Object? selectedChapterId = null,Object? selectedImagePaths = null,}) {
  return _then(_ComicEditState(
loading: null == loading ? _self.loading : loading // ignore: cast_nullable_to_non_nullable
as bool,busy: null == busy ? _self.busy : busy // ignore: cast_nullable_to_non_nullable
as bool,imageRevision: null == imageRevision ? _self.imageRevision : imageRevision ,locked: null == locked ? _self.locked : locked // ignore: cast_nullable_to_non_nullable
as bool,error: null == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as String,record: freezed == record ? _self.record : record // ignore: cast_nullable_to_non_nullable
as UnifiedComicDownload?,document: freezed == document ? _self.document : document // ignore: cast_nullable_to_non_nullable
as ComicEditDocument?,selectedChapterId: null == selectedChapterId ? _self.selectedChapterId : selectedChapterId // ignore: cast_nullable_to_non_nullable
as String,selectedImagePaths: null == selectedImagePaths ? _self._selectedImagePaths : selectedImagePaths // ignore: cast_nullable_to_non_nullable
as Set<String>,
  ));
}


}

// dart format on
