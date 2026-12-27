// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'discover_provider.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$DiscoverState {

 Map<String, PluginRuntimeState> get plugins; Map<String, Map<String, dynamic>> get infos; Map<String, String> get infoErrors; Set<String> get togglingUuids;
/// Create a copy of DiscoverState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DiscoverStateCopyWith<DiscoverState> get copyWith => _$DiscoverStateCopyWithImpl<DiscoverState>(this as DiscoverState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as DiscoverState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DiscoverState&&const DeepCollectionEquality().equals(other.plugins, _this.plugins)&&const DeepCollectionEquality().equals(other.infos, _this.infos)&&const DeepCollectionEquality().equals(other.infoErrors, _this.infoErrors)&&const DeepCollectionEquality().equals(other.togglingUuids, _this.togglingUuids));
}


@override
int get hashCode {
  final _this = this as DiscoverState;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.plugins),const DeepCollectionEquality().hash(_this.infos),const DeepCollectionEquality().hash(_this.infoErrors),const DeepCollectionEquality().hash(_this.togglingUuids));
}

@override
String toString() {
  final _this = this as DiscoverState;
  return 'DiscoverState(plugins: ${_this.plugins}, infos: ${_this.infos}, infoErrors: ${_this.infoErrors}, togglingUuids: ${_this.togglingUuids})';
}


}

/// @nodoc
abstract mixin class $DiscoverStateCopyWith<$Res>  {
  factory $DiscoverStateCopyWith(DiscoverState value, $Res Function(DiscoverState) _then) = _$DiscoverStateCopyWithImpl;
@useResult
$Res call({
 Map<String, PluginRuntimeState> plugins, Map<String, Map<String, dynamic>> infos, Map<String, String> infoErrors, Set<String> togglingUuids
});




}
/// @nodoc
class _$DiscoverStateCopyWithImpl<$Res>
    implements $DiscoverStateCopyWith<$Res> {
  _$DiscoverStateCopyWithImpl(this._self, this._then);

  final DiscoverState _self;
  final $Res Function(DiscoverState) _then;

/// Create a copy of DiscoverState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? plugins = null,Object? infos = null,Object? infoErrors = null,Object? togglingUuids = null,}) {
  return _then(DiscoverState(
plugins: null == plugins ? _self.plugins : plugins // ignore: cast_nullable_to_non_nullable
as Map<String, PluginRuntimeState>,infos: null == infos ? _self.infos : infos // ignore: cast_nullable_to_non_nullable
as Map<String, Map<String, dynamic>>,infoErrors: null == infoErrors ? _self.infoErrors : infoErrors // ignore: cast_nullable_to_non_nullable
as Map<String, String>,togglingUuids: null == togglingUuids ? _self.togglingUuids : togglingUuids // ignore: cast_nullable_to_non_nullable
as Set<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [DiscoverState].
extension DiscoverStatePatterns on DiscoverState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DiscoverState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DiscoverState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DiscoverState value)  $default,){
final _that = this;
switch (_that) {
case _DiscoverState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DiscoverState value)?  $default,){
final _that = this;
switch (_that) {
case _DiscoverState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Map<String, PluginRuntimeState> plugins,  Map<String, Map<String, dynamic>> infos,  Map<String, String> infoErrors,  Set<String> togglingUuids)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DiscoverState() when $default != null:
return $default(_that.plugins,_that.infos,_that.infoErrors,_that.togglingUuids);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Map<String, PluginRuntimeState> plugins,  Map<String, Map<String, dynamic>> infos,  Map<String, String> infoErrors,  Set<String> togglingUuids)  $default,) {final _that = this;
switch (_that) {
case _DiscoverState():
return $default(_that.plugins,_that.infos,_that.infoErrors,_that.togglingUuids);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Map<String, PluginRuntimeState> plugins,  Map<String, Map<String, dynamic>> infos,  Map<String, String> infoErrors,  Set<String> togglingUuids)?  $default,) {final _that = this;
switch (_that) {
case _DiscoverState() when $default != null:
return $default(_that.plugins,_that.infos,_that.infoErrors,_that.togglingUuids);case _:
  return null;

}
}

}

/// @nodoc


class _DiscoverState implements DiscoverState {
  const _DiscoverState({ Map<String, PluginRuntimeState> plugins = const <String, PluginRuntimeState>{},  Map<String, Map<String, dynamic>> infos = const <String, Map<String, dynamic>>{},  Map<String, String> infoErrors = const <String, String>{},  Set<String> togglingUuids = const <String>{}}): _plugins = plugins,_infos = infos,_infoErrors = infoErrors,_togglingUuids = togglingUuids;
  

 final  Map<String, PluginRuntimeState> _plugins;
@override@JsonKey() Map<String, PluginRuntimeState> get plugins {
  if (_plugins is EqualUnmodifiableMapView) return _plugins;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_plugins);
}

 final  Map<String, Map<String, dynamic>> _infos;
@override@JsonKey() Map<String, Map<String, dynamic>> get infos {
  if (_infos is EqualUnmodifiableMapView) return _infos;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_infos);
}

 final  Map<String, String> _infoErrors;
@override@JsonKey() Map<String, String> get infoErrors {
  if (_infoErrors is EqualUnmodifiableMapView) return _infoErrors;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_infoErrors);
}

 final  Set<String> _togglingUuids;
@override@JsonKey() Set<String> get togglingUuids {
  if (_togglingUuids is EqualUnmodifiableSetView) return _togglingUuids;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_togglingUuids);
}


/// Create a copy of DiscoverState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DiscoverStateCopyWith<_DiscoverState> get copyWith => __$DiscoverStateCopyWithImpl<_DiscoverState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DiscoverState&&const DeepCollectionEquality().equals(other.plugins, _plugins)&&const DeepCollectionEquality().equals(other.infos, _infos)&&const DeepCollectionEquality().equals(other.infoErrors, _infoErrors)&&const DeepCollectionEquality().equals(other.togglingUuids, _togglingUuids));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_plugins),const DeepCollectionEquality().hash(_infos),const DeepCollectionEquality().hash(_infoErrors),const DeepCollectionEquality().hash(_togglingUuids));
}

@override
String toString() {
    return 'DiscoverState(plugins: $plugins, infos: $infos, infoErrors: $infoErrors, togglingUuids: $togglingUuids)';
}


}

/// @nodoc
abstract mixin class _$DiscoverStateCopyWith<$Res> implements $DiscoverStateCopyWith<$Res> {
  factory _$DiscoverStateCopyWith(_DiscoverState value, $Res Function(_DiscoverState) _then) = __$DiscoverStateCopyWithImpl;
@override @useResult
$Res call({
 Map<String, PluginRuntimeState> plugins, Map<String, Map<String, dynamic>> infos, Map<String, String> infoErrors, Set<String> togglingUuids
});




}
/// @nodoc
class __$DiscoverStateCopyWithImpl<$Res>
    implements _$DiscoverStateCopyWith<$Res> {
  __$DiscoverStateCopyWithImpl(this._self, this._then);

  final _DiscoverState _self;
  final $Res Function(_DiscoverState) _then;

/// Create a copy of DiscoverState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? plugins = null,Object? infos = null,Object? infoErrors = null,Object? togglingUuids = null,}) {
  return _then(_DiscoverState(
plugins: null == plugins ? _self._plugins : plugins // ignore: cast_nullable_to_non_nullable
as Map<String, PluginRuntimeState>,infos: null == infos ? _self._infos : infos // ignore: cast_nullable_to_non_nullable
as Map<String, Map<String, dynamic>>,infoErrors: null == infoErrors ? _self._infoErrors : infoErrors // ignore: cast_nullable_to_non_nullable
as Map<String, String>,togglingUuids: null == togglingUuids ? _self._togglingUuids : togglingUuids // ignore: cast_nullable_to_non_nullable
as Set<String>,
  ));
}


}

// dart format on
