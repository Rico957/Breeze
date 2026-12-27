// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'plugin_settings_provider.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PluginSettingsState {

 bool get loading; String get error; List<Map<String, dynamic>> get sections; List<Map<String, dynamic>> get actions; Map<String, dynamic> get values; Map<String, dynamic> get userInfo; bool get canShowUserInfo; bool get loginSupported; String get loginTitle; String get loginSubtitle; bool get detailSupported; bool get loadingUserInfo; String get userInfoError;
/// Create a copy of PluginSettingsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PluginSettingsStateCopyWith<PluginSettingsState> get copyWith => _$PluginSettingsStateCopyWithImpl<PluginSettingsState>(this as PluginSettingsState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PluginSettingsState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PluginSettingsState&&(identical(other.loading, _this.loading) || other.loading == _this.loading)&&(identical(other.error, _this.error) || other.error == _this.error)&&const DeepCollectionEquality().equals(other.sections, _this.sections)&&const DeepCollectionEquality().equals(other.actions, _this.actions)&&const DeepCollectionEquality().equals(other.values, _this.values)&&const DeepCollectionEquality().equals(other.userInfo, _this.userInfo)&&(identical(other.canShowUserInfo, _this.canShowUserInfo) || other.canShowUserInfo == _this.canShowUserInfo)&&(identical(other.loginSupported, _this.loginSupported) || other.loginSupported == _this.loginSupported)&&(identical(other.loginTitle, _this.loginTitle) || other.loginTitle == _this.loginTitle)&&(identical(other.loginSubtitle, _this.loginSubtitle) || other.loginSubtitle == _this.loginSubtitle)&&(identical(other.detailSupported, _this.detailSupported) || other.detailSupported == _this.detailSupported)&&(identical(other.loadingUserInfo, _this.loadingUserInfo) || other.loadingUserInfo == _this.loadingUserInfo)&&(identical(other.userInfoError, _this.userInfoError) || other.userInfoError == _this.userInfoError));
}


@override
int get hashCode {
  final _this = this as PluginSettingsState;
  return Object.hash(runtimeType,_this.loading,_this.error,const DeepCollectionEquality().hash(_this.sections),const DeepCollectionEquality().hash(_this.actions),const DeepCollectionEquality().hash(_this.values),const DeepCollectionEquality().hash(_this.userInfo),_this.canShowUserInfo,_this.loginSupported,_this.loginTitle,_this.loginSubtitle,_this.detailSupported,_this.loadingUserInfo,_this.userInfoError);
}

@override
String toString() {
  final _this = this as PluginSettingsState;
  return 'PluginSettingsState(loading: ${_this.loading}, error: ${_this.error}, sections: ${_this.sections}, actions: ${_this.actions}, values: ${_this.values}, userInfo: ${_this.userInfo}, canShowUserInfo: ${_this.canShowUserInfo}, loginSupported: ${_this.loginSupported}, loginTitle: ${_this.loginTitle}, loginSubtitle: ${_this.loginSubtitle}, detailSupported: ${_this.detailSupported}, loadingUserInfo: ${_this.loadingUserInfo}, userInfoError: ${_this.userInfoError})';
}


}

/// @nodoc
abstract mixin class $PluginSettingsStateCopyWith<$Res>  {
  factory $PluginSettingsStateCopyWith(PluginSettingsState value, $Res Function(PluginSettingsState) _then) = _$PluginSettingsStateCopyWithImpl;
@useResult
$Res call({
 bool loading, String error, List<Map<String, dynamic>> sections, List<Map<String, dynamic>> actions, Map<String, dynamic> values, Map<String, dynamic> userInfo, bool canShowUserInfo, bool loginSupported, String loginTitle, String loginSubtitle, bool detailSupported, bool loadingUserInfo, String userInfoError
});




}
/// @nodoc
class _$PluginSettingsStateCopyWithImpl<$Res>
    implements $PluginSettingsStateCopyWith<$Res> {
  _$PluginSettingsStateCopyWithImpl(this._self, this._then);

  final PluginSettingsState _self;
  final $Res Function(PluginSettingsState) _then;

/// Create a copy of PluginSettingsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? loading = null,Object? error = null,Object? sections = null,Object? actions = null,Object? values = null,Object? userInfo = null,Object? canShowUserInfo = null,Object? loginSupported = null,Object? loginTitle = null,Object? loginSubtitle = null,Object? detailSupported = null,Object? loadingUserInfo = null,Object? userInfoError = null,}) {
  return _then(PluginSettingsState(
loading: null == loading ? _self.loading : loading // ignore: cast_nullable_to_non_nullable
as bool,error: null == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as String,sections: null == sections ? _self.sections : sections // ignore: cast_nullable_to_non_nullable
as List<Map<String, dynamic>>,actions: null == actions ? _self.actions : actions // ignore: cast_nullable_to_non_nullable
as List<Map<String, dynamic>>,values: null == values ? _self.values : values // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,userInfo: null == userInfo ? _self.userInfo : userInfo // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,canShowUserInfo: null == canShowUserInfo ? _self.canShowUserInfo : canShowUserInfo // ignore: cast_nullable_to_non_nullable
as bool,loginSupported: null == loginSupported ? _self.loginSupported : loginSupported // ignore: cast_nullable_to_non_nullable
as bool,loginTitle: null == loginTitle ? _self.loginTitle : loginTitle // ignore: cast_nullable_to_non_nullable
as String,loginSubtitle: null == loginSubtitle ? _self.loginSubtitle : loginSubtitle // ignore: cast_nullable_to_non_nullable
as String,detailSupported: null == detailSupported ? _self.detailSupported : detailSupported // ignore: cast_nullable_to_non_nullable
as bool,loadingUserInfo: null == loadingUserInfo ? _self.loadingUserInfo : loadingUserInfo // ignore: cast_nullable_to_non_nullable
as bool,userInfoError: null == userInfoError ? _self.userInfoError : userInfoError // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [PluginSettingsState].
extension PluginSettingsStatePatterns on PluginSettingsState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PluginSettingsState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PluginSettingsState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PluginSettingsState value)  $default,){
final _that = this;
switch (_that) {
case _PluginSettingsState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PluginSettingsState value)?  $default,){
final _that = this;
switch (_that) {
case _PluginSettingsState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool loading,  String error,  List<Map<String, dynamic>> sections,  List<Map<String, dynamic>> actions,  Map<String, dynamic> values,  Map<String, dynamic> userInfo,  bool canShowUserInfo,  bool loginSupported,  String loginTitle,  String loginSubtitle,  bool detailSupported,  bool loadingUserInfo,  String userInfoError)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PluginSettingsState() when $default != null:
return $default(_that.loading,_that.error,_that.sections,_that.actions,_that.values,_that.userInfo,_that.canShowUserInfo,_that.loginSupported,_that.loginTitle,_that.loginSubtitle,_that.detailSupported,_that.loadingUserInfo,_that.userInfoError);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool loading,  String error,  List<Map<String, dynamic>> sections,  List<Map<String, dynamic>> actions,  Map<String, dynamic> values,  Map<String, dynamic> userInfo,  bool canShowUserInfo,  bool loginSupported,  String loginTitle,  String loginSubtitle,  bool detailSupported,  bool loadingUserInfo,  String userInfoError)  $default,) {final _that = this;
switch (_that) {
case _PluginSettingsState():
return $default(_that.loading,_that.error,_that.sections,_that.actions,_that.values,_that.userInfo,_that.canShowUserInfo,_that.loginSupported,_that.loginTitle,_that.loginSubtitle,_that.detailSupported,_that.loadingUserInfo,_that.userInfoError);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool loading,  String error,  List<Map<String, dynamic>> sections,  List<Map<String, dynamic>> actions,  Map<String, dynamic> values,  Map<String, dynamic> userInfo,  bool canShowUserInfo,  bool loginSupported,  String loginTitle,  String loginSubtitle,  bool detailSupported,  bool loadingUserInfo,  String userInfoError)?  $default,) {final _that = this;
switch (_that) {
case _PluginSettingsState() when $default != null:
return $default(_that.loading,_that.error,_that.sections,_that.actions,_that.values,_that.userInfo,_that.canShowUserInfo,_that.loginSupported,_that.loginTitle,_that.loginSubtitle,_that.detailSupported,_that.loadingUserInfo,_that.userInfoError);case _:
  return null;

}
}

}

/// @nodoc


class _PluginSettingsState implements PluginSettingsState {
  const _PluginSettingsState({this.loading = true, this.error = '',  List<Map<String, dynamic>> sections = const <Map<String, dynamic>>[],  List<Map<String, dynamic>> actions = const <Map<String, dynamic>>[],  Map<String, dynamic> values = const <String, dynamic>{},  Map<String, dynamic> userInfo = const <String, dynamic>{}, this.canShowUserInfo = false, this.loginSupported = false, this.loginTitle = '', this.loginSubtitle = '', this.detailSupported = false, this.loadingUserInfo = false, this.userInfoError = ''}): _sections = sections,_actions = actions,_values = values,_userInfo = userInfo;
  

@override@JsonKey() final  bool loading;
@override@JsonKey() final  String error;
 final  List<Map<String, dynamic>> _sections;
@override@JsonKey() List<Map<String, dynamic>> get sections {
  if (_sections is EqualUnmodifiableListView) return _sections;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_sections);
}

 final  List<Map<String, dynamic>> _actions;
@override@JsonKey() List<Map<String, dynamic>> get actions {
  if (_actions is EqualUnmodifiableListView) return _actions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_actions);
}

 final  Map<String, dynamic> _values;
@override@JsonKey() Map<String, dynamic> get values {
  if (_values is EqualUnmodifiableMapView) return _values;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_values);
}

 final  Map<String, dynamic> _userInfo;
@override@JsonKey() Map<String, dynamic> get userInfo {
  if (_userInfo is EqualUnmodifiableMapView) return _userInfo;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_userInfo);
}

@override@JsonKey() final  bool canShowUserInfo;
@override@JsonKey() final  bool loginSupported;
@override@JsonKey() final  String loginTitle;
@override@JsonKey() final  String loginSubtitle;
@override@JsonKey() final  bool detailSupported;
@override@JsonKey() final  bool loadingUserInfo;
@override@JsonKey() final  String userInfoError;

/// Create a copy of PluginSettingsState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PluginSettingsStateCopyWith<_PluginSettingsState> get copyWith => __$PluginSettingsStateCopyWithImpl<_PluginSettingsState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PluginSettingsState&&(identical(other.loading, loading) || other.loading == loading)&&(identical(other.error, error) || other.error == error)&&const DeepCollectionEquality().equals(other.sections, _sections)&&const DeepCollectionEquality().equals(other.actions, _actions)&&const DeepCollectionEquality().equals(other.values, _values)&&const DeepCollectionEquality().equals(other.userInfo, _userInfo)&&(identical(other.canShowUserInfo, canShowUserInfo) || other.canShowUserInfo == canShowUserInfo)&&(identical(other.loginSupported, loginSupported) || other.loginSupported == loginSupported)&&(identical(other.loginTitle, loginTitle) || other.loginTitle == loginTitle)&&(identical(other.loginSubtitle, loginSubtitle) || other.loginSubtitle == loginSubtitle)&&(identical(other.detailSupported, detailSupported) || other.detailSupported == detailSupported)&&(identical(other.loadingUserInfo, loadingUserInfo) || other.loadingUserInfo == loadingUserInfo)&&(identical(other.userInfoError, userInfoError) || other.userInfoError == userInfoError));
}


@override
int get hashCode {
    return Object.hash(runtimeType,loading,error,const DeepCollectionEquality().hash(_sections),const DeepCollectionEquality().hash(_actions),const DeepCollectionEquality().hash(_values),const DeepCollectionEquality().hash(_userInfo),canShowUserInfo,loginSupported,loginTitle,loginSubtitle,detailSupported,loadingUserInfo,userInfoError);
}

@override
String toString() {
    return 'PluginSettingsState(loading: $loading, error: $error, sections: $sections, actions: $actions, values: $values, userInfo: $userInfo, canShowUserInfo: $canShowUserInfo, loginSupported: $loginSupported, loginTitle: $loginTitle, loginSubtitle: $loginSubtitle, detailSupported: $detailSupported, loadingUserInfo: $loadingUserInfo, userInfoError: $userInfoError)';
}


}

/// @nodoc
abstract mixin class _$PluginSettingsStateCopyWith<$Res> implements $PluginSettingsStateCopyWith<$Res> {
  factory _$PluginSettingsStateCopyWith(_PluginSettingsState value, $Res Function(_PluginSettingsState) _then) = __$PluginSettingsStateCopyWithImpl;
@override @useResult
$Res call({
 bool loading, String error, List<Map<String, dynamic>> sections, List<Map<String, dynamic>> actions, Map<String, dynamic> values, Map<String, dynamic> userInfo, bool canShowUserInfo, bool loginSupported, String loginTitle, String loginSubtitle, bool detailSupported, bool loadingUserInfo, String userInfoError
});




}
/// @nodoc
class __$PluginSettingsStateCopyWithImpl<$Res>
    implements _$PluginSettingsStateCopyWith<$Res> {
  __$PluginSettingsStateCopyWithImpl(this._self, this._then);

  final _PluginSettingsState _self;
  final $Res Function(_PluginSettingsState) _then;

/// Create a copy of PluginSettingsState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? loading = null,Object? error = null,Object? sections = null,Object? actions = null,Object? values = null,Object? userInfo = null,Object? canShowUserInfo = null,Object? loginSupported = null,Object? loginTitle = null,Object? loginSubtitle = null,Object? detailSupported = null,Object? loadingUserInfo = null,Object? userInfoError = null,}) {
  return _then(_PluginSettingsState(
loading: null == loading ? _self.loading : loading // ignore: cast_nullable_to_non_nullable
as bool,error: null == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as String,sections: null == sections ? _self._sections : sections // ignore: cast_nullable_to_non_nullable
as List<Map<String, dynamic>>,actions: null == actions ? _self._actions : actions // ignore: cast_nullable_to_non_nullable
as List<Map<String, dynamic>>,values: null == values ? _self._values : values // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,userInfo: null == userInfo ? _self._userInfo : userInfo // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,canShowUserInfo: null == canShowUserInfo ? _self.canShowUserInfo : canShowUserInfo // ignore: cast_nullable_to_non_nullable
as bool,loginSupported: null == loginSupported ? _self.loginSupported : loginSupported // ignore: cast_nullable_to_non_nullable
as bool,loginTitle: null == loginTitle ? _self.loginTitle : loginTitle // ignore: cast_nullable_to_non_nullable
as String,loginSubtitle: null == loginSubtitle ? _self.loginSubtitle : loginSubtitle // ignore: cast_nullable_to_non_nullable
as String,detailSupported: null == detailSupported ? _self.detailSupported : detailSupported // ignore: cast_nullable_to_non_nullable
as bool,loadingUserInfo: null == loadingUserInfo ? _self.loadingUserInfo : loadingUserInfo // ignore: cast_nullable_to_non_nullable
as bool,userInfoError: null == userInfoError ? _self.userInfoError : userInfoError // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
