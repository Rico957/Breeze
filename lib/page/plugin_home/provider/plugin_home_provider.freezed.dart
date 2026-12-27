// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'plugin_home_provider.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PluginHomeState {

 bool get loading; String get error; String get loginPluginId; String get pluginId; PluginHomeBundle? get bundle; List<String> get candidates; int get reloadSignal;
/// Create a copy of PluginHomeState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PluginHomeStateCopyWith<PluginHomeState> get copyWith => _$PluginHomeStateCopyWithImpl<PluginHomeState>(this as PluginHomeState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PluginHomeState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PluginHomeState&&(identical(other.loading, _this.loading) || other.loading == _this.loading)&&(identical(other.error, _this.error) || other.error == _this.error)&&(identical(other.loginPluginId, _this.loginPluginId) || other.loginPluginId == _this.loginPluginId)&&(identical(other.pluginId, _this.pluginId) || other.pluginId == _this.pluginId)&&(identical(other.bundle, _this.bundle) || other.bundle == _this.bundle)&&const DeepCollectionEquality().equals(other.candidates, _this.candidates)&&(identical(other.reloadSignal, _this.reloadSignal) || other.reloadSignal == _this.reloadSignal));
}


@override
int get hashCode {
  final _this = this as PluginHomeState;
  return Object.hash(runtimeType,_this.loading,_this.error,_this.loginPluginId,_this.pluginId,_this.bundle,const DeepCollectionEquality().hash(_this.candidates),_this.reloadSignal);
}

@override
String toString() {
  final _this = this as PluginHomeState;
  return 'PluginHomeState(loading: ${_this.loading}, error: ${_this.error}, loginPluginId: ${_this.loginPluginId}, pluginId: ${_this.pluginId}, bundle: ${_this.bundle}, candidates: ${_this.candidates}, reloadSignal: ${_this.reloadSignal})';
}


}

/// @nodoc
abstract mixin class $PluginHomeStateCopyWith<$Res>  {
  factory $PluginHomeStateCopyWith(PluginHomeState value, $Res Function(PluginHomeState) _then) = _$PluginHomeStateCopyWithImpl;
@useResult
$Res call({
 bool loading, String error, String loginPluginId, String pluginId, PluginHomeBundle? bundle, List<String> candidates, int reloadSignal
});




}
/// @nodoc
class _$PluginHomeStateCopyWithImpl<$Res>
    implements $PluginHomeStateCopyWith<$Res> {
  _$PluginHomeStateCopyWithImpl(this._self, this._then);

  final PluginHomeState _self;
  final $Res Function(PluginHomeState) _then;

/// Create a copy of PluginHomeState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? loading = null,Object? error = null,Object? loginPluginId = null,Object? pluginId = null,Object? bundle = freezed,Object? candidates = null,Object? reloadSignal = null,}) {
  return _then(PluginHomeState(
loading: null == loading ? _self.loading : loading // ignore: cast_nullable_to_non_nullable
as bool,error: null == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as String,loginPluginId: null == loginPluginId ? _self.loginPluginId : loginPluginId // ignore: cast_nullable_to_non_nullable
as String,pluginId: null == pluginId ? _self.pluginId : pluginId // ignore: cast_nullable_to_non_nullable
as String,bundle: freezed == bundle ? _self.bundle : bundle // ignore: cast_nullable_to_non_nullable
as PluginHomeBundle?,candidates: null == candidates ? _self.candidates : candidates // ignore: cast_nullable_to_non_nullable
as List<String>,reloadSignal: null == reloadSignal ? _self.reloadSignal : reloadSignal // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [PluginHomeState].
extension PluginHomeStatePatterns on PluginHomeState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PluginHomeState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PluginHomeState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PluginHomeState value)  $default,){
final _that = this;
switch (_that) {
case _PluginHomeState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PluginHomeState value)?  $default,){
final _that = this;
switch (_that) {
case _PluginHomeState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool loading,  String error,  String loginPluginId,  String pluginId,  PluginHomeBundle? bundle,  List<String> candidates,  int reloadSignal)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PluginHomeState() when $default != null:
return $default(_that.loading,_that.error,_that.loginPluginId,_that.pluginId,_that.bundle,_that.candidates,_that.reloadSignal);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool loading,  String error,  String loginPluginId,  String pluginId,  PluginHomeBundle? bundle,  List<String> candidates,  int reloadSignal)  $default,) {final _that = this;
switch (_that) {
case _PluginHomeState():
return $default(_that.loading,_that.error,_that.loginPluginId,_that.pluginId,_that.bundle,_that.candidates,_that.reloadSignal);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool loading,  String error,  String loginPluginId,  String pluginId,  PluginHomeBundle? bundle,  List<String> candidates,  int reloadSignal)?  $default,) {final _that = this;
switch (_that) {
case _PluginHomeState() when $default != null:
return $default(_that.loading,_that.error,_that.loginPluginId,_that.pluginId,_that.bundle,_that.candidates,_that.reloadSignal);case _:
  return null;

}
}

}

/// @nodoc


class _PluginHomeState implements PluginHomeState {
  const _PluginHomeState({this.loading = true, this.error = '', this.loginPluginId = '', this.pluginId = '', this.bundle,  List<String> candidates = const <String>[], this.reloadSignal = 0}): _candidates = candidates;
  

@override@JsonKey() final  bool loading;
@override@JsonKey() final  String error;
@override@JsonKey() final  String loginPluginId;
@override@JsonKey() final  String pluginId;
@override final  PluginHomeBundle? bundle;
 final  List<String> _candidates;
@override@JsonKey() List<String> get candidates {
  if (_candidates is EqualUnmodifiableListView) return _candidates;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_candidates);
}

@override@JsonKey() final  int reloadSignal;

/// Create a copy of PluginHomeState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PluginHomeStateCopyWith<_PluginHomeState> get copyWith => __$PluginHomeStateCopyWithImpl<_PluginHomeState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PluginHomeState&&(identical(other.loading, loading) || other.loading == loading)&&(identical(other.error, error) || other.error == error)&&(identical(other.loginPluginId, loginPluginId) || other.loginPluginId == loginPluginId)&&(identical(other.pluginId, pluginId) || other.pluginId == pluginId)&&(identical(other.bundle, bundle) || other.bundle == bundle)&&const DeepCollectionEquality().equals(other.candidates, _candidates)&&(identical(other.reloadSignal, reloadSignal) || other.reloadSignal == reloadSignal));
}


@override
int get hashCode {
    return Object.hash(runtimeType,loading,error,loginPluginId,pluginId,bundle,const DeepCollectionEquality().hash(_candidates),reloadSignal);
}

@override
String toString() {
    return 'PluginHomeState(loading: $loading, error: $error, loginPluginId: $loginPluginId, pluginId: $pluginId, bundle: $bundle, candidates: $candidates, reloadSignal: $reloadSignal)';
}


}

/// @nodoc
abstract mixin class _$PluginHomeStateCopyWith<$Res> implements $PluginHomeStateCopyWith<$Res> {
  factory _$PluginHomeStateCopyWith(_PluginHomeState value, $Res Function(_PluginHomeState) _then) = __$PluginHomeStateCopyWithImpl;
@override @useResult
$Res call({
 bool loading, String error, String loginPluginId, String pluginId, PluginHomeBundle? bundle, List<String> candidates, int reloadSignal
});




}
/// @nodoc
class __$PluginHomeStateCopyWithImpl<$Res>
    implements _$PluginHomeStateCopyWith<$Res> {
  __$PluginHomeStateCopyWithImpl(this._self, this._then);

  final _PluginHomeState _self;
  final $Res Function(_PluginHomeState) _then;

/// Create a copy of PluginHomeState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? loading = null,Object? error = null,Object? loginPluginId = null,Object? pluginId = null,Object? bundle = freezed,Object? candidates = null,Object? reloadSignal = null,}) {
  return _then(_PluginHomeState(
loading: null == loading ? _self.loading : loading // ignore: cast_nullable_to_non_nullable
as bool,error: null == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as String,loginPluginId: null == loginPluginId ? _self.loginPluginId : loginPluginId // ignore: cast_nullable_to_non_nullable
as String,pluginId: null == pluginId ? _self.pluginId : pluginId // ignore: cast_nullable_to_non_nullable
as String,bundle: freezed == bundle ? _self.bundle : bundle // ignore: cast_nullable_to_non_nullable
as PluginHomeBundle?,candidates: null == candidates ? _self._candidates : candidates // ignore: cast_nullable_to_non_nullable
as List<String>,reloadSignal: null == reloadSignal ? _self.reloadSignal : reloadSignal // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
