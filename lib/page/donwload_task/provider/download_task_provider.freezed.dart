// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'download_task_provider.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$DownloadTaskListState {

 bool get loaded; List<DownloadTask> get tasks; int get pendingCount;
/// Create a copy of DownloadTaskListState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DownloadTaskListStateCopyWith<DownloadTaskListState> get copyWith => _$DownloadTaskListStateCopyWithImpl<DownloadTaskListState>(this as DownloadTaskListState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as DownloadTaskListState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DownloadTaskListState&&(identical(other.loaded, _this.loaded) || other.loaded == _this.loaded)&&const DeepCollectionEquality().equals(other.tasks, _this.tasks)&&(identical(other.pendingCount, _this.pendingCount) || other.pendingCount == _this.pendingCount));
}


@override
int get hashCode {
  final _this = this as DownloadTaskListState;
  return Object.hash(runtimeType,_this.loaded,const DeepCollectionEquality().hash(_this.tasks),_this.pendingCount);
}

@override
String toString() {
  final _this = this as DownloadTaskListState;
  return 'DownloadTaskListState(loaded: ${_this.loaded}, tasks: ${_this.tasks}, pendingCount: ${_this.pendingCount})';
}


}

/// @nodoc
abstract mixin class $DownloadTaskListStateCopyWith<$Res>  {
  factory $DownloadTaskListStateCopyWith(DownloadTaskListState value, $Res Function(DownloadTaskListState) _then) = _$DownloadTaskListStateCopyWithImpl;
@useResult
$Res call({
 bool loaded, List<DownloadTask> tasks, int pendingCount
});




}
/// @nodoc
class _$DownloadTaskListStateCopyWithImpl<$Res>
    implements $DownloadTaskListStateCopyWith<$Res> {
  _$DownloadTaskListStateCopyWithImpl(this._self, this._then);

  final DownloadTaskListState _self;
  final $Res Function(DownloadTaskListState) _then;

/// Create a copy of DownloadTaskListState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? loaded = null,Object? tasks = null,Object? pendingCount = null,}) {
  return _then(DownloadTaskListState(
loaded: null == loaded ? _self.loaded : loaded // ignore: cast_nullable_to_non_nullable
as bool,tasks: null == tasks ? _self.tasks : tasks // ignore: cast_nullable_to_non_nullable
as List<DownloadTask>,pendingCount: null == pendingCount ? _self.pendingCount : pendingCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [DownloadTaskListState].
extension DownloadTaskListStatePatterns on DownloadTaskListState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DownloadTaskListState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DownloadTaskListState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DownloadTaskListState value)  $default,){
final _that = this;
switch (_that) {
case _DownloadTaskListState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DownloadTaskListState value)?  $default,){
final _that = this;
switch (_that) {
case _DownloadTaskListState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool loaded,  List<DownloadTask> tasks,  int pendingCount)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DownloadTaskListState() when $default != null:
return $default(_that.loaded,_that.tasks,_that.pendingCount);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool loaded,  List<DownloadTask> tasks,  int pendingCount)  $default,) {final _that = this;
switch (_that) {
case _DownloadTaskListState():
return $default(_that.loaded,_that.tasks,_that.pendingCount);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool loaded,  List<DownloadTask> tasks,  int pendingCount)?  $default,) {final _that = this;
switch (_that) {
case _DownloadTaskListState() when $default != null:
return $default(_that.loaded,_that.tasks,_that.pendingCount);case _:
  return null;

}
}

}

/// @nodoc


class _DownloadTaskListState implements DownloadTaskListState {
  const _DownloadTaskListState({this.loaded = false,  List<DownloadTask> tasks = const <DownloadTask>[], this.pendingCount = 0}): _tasks = tasks;
  

@override@JsonKey() final  bool loaded;
 final  List<DownloadTask> _tasks;
@override@JsonKey() List<DownloadTask> get tasks {
  if (_tasks is EqualUnmodifiableListView) return _tasks;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_tasks);
}

@override@JsonKey() final  int pendingCount;

/// Create a copy of DownloadTaskListState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DownloadTaskListStateCopyWith<_DownloadTaskListState> get copyWith => __$DownloadTaskListStateCopyWithImpl<_DownloadTaskListState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DownloadTaskListState&&(identical(other.loaded, loaded) || other.loaded == loaded)&&const DeepCollectionEquality().equals(other.tasks, _tasks)&&(identical(other.pendingCount, pendingCount) || other.pendingCount == pendingCount));
}


@override
int get hashCode {
    return Object.hash(runtimeType,loaded,const DeepCollectionEquality().hash(_tasks),pendingCount);
}

@override
String toString() {
    return 'DownloadTaskListState(loaded: $loaded, tasks: $tasks, pendingCount: $pendingCount)';
}


}

/// @nodoc
abstract mixin class _$DownloadTaskListStateCopyWith<$Res> implements $DownloadTaskListStateCopyWith<$Res> {
  factory _$DownloadTaskListStateCopyWith(_DownloadTaskListState value, $Res Function(_DownloadTaskListState) _then) = __$DownloadTaskListStateCopyWithImpl;
@override @useResult
$Res call({
 bool loaded, List<DownloadTask> tasks, int pendingCount
});




}
/// @nodoc
class __$DownloadTaskListStateCopyWithImpl<$Res>
    implements _$DownloadTaskListStateCopyWith<$Res> {
  __$DownloadTaskListStateCopyWithImpl(this._self, this._then);

  final _DownloadTaskListState _self;
  final $Res Function(_DownloadTaskListState) _then;

/// Create a copy of DownloadTaskListState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? loaded = null,Object? tasks = null,Object? pendingCount = null,}) {
  return _then(_DownloadTaskListState(
loaded: null == loaded ? _self.loaded : loaded // ignore: cast_nullable_to_non_nullable
as bool,tasks: null == tasks ? _self._tasks : tasks // ignore: cast_nullable_to_non_nullable
as List<DownloadTask>,pendingCount: null == pendingCount ? _self.pendingCount : pendingCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
