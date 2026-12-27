// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'plugin_store_provider.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PluginStoreState {

 bool get installing; String get installMessage; bool get cloudLoading; String get cloudError; List<CloudPluginItem> get cloudPlugins;
/// Create a copy of PluginStoreState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PluginStoreStateCopyWith<PluginStoreState> get copyWith => _$PluginStoreStateCopyWithImpl<PluginStoreState>(this as PluginStoreState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PluginStoreState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PluginStoreState&&(identical(other.installing, _this.installing) || other.installing == _this.installing)&&(identical(other.installMessage, _this.installMessage) || other.installMessage == _this.installMessage)&&(identical(other.cloudLoading, _this.cloudLoading) || other.cloudLoading == _this.cloudLoading)&&(identical(other.cloudError, _this.cloudError) || other.cloudError == _this.cloudError)&&const DeepCollectionEquality().equals(other.cloudPlugins, _this.cloudPlugins));
}


@override
int get hashCode {
  final _this = this as PluginStoreState;
  return Object.hash(runtimeType,_this.installing,_this.installMessage,_this.cloudLoading,_this.cloudError,const DeepCollectionEquality().hash(_this.cloudPlugins));
}

@override
String toString() {
  final _this = this as PluginStoreState;
  return 'PluginStoreState(installing: ${_this.installing}, installMessage: ${_this.installMessage}, cloudLoading: ${_this.cloudLoading}, cloudError: ${_this.cloudError}, cloudPlugins: ${_this.cloudPlugins})';
}


}

/// @nodoc
abstract mixin class $PluginStoreStateCopyWith<$Res>  {
  factory $PluginStoreStateCopyWith(PluginStoreState value, $Res Function(PluginStoreState) _then) = _$PluginStoreStateCopyWithImpl;
@useResult
$Res call({
 bool installing, String installMessage, bool cloudLoading, String cloudError, List<CloudPluginItem> cloudPlugins
});




}
/// @nodoc
class _$PluginStoreStateCopyWithImpl<$Res>
    implements $PluginStoreStateCopyWith<$Res> {
  _$PluginStoreStateCopyWithImpl(this._self, this._then);

  final PluginStoreState _self;
  final $Res Function(PluginStoreState) _then;

/// Create a copy of PluginStoreState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? installing = null,Object? installMessage = null,Object? cloudLoading = null,Object? cloudError = null,Object? cloudPlugins = null,}) {
  return _then(PluginStoreState(
installing: null == installing ? _self.installing : installing // ignore: cast_nullable_to_non_nullable
as bool,installMessage: null == installMessage ? _self.installMessage : installMessage // ignore: cast_nullable_to_non_nullable
as String,cloudLoading: null == cloudLoading ? _self.cloudLoading : cloudLoading // ignore: cast_nullable_to_non_nullable
as bool,cloudError: null == cloudError ? _self.cloudError : cloudError // ignore: cast_nullable_to_non_nullable
as String,cloudPlugins: null == cloudPlugins ? _self.cloudPlugins : cloudPlugins // ignore: cast_nullable_to_non_nullable
as List<CloudPluginItem>,
  ));
}

}


/// Adds pattern-matching-related methods to [PluginStoreState].
extension PluginStoreStatePatterns on PluginStoreState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PluginStoreState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PluginStoreState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PluginStoreState value)  $default,){
final _that = this;
switch (_that) {
case _PluginStoreState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PluginStoreState value)?  $default,){
final _that = this;
switch (_that) {
case _PluginStoreState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool installing,  String installMessage,  bool cloudLoading,  String cloudError,  List<CloudPluginItem> cloudPlugins)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PluginStoreState() when $default != null:
return $default(_that.installing,_that.installMessage,_that.cloudLoading,_that.cloudError,_that.cloudPlugins);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool installing,  String installMessage,  bool cloudLoading,  String cloudError,  List<CloudPluginItem> cloudPlugins)  $default,) {final _that = this;
switch (_that) {
case _PluginStoreState():
return $default(_that.installing,_that.installMessage,_that.cloudLoading,_that.cloudError,_that.cloudPlugins);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool installing,  String installMessage,  bool cloudLoading,  String cloudError,  List<CloudPluginItem> cloudPlugins)?  $default,) {final _that = this;
switch (_that) {
case _PluginStoreState() when $default != null:
return $default(_that.installing,_that.installMessage,_that.cloudLoading,_that.cloudError,_that.cloudPlugins);case _:
  return null;

}
}

}

/// @nodoc


class _PluginStoreState implements PluginStoreState {
  const _PluginStoreState({this.installing = false, this.installMessage = '', this.cloudLoading = false, this.cloudError = '',  List<CloudPluginItem> cloudPlugins = const <CloudPluginItem>[]}): _cloudPlugins = cloudPlugins;
  

@override@JsonKey() final  bool installing;
@override@JsonKey() final  String installMessage;
@override@JsonKey() final  bool cloudLoading;
@override@JsonKey() final  String cloudError;
 final  List<CloudPluginItem> _cloudPlugins;
@override@JsonKey() List<CloudPluginItem> get cloudPlugins {
  if (_cloudPlugins is EqualUnmodifiableListView) return _cloudPlugins;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_cloudPlugins);
}


/// Create a copy of PluginStoreState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PluginStoreStateCopyWith<_PluginStoreState> get copyWith => __$PluginStoreStateCopyWithImpl<_PluginStoreState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PluginStoreState&&(identical(other.installing, installing) || other.installing == installing)&&(identical(other.installMessage, installMessage) || other.installMessage == installMessage)&&(identical(other.cloudLoading, cloudLoading) || other.cloudLoading == cloudLoading)&&(identical(other.cloudError, cloudError) || other.cloudError == cloudError)&&const DeepCollectionEquality().equals(other.cloudPlugins, _cloudPlugins));
}


@override
int get hashCode {
    return Object.hash(runtimeType,installing,installMessage,cloudLoading,cloudError,const DeepCollectionEquality().hash(_cloudPlugins));
}

@override
String toString() {
    return 'PluginStoreState(installing: $installing, installMessage: $installMessage, cloudLoading: $cloudLoading, cloudError: $cloudError, cloudPlugins: $cloudPlugins)';
}


}

/// @nodoc
abstract mixin class _$PluginStoreStateCopyWith<$Res> implements $PluginStoreStateCopyWith<$Res> {
  factory _$PluginStoreStateCopyWith(_PluginStoreState value, $Res Function(_PluginStoreState) _then) = __$PluginStoreStateCopyWithImpl;
@override @useResult
$Res call({
 bool installing, String installMessage, bool cloudLoading, String cloudError, List<CloudPluginItem> cloudPlugins
});




}
/// @nodoc
class __$PluginStoreStateCopyWithImpl<$Res>
    implements _$PluginStoreStateCopyWith<$Res> {
  __$PluginStoreStateCopyWithImpl(this._self, this._then);

  final _PluginStoreState _self;
  final $Res Function(_PluginStoreState) _then;

/// Create a copy of PluginStoreState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? installing = null,Object? installMessage = null,Object? cloudLoading = null,Object? cloudError = null,Object? cloudPlugins = null,}) {
  return _then(_PluginStoreState(
installing: null == installing ? _self.installing : installing // ignore: cast_nullable_to_non_nullable
as bool,installMessage: null == installMessage ? _self.installMessage : installMessage // ignore: cast_nullable_to_non_nullable
as String,cloudLoading: null == cloudLoading ? _self.cloudLoading : cloudLoading // ignore: cast_nullable_to_non_nullable
as bool,cloudError: null == cloudError ? _self.cloudError : cloudError // ignore: cast_nullable_to_non_nullable
as String,cloudPlugins: null == cloudPlugins ? _self._cloudPlugins : cloudPlugins // ignore: cast_nullable_to_non_nullable
as List<CloudPluginItem>,
  ));
}


}

// dart format on
