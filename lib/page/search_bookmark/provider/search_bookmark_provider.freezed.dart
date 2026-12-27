// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'search_bookmark_provider.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SearchBookmarkState {

 SearchBookmarkStatus get status; List<SearchBookmark> get items; String get result; Set<String> get selectedSources; bool get sortAscending;
/// Create a copy of SearchBookmarkState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SearchBookmarkStateCopyWith<SearchBookmarkState> get copyWith => _$SearchBookmarkStateCopyWithImpl<SearchBookmarkState>(this as SearchBookmarkState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SearchBookmarkState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SearchBookmarkState&&(identical(other.status, _this.status) || other.status == _this.status)&&const DeepCollectionEquality().equals(other.items, _this.items)&&(identical(other.result, _this.result) || other.result == _this.result)&&const DeepCollectionEquality().equals(other.selectedSources, _this.selectedSources)&&(identical(other.sortAscending, _this.sortAscending) || other.sortAscending == _this.sortAscending));
}


@override
int get hashCode {
  final _this = this as SearchBookmarkState;
  return Object.hash(runtimeType,_this.status,const DeepCollectionEquality().hash(_this.items),_this.result,const DeepCollectionEquality().hash(_this.selectedSources),_this.sortAscending);
}

@override
String toString() {
  final _this = this as SearchBookmarkState;
  return 'SearchBookmarkState(status: ${_this.status}, items: ${_this.items}, result: ${_this.result}, selectedSources: ${_this.selectedSources}, sortAscending: ${_this.sortAscending})';
}


}

/// @nodoc
abstract mixin class $SearchBookmarkStateCopyWith<$Res>  {
  factory $SearchBookmarkStateCopyWith(SearchBookmarkState value, $Res Function(SearchBookmarkState) _then) = _$SearchBookmarkStateCopyWithImpl;
@useResult
$Res call({
 SearchBookmarkStatus status, List<SearchBookmark> items, String result, Set<String> selectedSources, bool sortAscending
});




}
/// @nodoc
class _$SearchBookmarkStateCopyWithImpl<$Res>
    implements $SearchBookmarkStateCopyWith<$Res> {
  _$SearchBookmarkStateCopyWithImpl(this._self, this._then);

  final SearchBookmarkState _self;
  final $Res Function(SearchBookmarkState) _then;

/// Create a copy of SearchBookmarkState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? items = null,Object? result = null,Object? selectedSources = null,Object? sortAscending = null,}) {
  return _then(SearchBookmarkState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as SearchBookmarkStatus,items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<SearchBookmark>,result: null == result ? _self.result : result // ignore: cast_nullable_to_non_nullable
as String,selectedSources: null == selectedSources ? _self.selectedSources : selectedSources // ignore: cast_nullable_to_non_nullable
as Set<String>,sortAscending: null == sortAscending ? _self.sortAscending : sortAscending // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [SearchBookmarkState].
extension SearchBookmarkStatePatterns on SearchBookmarkState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SearchBookmarkState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SearchBookmarkState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SearchBookmarkState value)  $default,){
final _that = this;
switch (_that) {
case _SearchBookmarkState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SearchBookmarkState value)?  $default,){
final _that = this;
switch (_that) {
case _SearchBookmarkState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( SearchBookmarkStatus status,  List<SearchBookmark> items,  String result,  Set<String> selectedSources,  bool sortAscending)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SearchBookmarkState() when $default != null:
return $default(_that.status,_that.items,_that.result,_that.selectedSources,_that.sortAscending);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( SearchBookmarkStatus status,  List<SearchBookmark> items,  String result,  Set<String> selectedSources,  bool sortAscending)  $default,) {final _that = this;
switch (_that) {
case _SearchBookmarkState():
return $default(_that.status,_that.items,_that.result,_that.selectedSources,_that.sortAscending);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( SearchBookmarkStatus status,  List<SearchBookmark> items,  String result,  Set<String> selectedSources,  bool sortAscending)?  $default,) {final _that = this;
switch (_that) {
case _SearchBookmarkState() when $default != null:
return $default(_that.status,_that.items,_that.result,_that.selectedSources,_that.sortAscending);case _:
  return null;

}
}

}

/// @nodoc


class _SearchBookmarkState extends SearchBookmarkState {
  const _SearchBookmarkState({this.status = SearchBookmarkStatus.initial,  List<SearchBookmark> items = const <SearchBookmark>[], this.result = '',  Set<String> selectedSources = const <String>{}, this.sortAscending = false}): _items = items,_selectedSources = selectedSources,super._();
  

@override@JsonKey() final  SearchBookmarkStatus status;
 final  List<SearchBookmark> _items;
@override@JsonKey() List<SearchBookmark> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

@override@JsonKey() final  String result;
 final  Set<String> _selectedSources;
@override@JsonKey() Set<String> get selectedSources {
  if (_selectedSources is EqualUnmodifiableSetView) return _selectedSources;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_selectedSources);
}

@override@JsonKey() final  bool sortAscending;

/// Create a copy of SearchBookmarkState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SearchBookmarkStateCopyWith<_SearchBookmarkState> get copyWith => __$SearchBookmarkStateCopyWithImpl<_SearchBookmarkState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SearchBookmarkState&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other.items, _items)&&(identical(other.result, result) || other.result == result)&&const DeepCollectionEquality().equals(other.selectedSources, _selectedSources)&&(identical(other.sortAscending, sortAscending) || other.sortAscending == sortAscending));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,const DeepCollectionEquality().hash(_items),result,const DeepCollectionEquality().hash(_selectedSources),sortAscending);
}

@override
String toString() {
    return 'SearchBookmarkState(status: $status, items: $items, result: $result, selectedSources: $selectedSources, sortAscending: $sortAscending)';
}


}

/// @nodoc
abstract mixin class _$SearchBookmarkStateCopyWith<$Res> implements $SearchBookmarkStateCopyWith<$Res> {
  factory _$SearchBookmarkStateCopyWith(_SearchBookmarkState value, $Res Function(_SearchBookmarkState) _then) = __$SearchBookmarkStateCopyWithImpl;
@override @useResult
$Res call({
 SearchBookmarkStatus status, List<SearchBookmark> items, String result, Set<String> selectedSources, bool sortAscending
});




}
/// @nodoc
class __$SearchBookmarkStateCopyWithImpl<$Res>
    implements _$SearchBookmarkStateCopyWith<$Res> {
  __$SearchBookmarkStateCopyWithImpl(this._self, this._then);

  final _SearchBookmarkState _self;
  final $Res Function(_SearchBookmarkState) _then;

/// Create a copy of SearchBookmarkState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? items = null,Object? result = null,Object? selectedSources = null,Object? sortAscending = null,}) {
  return _then(_SearchBookmarkState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as SearchBookmarkStatus,items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<SearchBookmark>,result: null == result ? _self.result : result // ignore: cast_nullable_to_non_nullable
as String,selectedSources: null == selectedSources ? _self._selectedSources : selectedSources // ignore: cast_nullable_to_non_nullable
as Set<String>,sortAscending: null == sortAscending ? _self.sortAscending : sortAscending // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
