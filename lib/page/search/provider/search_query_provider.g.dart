// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'search_query_provider.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_SearchStates _$SearchStatesFromJson(Map<String, dynamic> json) =>
    _SearchStates(
      from: json['from'] as String? ?? '',
      searchKeyword: json['searchKeyword'] as String? ?? '',
      pluginExtern:
          json['pluginExtern'] as Map<String, dynamic>? ??
          const <String, dynamic>{},
      aggregateSources:
          (json['aggregateSources'] as Map<String, dynamic>?)?.map(
            (k, e) => MapEntry(k, e as bool),
          ) ??
          const <String, bool>{},
      isSearchAggregate: json['isSearchAggregate'] as bool? ?? false,
      inputPluginExtern:
          json['inputPluginExtern'] as Map<String, dynamic>? ?? null,
    );

Map<String, dynamic> _$SearchStatesToJson(_SearchStates instance) =>
    <String, dynamic>{
      'from': instance.from,
      'searchKeyword': instance.searchKeyword,
      'pluginExtern': instance.pluginExtern,
      'aggregateSources': instance.aggregateSources,
    };

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// 当前搜索页面作用域绑定的会话 ID。

@ProviderFor(currentSearchSessionId)
final currentSearchSessionIdProvider = CurrentSearchSessionIdProvider._();

/// 当前搜索页面作用域绑定的会话 ID。

final class CurrentSearchSessionIdProvider
    extends $FunctionalProvider<String, String, String>
    with $Provider<String> {
  /// 当前搜索页面作用域绑定的会话 ID。
  CurrentSearchSessionIdProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'currentSearchSessionIdProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$currentSearchSessionIdHash();

  @$internal
  @override
  $ProviderElement<String> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  String create(Ref ref) {
    return currentSearchSessionId(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String>(value),
    );
  }
}

String _$currentSearchSessionIdHash() =>
    r'e57b1b382137512cb40dbc7e4c1fbf6a5851f734';

/// 按 [sessionId] 隔离且支持跨路由共享的搜索状态 Notifier。

@ProviderFor(SearchQuery)
final searchQueryProvider = SearchQueryFamily._();

/// 按 [sessionId] 隔离且支持跨路由共享的搜索状态 Notifier。
final class SearchQueryProvider
    extends $NotifierProvider<SearchQuery, SearchStates> {
  /// 按 [sessionId] 隔离且支持跨路由共享的搜索状态 Notifier。
  SearchQueryProvider._({
    required SearchQueryFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'searchQueryProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$searchQueryHash();

  @override
  String toString() {
    return r'searchQueryProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  SearchQuery create() => SearchQuery();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SearchStates value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SearchStates>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is SearchQueryProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$searchQueryHash() => r'6d8d80e96875c1dc41afed309da8b2e94195e6e4';

/// 按 [sessionId] 隔离且支持跨路由共享的搜索状态 Notifier。

final class SearchQueryFamily extends $Family
    with
        $ClassFamilyOverride<
          SearchQuery,
          SearchStates,
          SearchStates,
          SearchStates,
          String
        > {
  SearchQueryFamily._()
    : super(
        retry: null,
        name: r'searchQueryProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// 按 [sessionId] 隔离且支持跨路由共享的搜索状态 Notifier。

  SearchQueryProvider call(String sessionId) =>
      SearchQueryProvider._(argument: sessionId, from: this);

  @override
  String toString() => r'searchQueryProvider';
}

/// 按 [sessionId] 隔离且支持跨路由共享的搜索状态 Notifier。

abstract class _$SearchQuery extends $Notifier<SearchStates> {
  late final _$args = ref.$arg as String;
  String get sessionId => _$args;

  SearchStates build(String sessionId);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<SearchStates, SearchStates>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<SearchStates, SearchStates>,
              SearchStates,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}

/// 当前搜索会话的关键词（细粒度派生 Provider）。

@ProviderFor(currentSearchKeyword)
final currentSearchKeywordProvider = CurrentSearchKeywordProvider._();

/// 当前搜索会话的关键词（细粒度派生 Provider）。

final class CurrentSearchKeywordProvider
    extends $FunctionalProvider<String, String, String>
    with $Provider<String> {
  /// 当前搜索会话的关键词（细粒度派生 Provider）。
  CurrentSearchKeywordProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'currentSearchKeywordProvider',
        isAutoDispose: true,
        dependencies: <ProviderOrFamily>[currentSearchSessionIdProvider],
        $allTransitiveDependencies: <ProviderOrFamily>[
          CurrentSearchKeywordProvider.$allTransitiveDependencies0,
        ],
      );

  static final $allTransitiveDependencies0 = currentSearchSessionIdProvider;

  @override
  String debugGetCreateSourceHash() => _$currentSearchKeywordHash();

  @$internal
  @override
  $ProviderElement<String> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  String create(Ref ref) {
    return currentSearchKeyword(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String>(value),
    );
  }
}

String _$currentSearchKeywordHash() =>
    r'4a182248b65f0bbf5143ef8ff4c8652c08790128';
