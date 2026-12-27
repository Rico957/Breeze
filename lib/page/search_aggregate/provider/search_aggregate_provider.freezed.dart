// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'search_aggregate_provider.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AggregateSearchState {

 AggregateSearchStatus get status; Map<String, List<dynamic>> get results; Map<String, String> get errors; Map<String, bool> get selectedSources; Set<String> get refreshingSources; bool get showHasResults; bool get showErrors;
/// Create a copy of AggregateSearchState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AggregateSearchStateCopyWith<AggregateSearchState> get copyWith => _$AggregateSearchStateCopyWithImpl<AggregateSearchState>(this as AggregateSearchState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AggregateSearchState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AggregateSearchState&&(identical(other.status, _this.status) || other.status == _this.status)&&const DeepCollectionEquality().equals(other.results, _this.results)&&const DeepCollectionEquality().equals(other.errors, _this.errors)&&const DeepCollectionEquality().equals(other.selectedSources, _this.selectedSources)&&const DeepCollectionEquality().equals(other.refreshingSources, _this.refreshingSources)&&(identical(other.showHasResults, _this.showHasResults) || other.showHasResults == _this.showHasResults)&&(identical(other.showErrors, _this.showErrors) || other.showErrors == _this.showErrors));
}


@override
int get hashCode {
  final _this = this as AggregateSearchState;
  return Object.hash(runtimeType,_this.status,const DeepCollectionEquality().hash(_this.results),const DeepCollectionEquality().hash(_this.errors),const DeepCollectionEquality().hash(_this.selectedSources),const DeepCollectionEquality().hash(_this.refreshingSources),_this.showHasResults,_this.showErrors);
}

@override
String toString() {
  final _this = this as AggregateSearchState;
  return 'AggregateSearchState(status: ${_this.status}, results: ${_this.results}, errors: ${_this.errors}, selectedSources: ${_this.selectedSources}, refreshingSources: ${_this.refreshingSources}, showHasResults: ${_this.showHasResults}, showErrors: ${_this.showErrors})';
}


}

/// @nodoc
abstract mixin class $AggregateSearchStateCopyWith<$Res>  {
  factory $AggregateSearchStateCopyWith(AggregateSearchState value, $Res Function(AggregateSearchState) _then) = _$AggregateSearchStateCopyWithImpl;
@useResult
$Res call({
 AggregateSearchStatus status, Map<String, List<dynamic>> results, Map<String, String> errors, Map<String, bool> selectedSources, Set<String> refreshingSources, bool showHasResults, bool showErrors
});




}
/// @nodoc
class _$AggregateSearchStateCopyWithImpl<$Res>
    implements $AggregateSearchStateCopyWith<$Res> {
  _$AggregateSearchStateCopyWithImpl(this._self, this._then);

  final AggregateSearchState _self;
  final $Res Function(AggregateSearchState) _then;

/// Create a copy of AggregateSearchState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? results = null,Object? errors = null,Object? selectedSources = null,Object? refreshingSources = null,Object? showHasResults = null,Object? showErrors = null,}) {
  return _then(AggregateSearchState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AggregateSearchStatus,results: null == results ? _self.results : results // ignore: cast_nullable_to_non_nullable
as Map<String, List<dynamic>>,errors: null == errors ? _self.errors : errors // ignore: cast_nullable_to_non_nullable
as Map<String, String>,selectedSources: null == selectedSources ? _self.selectedSources : selectedSources // ignore: cast_nullable_to_non_nullable
as Map<String, bool>,refreshingSources: null == refreshingSources ? _self.refreshingSources : refreshingSources // ignore: cast_nullable_to_non_nullable
as Set<String>,showHasResults: null == showHasResults ? _self.showHasResults : showHasResults // ignore: cast_nullable_to_non_nullable
as bool,showErrors: null == showErrors ? _self.showErrors : showErrors // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [AggregateSearchState].
extension AggregateSearchStatePatterns on AggregateSearchState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AggregateSearchState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AggregateSearchState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AggregateSearchState value)  $default,){
final _that = this;
switch (_that) {
case _AggregateSearchState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AggregateSearchState value)?  $default,){
final _that = this;
switch (_that) {
case _AggregateSearchState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( AggregateSearchStatus status,  Map<String, List<dynamic>> results,  Map<String, String> errors,  Map<String, bool> selectedSources,  Set<String> refreshingSources,  bool showHasResults,  bool showErrors)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AggregateSearchState() when $default != null:
return $default(_that.status,_that.results,_that.errors,_that.selectedSources,_that.refreshingSources,_that.showHasResults,_that.showErrors);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( AggregateSearchStatus status,  Map<String, List<dynamic>> results,  Map<String, String> errors,  Map<String, bool> selectedSources,  Set<String> refreshingSources,  bool showHasResults,  bool showErrors)  $default,) {final _that = this;
switch (_that) {
case _AggregateSearchState():
return $default(_that.status,_that.results,_that.errors,_that.selectedSources,_that.refreshingSources,_that.showHasResults,_that.showErrors);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( AggregateSearchStatus status,  Map<String, List<dynamic>> results,  Map<String, String> errors,  Map<String, bool> selectedSources,  Set<String> refreshingSources,  bool showHasResults,  bool showErrors)?  $default,) {final _that = this;
switch (_that) {
case _AggregateSearchState() when $default != null:
return $default(_that.status,_that.results,_that.errors,_that.selectedSources,_that.refreshingSources,_that.showHasResults,_that.showErrors);case _:
  return null;

}
}

}

/// @nodoc


class _AggregateSearchState implements AggregateSearchState {
  const _AggregateSearchState({this.status = AggregateSearchStatus.initial,  Map<String, List<dynamic>> results = const <String, List<dynamic>>{},  Map<String, String> errors = const <String, String>{},  Map<String, bool> selectedSources = const <String, bool>{},  Set<String> refreshingSources = const <String>{}, this.showHasResults = true, this.showErrors = true}): _results = results,_errors = errors,_selectedSources = selectedSources,_refreshingSources = refreshingSources;
  

@override@JsonKey() final  AggregateSearchStatus status;
 final  Map<String, List<dynamic>> _results;
@override@JsonKey() Map<String, List<dynamic>> get results {
  if (_results is EqualUnmodifiableMapView) return _results;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_results);
}

 final  Map<String, String> _errors;
@override@JsonKey() Map<String, String> get errors {
  if (_errors is EqualUnmodifiableMapView) return _errors;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_errors);
}

 final  Map<String, bool> _selectedSources;
@override@JsonKey() Map<String, bool> get selectedSources {
  if (_selectedSources is EqualUnmodifiableMapView) return _selectedSources;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_selectedSources);
}

 final  Set<String> _refreshingSources;
@override@JsonKey() Set<String> get refreshingSources {
  if (_refreshingSources is EqualUnmodifiableSetView) return _refreshingSources;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_refreshingSources);
}

@override@JsonKey() final  bool showHasResults;
@override@JsonKey() final  bool showErrors;

/// Create a copy of AggregateSearchState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AggregateSearchStateCopyWith<_AggregateSearchState> get copyWith => __$AggregateSearchStateCopyWithImpl<_AggregateSearchState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AggregateSearchState&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other.results, _results)&&const DeepCollectionEquality().equals(other.errors, _errors)&&const DeepCollectionEquality().equals(other.selectedSources, _selectedSources)&&const DeepCollectionEquality().equals(other.refreshingSources, _refreshingSources)&&(identical(other.showHasResults, showHasResults) || other.showHasResults == showHasResults)&&(identical(other.showErrors, showErrors) || other.showErrors == showErrors));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,const DeepCollectionEquality().hash(_results),const DeepCollectionEquality().hash(_errors),const DeepCollectionEquality().hash(_selectedSources),const DeepCollectionEquality().hash(_refreshingSources),showHasResults,showErrors);
}

@override
String toString() {
    return 'AggregateSearchState(status: $status, results: $results, errors: $errors, selectedSources: $selectedSources, refreshingSources: $refreshingSources, showHasResults: $showHasResults, showErrors: $showErrors)';
}


}

/// @nodoc
abstract mixin class _$AggregateSearchStateCopyWith<$Res> implements $AggregateSearchStateCopyWith<$Res> {
  factory _$AggregateSearchStateCopyWith(_AggregateSearchState value, $Res Function(_AggregateSearchState) _then) = __$AggregateSearchStateCopyWithImpl;
@override @useResult
$Res call({
 AggregateSearchStatus status, Map<String, List<dynamic>> results, Map<String, String> errors, Map<String, bool> selectedSources, Set<String> refreshingSources, bool showHasResults, bool showErrors
});




}
/// @nodoc
class __$AggregateSearchStateCopyWithImpl<$Res>
    implements _$AggregateSearchStateCopyWith<$Res> {
  __$AggregateSearchStateCopyWithImpl(this._self, this._then);

  final _AggregateSearchState _self;
  final $Res Function(_AggregateSearchState) _then;

/// Create a copy of AggregateSearchState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? results = null,Object? errors = null,Object? selectedSources = null,Object? refreshingSources = null,Object? showHasResults = null,Object? showErrors = null,}) {
  return _then(_AggregateSearchState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AggregateSearchStatus,results: null == results ? _self._results : results // ignore: cast_nullable_to_non_nullable
as Map<String, List<dynamic>>,errors: null == errors ? _self._errors : errors // ignore: cast_nullable_to_non_nullable
as Map<String, String>,selectedSources: null == selectedSources ? _self._selectedSources : selectedSources // ignore: cast_nullable_to_non_nullable
as Map<String, bool>,refreshingSources: null == refreshingSources ? _self._refreshingSources : refreshingSources // ignore: cast_nullable_to_non_nullable
as Set<String>,showHasResults: null == showHasResults ? _self.showHasResults : showHasResults // ignore: cast_nullable_to_non_nullable
as bool,showErrors: null == showErrors ? _self.showErrors : showErrors // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
