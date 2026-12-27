// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'plugin_function_provider.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PluginFunctionData {

 Map<String, dynamic> get scheme; Map<String, dynamic> get data;
/// Create a copy of PluginFunctionData
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PluginFunctionDataCopyWith<PluginFunctionData> get copyWith => _$PluginFunctionDataCopyWithImpl<PluginFunctionData>(this as PluginFunctionData, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PluginFunctionData;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PluginFunctionData&&const DeepCollectionEquality().equals(other.scheme, _this.scheme)&&const DeepCollectionEquality().equals(other.data, _this.data));
}


@override
int get hashCode {
  final _this = this as PluginFunctionData;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.scheme),const DeepCollectionEquality().hash(_this.data));
}

@override
String toString() {
  final _this = this as PluginFunctionData;
  return 'PluginFunctionData(scheme: ${_this.scheme}, data: ${_this.data})';
}


}

/// @nodoc
abstract mixin class $PluginFunctionDataCopyWith<$Res>  {
  factory $PluginFunctionDataCopyWith(PluginFunctionData value, $Res Function(PluginFunctionData) _then) = _$PluginFunctionDataCopyWithImpl;
@useResult
$Res call({
 Map<String, dynamic> scheme, Map<String, dynamic> data
});




}
/// @nodoc
class _$PluginFunctionDataCopyWithImpl<$Res>
    implements $PluginFunctionDataCopyWith<$Res> {
  _$PluginFunctionDataCopyWithImpl(this._self, this._then);

  final PluginFunctionData _self;
  final $Res Function(PluginFunctionData) _then;

/// Create a copy of PluginFunctionData
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? scheme = null,Object? data = null,}) {
  return _then(PluginFunctionData(
scheme: null == scheme ? _self.scheme : scheme // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,data: null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,
  ));
}

}


/// Adds pattern-matching-related methods to [PluginFunctionData].
extension PluginFunctionDataPatterns on PluginFunctionData {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PluginFunctionData value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PluginFunctionData() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PluginFunctionData value)  $default,){
final _that = this;
switch (_that) {
case _PluginFunctionData():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PluginFunctionData value)?  $default,){
final _that = this;
switch (_that) {
case _PluginFunctionData() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Map<String, dynamic> scheme,  Map<String, dynamic> data)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PluginFunctionData() when $default != null:
return $default(_that.scheme,_that.data);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Map<String, dynamic> scheme,  Map<String, dynamic> data)  $default,) {final _that = this;
switch (_that) {
case _PluginFunctionData():
return $default(_that.scheme,_that.data);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Map<String, dynamic> scheme,  Map<String, dynamic> data)?  $default,) {final _that = this;
switch (_that) {
case _PluginFunctionData() when $default != null:
return $default(_that.scheme,_that.data);case _:
  return null;

}
}

}

/// @nodoc


class _PluginFunctionData implements PluginFunctionData {
  const _PluginFunctionData({ Map<String, dynamic> scheme = const <String, dynamic>{},  Map<String, dynamic> data = const <String, dynamic>{}}): _scheme = scheme,_data = data;
  

 final  Map<String, dynamic> _scheme;
@override@JsonKey() Map<String, dynamic> get scheme {
  if (_scheme is EqualUnmodifiableMapView) return _scheme;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_scheme);
}

 final  Map<String, dynamic> _data;
@override@JsonKey() Map<String, dynamic> get data {
  if (_data is EqualUnmodifiableMapView) return _data;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_data);
}


/// Create a copy of PluginFunctionData
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PluginFunctionDataCopyWith<_PluginFunctionData> get copyWith => __$PluginFunctionDataCopyWithImpl<_PluginFunctionData>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PluginFunctionData&&const DeepCollectionEquality().equals(other.scheme, _scheme)&&const DeepCollectionEquality().equals(other.data, _data));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_scheme),const DeepCollectionEquality().hash(_data));
}

@override
String toString() {
    return 'PluginFunctionData(scheme: $scheme, data: $data)';
}


}

/// @nodoc
abstract mixin class _$PluginFunctionDataCopyWith<$Res> implements $PluginFunctionDataCopyWith<$Res> {
  factory _$PluginFunctionDataCopyWith(_PluginFunctionData value, $Res Function(_PluginFunctionData) _then) = __$PluginFunctionDataCopyWithImpl;
@override @useResult
$Res call({
 Map<String, dynamic> scheme, Map<String, dynamic> data
});




}
/// @nodoc
class __$PluginFunctionDataCopyWithImpl<$Res>
    implements _$PluginFunctionDataCopyWith<$Res> {
  __$PluginFunctionDataCopyWithImpl(this._self, this._then);

  final _PluginFunctionData _self;
  final $Res Function(_PluginFunctionData) _then;

/// Create a copy of PluginFunctionData
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? scheme = null,Object? data = null,}) {
  return _then(_PluginFunctionData(
scheme: null == scheme ? _self._scheme : scheme // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,data: null == data ? _self._data : data // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,
  ));
}


}

// dart format on
