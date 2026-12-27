// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'search_result_provider.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_SearchEvent _$SearchEventFromJson(Map<String, dynamic> json) => _SearchEvent(
  status:
      $enumDecodeNullable(_$SearchStatusEnumMap, json['status']) ??
      SearchStatus.initial,
  searchStates: json['searchStates'] == null
      ? const SearchStates()
      : SearchStates.fromJson(json['searchStates'] as Map<String, dynamic>),
  page: (json['page'] as num?)?.toInt() ?? 1,
);

Map<String, dynamic> _$SearchEventToJson(_SearchEvent instance) =>
    <String, dynamic>{
      'status': _$SearchStatusEnumMap[instance.status]!,
      'searchStates': instance.searchStates.toJson(),
      'page': instance.page,
    };

const _$SearchStatusEnumMap = {
  SearchStatus.initial: 'initial',
  SearchStatus.success: 'success',
  SearchStatus.failure: 'failure',
  SearchStatus.loadingMore: 'loadingMore',
  SearchStatus.getMoreFailure: 'getMoreFailure',
};

_SearchState _$SearchStateFromJson(Map<String, dynamic> json) => _SearchState(
  status:
      $enumDecodeNullable(_$SearchStatusEnumMap, json['status']) ??
      SearchStatus.initial,
  comics:
      (json['comics'] as List<dynamic>?)
          ?.map((e) => ComicNumber.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <ComicNumber>[],
  hasReachedMax: json['hasReachedMax'] as bool? ?? false,
  result: json['result'] as String? ?? '',
  searchEvent: json['searchEvent'] == null
      ? const SearchEvent()
      : SearchEvent.fromJson(json['searchEvent'] as Map<String, dynamic>),
);

Map<String, dynamic> _$SearchStateToJson(_SearchState instance) =>
    <String, dynamic>{
      'status': _$SearchStatusEnumMap[instance.status]!,
      'comics': instance.comics.map((e) => e.toJson()).toList(),
      'hasReachedMax': instance.hasReachedMax,
      'result': instance.result,
      'searchEvent': instance.searchEvent.toJson(),
    };

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// 搜索结果分页 Notifier（替代 `SearchBloc` + `throttleDroppable(100ms)`）。
///
/// 由 `SearchResultPage` 通过局部 `ProviderScope` 隔离，支持多层栈叠加。

@ProviderFor(SearchResult)
final searchResultProvider = SearchResultProvider._();

/// 搜索结果分页 Notifier（替代 `SearchBloc` + `throttleDroppable(100ms)`）。
///
/// 由 `SearchResultPage` 通过局部 `ProviderScope` 隔离，支持多层栈叠加。
final class SearchResultProvider
    extends $NotifierProvider<SearchResult, SearchState> {
  /// 搜索结果分页 Notifier（替代 `SearchBloc` + `throttleDroppable(100ms)`）。
  ///
  /// 由 `SearchResultPage` 通过局部 `ProviderScope` 隔离，支持多层栈叠加。
  SearchResultProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'searchResultProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$searchResultHash();

  @$internal
  @override
  SearchResult create() => SearchResult();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SearchState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SearchState>(value),
    );
  }
}

String _$searchResultHash() => r'd6251345e951e7d4085ceb8ade888188d6bde1c0';

/// 搜索结果分页 Notifier（替代 `SearchBloc` + `throttleDroppable(100ms)`）。
///
/// 由 `SearchResultPage` 通过局部 `ProviderScope` 隔离，支持多层栈叠加。

abstract class _$SearchResult extends $Notifier<SearchState> {
  SearchState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<SearchState, SearchState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<SearchState, SearchState>,
              SearchState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
