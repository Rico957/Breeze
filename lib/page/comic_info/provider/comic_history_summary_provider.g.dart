// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'comic_history_summary_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// 单次进入漫画详情页时的阅读历史摘要（横幅与 FAB 的唯一展示源）。
///
/// 通过 `ComicInfoPage` 局部 `ProviderScope` 隔离；阅读页通过
/// `onHistorySummaryChanged` 回调写入，若详情页已销毁则 `ref.mounted` 自动跳过。

@ProviderFor(ComicHistorySummary)
final comicHistorySummaryProvider = ComicHistorySummaryProvider._();

/// 单次进入漫画详情页时的阅读历史摘要（横幅与 FAB 的唯一展示源）。
///
/// 通过 `ComicInfoPage` 局部 `ProviderScope` 隔离；阅读页通过
/// `onHistorySummaryChanged` 回调写入，若详情页已销毁则 `ref.mounted` 自动跳过。
final class ComicHistorySummaryProvider
    extends $NotifierProvider<ComicHistorySummary, String> {
  /// 单次进入漫画详情页时的阅读历史摘要（横幅与 FAB 的唯一展示源）。
  ///
  /// 通过 `ComicInfoPage` 局部 `ProviderScope` 隔离；阅读页通过
  /// `onHistorySummaryChanged` 回调写入，若详情页已销毁则 `ref.mounted` 自动跳过。
  ComicHistorySummaryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'comicHistorySummaryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$comicHistorySummaryHash();

  @$internal
  @override
  ComicHistorySummary create() => ComicHistorySummary();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String>(value),
    );
  }
}

String _$comicHistorySummaryHash() =>
    r'28009195a7cc93fe5e8538bd92989d5f048837d5';

/// 单次进入漫画详情页时的阅读历史摘要（横幅与 FAB 的唯一展示源）。
///
/// 通过 `ComicInfoPage` 局部 `ProviderScope` 隔离；阅读页通过
/// `onHistorySummaryChanged` 回调写入，若详情页已销毁则 `ref.mounted` 自动跳过。

abstract class _$ComicHistorySummary extends $Notifier<String> {
  String build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<String, String>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<String, String>,
              String,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// 是否有阅读历史摘要（原子派生 Provider，供 FAB / 按钮细粒度订阅）。

@ProviderFor(comicHasHistorySummary)
final comicHasHistorySummaryProvider = ComicHasHistorySummaryProvider._();

/// 是否有阅读历史摘要（原子派生 Provider，供 FAB / 按钮细粒度订阅）。

final class ComicHasHistorySummaryProvider
    extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  /// 是否有阅读历史摘要（原子派生 Provider，供 FAB / 按钮细粒度订阅）。
  ComicHasHistorySummaryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'comicHasHistorySummaryProvider',
        isAutoDispose: false,
        dependencies: <ProviderOrFamily>[comicHistorySummaryProvider],
        $allTransitiveDependencies: <ProviderOrFamily>[
          ComicHasHistorySummaryProvider.$allTransitiveDependencies0,
        ],
      );

  static final $allTransitiveDependencies0 = comicHistorySummaryProvider;

  @override
  String debugGetCreateSourceHash() => _$comicHasHistorySummaryHash();

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    return comicHasHistorySummary(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$comicHasHistorySummaryHash() =>
    r'0813b80e2265783c37cdf64d1b041c7613041f1e';
