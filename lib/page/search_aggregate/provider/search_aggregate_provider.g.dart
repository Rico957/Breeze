// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'search_aggregate_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(aggregateSearchConfig)
final aggregateSearchConfigProvider = AggregateSearchConfigProvider._();

final class AggregateSearchConfigProvider
    extends
        $FunctionalProvider<
          AggregateSearchConfig?,
          AggregateSearchConfig?,
          AggregateSearchConfig?
        >
    with $Provider<AggregateSearchConfig?> {
  AggregateSearchConfigProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'aggregateSearchConfigProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$aggregateSearchConfigHash();

  @$internal
  @override
  $ProviderElement<AggregateSearchConfig?> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AggregateSearchConfig? create(Ref ref) {
    return aggregateSearchConfig(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AggregateSearchConfig? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AggregateSearchConfig?>(value),
    );
  }
}

String _$aggregateSearchConfigHash() =>
    r'9c3a9af68132419cdf2df323c7a1d89eeb0cf702';

/// 聚合搜索并发扇出 Notifier（按页面局部 `ProviderScope` 隔离）。

@ProviderFor(AggregateSearch)
final aggregateSearchProvider = AggregateSearchProvider._();

/// 聚合搜索并发扇出 Notifier（按页面局部 `ProviderScope` 隔离）。
final class AggregateSearchProvider
    extends $NotifierProvider<AggregateSearch, AggregateSearchState> {
  /// 聚合搜索并发扇出 Notifier（按页面局部 `ProviderScope` 隔离）。
  AggregateSearchProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'aggregateSearchProvider',
        isAutoDispose: false,
        dependencies: <ProviderOrFamily>[aggregateSearchConfigProvider],
        $allTransitiveDependencies: <ProviderOrFamily>[
          AggregateSearchProvider.$allTransitiveDependencies0,
        ],
      );

  static final $allTransitiveDependencies0 = aggregateSearchConfigProvider;

  @override
  String debugGetCreateSourceHash() => _$aggregateSearchHash();

  @$internal
  @override
  AggregateSearch create() => AggregateSearch();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AggregateSearchState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AggregateSearchState>(value),
    );
  }
}

String _$aggregateSearchHash() => r'99f7286984704e724123dca46b618e10acd61886';

/// 聚合搜索并发扇出 Notifier（按页面局部 `ProviderScope` 隔离）。

abstract class _$AggregateSearch extends $Notifier<AggregateSearchState> {
  AggregateSearchState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AggregateSearchState, AggregateSearchState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AggregateSearchState, AggregateSearchState>,
              AggregateSearchState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// 单个图源的聚合结果切片（并发返回时只重建对应图源分区）。

@ProviderFor(aggregateSourceSection)
final aggregateSourceSectionProvider = AggregateSourceSectionFamily._();

/// 单个图源的聚合结果切片（并发返回时只重建对应图源分区）。

final class AggregateSourceSectionProvider
    extends
        $FunctionalProvider<
          ({String? error, List<dynamic>? items, bool refreshing}),
          ({String? error, List<dynamic>? items, bool refreshing}),
          ({String? error, List<dynamic>? items, bool refreshing})
        >
    with $Provider<({String? error, List<dynamic>? items, bool refreshing})> {
  /// 单个图源的聚合结果切片（并发返回时只重建对应图源分区）。
  AggregateSourceSectionProvider._({
    required AggregateSourceSectionFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'aggregateSourceSectionProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  static final $allTransitiveDependencies0 = aggregateSearchProvider;
  static final $allTransitiveDependencies1 =
      AggregateSearchProvider.$allTransitiveDependencies0;

  @override
  String debugGetCreateSourceHash() => _$aggregateSourceSectionHash();

  @override
  String toString() {
    return r'aggregateSourceSectionProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<({String? error, List<dynamic>? items, bool refreshing})>
  $createElement($ProviderPointer pointer) => $ProviderElement(pointer);

  @override
  ({String? error, List<dynamic>? items, bool refreshing}) create(Ref ref) {
    final argument = this.argument as String;
    return aggregateSourceSection(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(
    ({String? error, List<dynamic>? items, bool refreshing}) value,
  ) {
    return $ProviderOverride(
      origin: this,
      providerOverride:
          $SyncValueProvider<
            ({String? error, List<dynamic>? items, bool refreshing})
          >(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is AggregateSourceSectionProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$aggregateSourceSectionHash() =>
    r'76bd905ff9b9846e09aee6ec526b8cecaf06879c';

/// 单个图源的聚合结果切片（并发返回时只重建对应图源分区）。

final class AggregateSourceSectionFamily extends $Family
    with
        $FunctionalFamilyOverride<
          ({String? error, List<dynamic>? items, bool refreshing}),
          String
        > {
  AggregateSourceSectionFamily._()
    : super(
        retry: null,
        name: r'aggregateSourceSectionProvider',
        dependencies: <ProviderOrFamily>[aggregateSearchProvider],
        $allTransitiveDependencies: <ProviderOrFamily>[
          AggregateSourceSectionProvider.$allTransitiveDependencies0,
          AggregateSourceSectionProvider.$allTransitiveDependencies1,
        ],
        isAutoDispose: true,
      );

  /// 单个图源的聚合结果切片（并发返回时只重建对应图源分区）。

  AggregateSourceSectionProvider call(String pluginId) =>
      AggregateSourceSectionProvider._(argument: pluginId, from: this);

  @override
  String toString() => r'aggregateSourceSectionProvider';
}
