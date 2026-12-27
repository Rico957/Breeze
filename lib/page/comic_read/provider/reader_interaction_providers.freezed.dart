// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'reader_interaction_providers.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ReaderProgressState {

 int get currentSlot; double get sliderValue; bool get isSliderRolling; bool get isComicRolling;
/// Create a copy of ReaderProgressState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReaderProgressStateCopyWith<ReaderProgressState> get copyWith => _$ReaderProgressStateCopyWithImpl<ReaderProgressState>(this as ReaderProgressState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ReaderProgressState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReaderProgressState&&(identical(other.currentSlot, _this.currentSlot) || other.currentSlot == _this.currentSlot)&&(identical(other.sliderValue, _this.sliderValue) || other.sliderValue == _this.sliderValue)&&(identical(other.isSliderRolling, _this.isSliderRolling) || other.isSliderRolling == _this.isSliderRolling)&&(identical(other.isComicRolling, _this.isComicRolling) || other.isComicRolling == _this.isComicRolling));
}


@override
int get hashCode {
  final _this = this as ReaderProgressState;
  return Object.hash(runtimeType,_this.currentSlot,_this.sliderValue,_this.isSliderRolling,_this.isComicRolling);
}

@override
String toString() {
  final _this = this as ReaderProgressState;
  return 'ReaderProgressState(currentSlot: ${_this.currentSlot}, sliderValue: ${_this.sliderValue}, isSliderRolling: ${_this.isSliderRolling}, isComicRolling: ${_this.isComicRolling})';
}


}

/// @nodoc
abstract mixin class $ReaderProgressStateCopyWith<$Res>  {
  factory $ReaderProgressStateCopyWith(ReaderProgressState value, $Res Function(ReaderProgressState) _then) = _$ReaderProgressStateCopyWithImpl;
@useResult
$Res call({
 int currentSlot, double sliderValue, bool isSliderRolling, bool isComicRolling
});




}
/// @nodoc
class _$ReaderProgressStateCopyWithImpl<$Res>
    implements $ReaderProgressStateCopyWith<$Res> {
  _$ReaderProgressStateCopyWithImpl(this._self, this._then);

  final ReaderProgressState _self;
  final $Res Function(ReaderProgressState) _then;

/// Create a copy of ReaderProgressState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? currentSlot = null,Object? sliderValue = null,Object? isSliderRolling = null,Object? isComicRolling = null,}) {
  return _then(ReaderProgressState(
currentSlot: null == currentSlot ? _self.currentSlot : currentSlot // ignore: cast_nullable_to_non_nullable
as int,sliderValue: null == sliderValue ? _self.sliderValue : sliderValue // ignore: cast_nullable_to_non_nullable
as double,isSliderRolling: null == isSliderRolling ? _self.isSliderRolling : isSliderRolling // ignore: cast_nullable_to_non_nullable
as bool,isComicRolling: null == isComicRolling ? _self.isComicRolling : isComicRolling // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [ReaderProgressState].
extension ReaderProgressStatePatterns on ReaderProgressState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ReaderProgressState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ReaderProgressState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ReaderProgressState value)  $default,){
final _that = this;
switch (_that) {
case _ReaderProgressState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ReaderProgressState value)?  $default,){
final _that = this;
switch (_that) {
case _ReaderProgressState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int currentSlot,  double sliderValue,  bool isSliderRolling,  bool isComicRolling)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ReaderProgressState() when $default != null:
return $default(_that.currentSlot,_that.sliderValue,_that.isSliderRolling,_that.isComicRolling);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int currentSlot,  double sliderValue,  bool isSliderRolling,  bool isComicRolling)  $default,) {final _that = this;
switch (_that) {
case _ReaderProgressState():
return $default(_that.currentSlot,_that.sliderValue,_that.isSliderRolling,_that.isComicRolling);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int currentSlot,  double sliderValue,  bool isSliderRolling,  bool isComicRolling)?  $default,) {final _that = this;
switch (_that) {
case _ReaderProgressState() when $default != null:
return $default(_that.currentSlot,_that.sliderValue,_that.isSliderRolling,_that.isComicRolling);case _:
  return null;

}
}

}

/// @nodoc


class _ReaderProgressState implements ReaderProgressState {
  const _ReaderProgressState({this.currentSlot = 0, this.sliderValue = 0.0, this.isSliderRolling = false, this.isComicRolling = false});
  

@override@JsonKey() final  int currentSlot;
@override@JsonKey() final  double sliderValue;
@override@JsonKey() final  bool isSliderRolling;
@override@JsonKey() final  bool isComicRolling;

/// Create a copy of ReaderProgressState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReaderProgressStateCopyWith<_ReaderProgressState> get copyWith => __$ReaderProgressStateCopyWithImpl<_ReaderProgressState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ReaderProgressState&&(identical(other.currentSlot, currentSlot) || other.currentSlot == currentSlot)&&(identical(other.sliderValue, sliderValue) || other.sliderValue == sliderValue)&&(identical(other.isSliderRolling, isSliderRolling) || other.isSliderRolling == isSliderRolling)&&(identical(other.isComicRolling, isComicRolling) || other.isComicRolling == isComicRolling));
}


@override
int get hashCode {
    return Object.hash(runtimeType,currentSlot,sliderValue,isSliderRolling,isComicRolling);
}

@override
String toString() {
    return 'ReaderProgressState(currentSlot: $currentSlot, sliderValue: $sliderValue, isSliderRolling: $isSliderRolling, isComicRolling: $isComicRolling)';
}


}

/// @nodoc
abstract mixin class _$ReaderProgressStateCopyWith<$Res> implements $ReaderProgressStateCopyWith<$Res> {
  factory _$ReaderProgressStateCopyWith(_ReaderProgressState value, $Res Function(_ReaderProgressState) _then) = __$ReaderProgressStateCopyWithImpl;
@override @useResult
$Res call({
 int currentSlot, double sliderValue, bool isSliderRolling, bool isComicRolling
});




}
/// @nodoc
class __$ReaderProgressStateCopyWithImpl<$Res>
    implements _$ReaderProgressStateCopyWith<$Res> {
  __$ReaderProgressStateCopyWithImpl(this._self, this._then);

  final _ReaderProgressState _self;
  final $Res Function(_ReaderProgressState) _then;

/// Create a copy of ReaderProgressState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? currentSlot = null,Object? sliderValue = null,Object? isSliderRolling = null,Object? isComicRolling = null,}) {
  return _then(_ReaderProgressState(
currentSlot: null == currentSlot ? _self.currentSlot : currentSlot // ignore: cast_nullable_to_non_nullable
as int,sliderValue: null == sliderValue ? _self.sliderValue : sliderValue // ignore: cast_nullable_to_non_nullable
as double,isSliderRolling: null == isSliderRolling ? _self.isSliderRolling : isSliderRolling // ignore: cast_nullable_to_non_nullable
as bool,isComicRolling: null == isComicRolling ? _self.isComicRolling : isComicRolling // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
