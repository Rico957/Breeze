// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reader_seamless_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// 半无缝章节拼接状态机 Notifier。
///
/// 直接订阅 [readerInitialChapterProvider]：首章加载成功后自动组装初始章节队列、
/// 边缘过渡卡片与首轮邻章预取，不再依赖 Widget 手动调 `bootstrap`。

@ProviderFor(ReaderSeamless)
final readerSeamlessProvider = ReaderSeamlessProvider._();

/// 半无缝章节拼接状态机 Notifier。
///
/// 直接订阅 [readerInitialChapterProvider]：首章加载成功后自动组装初始章节队列、
/// 边缘过渡卡片与首轮邻章预取，不再依赖 Widget 手动调 `bootstrap`。
final class ReaderSeamlessProvider
    extends $NotifierProvider<ReaderSeamless, ReaderSeamlessState> {
  /// 半无缝章节拼接状态机 Notifier。
  ///
  /// 直接订阅 [readerInitialChapterProvider]：首章加载成功后自动组装初始章节队列、
  /// 边缘过渡卡片与首轮邻章预取，不再依赖 Widget 手动调 `bootstrap`。
  ReaderSeamlessProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'readerSeamlessProvider',
        isAutoDispose: false,
        dependencies: <ProviderOrFamily>[
          readerSessionConfigProvider,
          readerChapterCatalogProvider,
          readerInitialChapterProvider,
        ],
        $allTransitiveDependencies: <ProviderOrFamily>[
          ReaderSeamlessProvider.$allTransitiveDependencies0,
          ReaderSeamlessProvider.$allTransitiveDependencies1,
          ReaderSeamlessProvider.$allTransitiveDependencies2,
        ],
      );

  static final $allTransitiveDependencies0 = readerSessionConfigProvider;
  static final $allTransitiveDependencies1 = readerChapterCatalogProvider;
  static final $allTransitiveDependencies2 = readerInitialChapterProvider;

  @override
  String debugGetCreateSourceHash() => _$readerSeamlessHash();

  @$internal
  @override
  ReaderSeamless create() => ReaderSeamless();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ReaderSeamlessState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ReaderSeamlessState>(value),
    );
  }
}

String _$readerSeamlessHash() => r'885440b3cae62008a4c9bde4667574debee5ff16';

/// 半无缝章节拼接状态机 Notifier。
///
/// 直接订阅 [readerInitialChapterProvider]：首章加载成功后自动组装初始章节队列、
/// 边缘过渡卡片与首轮邻章预取，不再依赖 Widget 手动调 `bootstrap`。

abstract class _$ReaderSeamless extends $Notifier<ReaderSeamlessState> {
  ReaderSeamlessState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<ReaderSeamlessState, ReaderSeamlessState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<ReaderSeamlessState, ReaderSeamlessState>,
              ReaderSeamlessState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// 预计算的槽位布局快照（派生缓存 Provider）。
///
/// 仅在已加载章节、可见过渡卡片状态或影响分槽的三个阅读设置（双页、首页留白、
/// 章节衔接卡片）变化时重算；后台静默预取或滚动换章均不会触发重算与重建。

@ProviderFor(readerSlotLayout)
final readerSlotLayoutProvider = ReaderSlotLayoutProvider._();

/// 预计算的槽位布局快照（派生缓存 Provider）。
///
/// 仅在已加载章节、可见过渡卡片状态或影响分槽的三个阅读设置（双页、首页留白、
/// 章节衔接卡片）变化时重算；后台静默预取或滚动换章均不会触发重算与重建。

final class ReaderSlotLayoutProvider
    extends
        $FunctionalProvider<
          ReaderSlotLayout,
          ReaderSlotLayout,
          ReaderSlotLayout
        >
    with $Provider<ReaderSlotLayout> {
  /// 预计算的槽位布局快照（派生缓存 Provider）。
  ///
  /// 仅在已加载章节、可见过渡卡片状态或影响分槽的三个阅读设置（双页、首页留白、
  /// 章节衔接卡片）变化时重算；后台静默预取或滚动换章均不会触发重算与重建。
  ReaderSlotLayoutProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'readerSlotLayoutProvider',
        isAutoDispose: false,
        dependencies: <ProviderOrFamily>[
          readerSessionConfigProvider,
          readerChapterCatalogProvider,
          readerSeamlessProvider,
        ],
        $allTransitiveDependencies: <ProviderOrFamily>{
          ReaderSlotLayoutProvider.$allTransitiveDependencies0,
          ReaderSlotLayoutProvider.$allTransitiveDependencies1,
          ReaderSlotLayoutProvider.$allTransitiveDependencies2,
          ReaderSlotLayoutProvider.$allTransitiveDependencies3,
        },
      );

  static final $allTransitiveDependencies0 = readerSessionConfigProvider;
  static final $allTransitiveDependencies1 = readerChapterCatalogProvider;
  static final $allTransitiveDependencies2 = readerSeamlessProvider;
  static final $allTransitiveDependencies3 =
      ReaderSeamlessProvider.$allTransitiveDependencies2;

  @override
  String debugGetCreateSourceHash() => _$readerSlotLayoutHash();

  @$internal
  @override
  $ProviderElement<ReaderSlotLayout> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ReaderSlotLayout create(Ref ref) {
    return readerSlotLayout(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ReaderSlotLayout value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ReaderSlotLayout>(value),
    );
  }
}

String _$readerSlotLayoutHash() => r'e2abd23003fda98192a2e0948a8100360e352681';

/// 当前视图的总槽位数（直接派生自布局快照，不再在别处维护副本）。

@ProviderFor(readerTotalSlots)
final readerTotalSlotsProvider = ReaderTotalSlotsProvider._();

/// 当前视图的总槽位数（直接派生自布局快照，不再在别处维护副本）。

final class ReaderTotalSlotsProvider extends $FunctionalProvider<int, int, int>
    with $Provider<int> {
  /// 当前视图的总槽位数（直接派生自布局快照，不再在别处维护副本）。
  ReaderTotalSlotsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'readerTotalSlotsProvider',
        isAutoDispose: false,
        dependencies: <ProviderOrFamily>[readerSlotLayoutProvider],
        $allTransitiveDependencies: <ProviderOrFamily>{
          ReaderTotalSlotsProvider.$allTransitiveDependencies0,
          ReaderTotalSlotsProvider.$allTransitiveDependencies1,
          ReaderTotalSlotsProvider.$allTransitiveDependencies2,
          ReaderTotalSlotsProvider.$allTransitiveDependencies3,
          ReaderTotalSlotsProvider.$allTransitiveDependencies4,
        },
      );

  static final $allTransitiveDependencies0 = readerSlotLayoutProvider;
  static final $allTransitiveDependencies1 =
      ReaderSlotLayoutProvider.$allTransitiveDependencies0;
  static final $allTransitiveDependencies2 =
      ReaderSlotLayoutProvider.$allTransitiveDependencies1;
  static final $allTransitiveDependencies3 =
      ReaderSlotLayoutProvider.$allTransitiveDependencies2;
  static final $allTransitiveDependencies4 =
      ReaderSlotLayoutProvider.$allTransitiveDependencies3;

  @override
  String debugGetCreateSourceHash() => _$readerTotalSlotsHash();

  @$internal
  @override
  $ProviderElement<int> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  int create(Ref ref) {
    return readerTotalSlots(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$readerTotalSlotsHash() => r'd83418412b379f6244ed60818d95593c2aad4bed';

/// 当前活跃章节（仅在活跃章节变化时通知）。

@ProviderFor(readerCurrentChapter)
final readerCurrentChapterProvider = ReaderCurrentChapterProvider._();

/// 当前活跃章节（仅在活跃章节变化时通知）。

final class ReaderCurrentChapterProvider
    extends
        $FunctionalProvider<
          SeamlessChapter?,
          SeamlessChapter?,
          SeamlessChapter?
        >
    with $Provider<SeamlessChapter?> {
  /// 当前活跃章节（仅在活跃章节变化时通知）。
  ReaderCurrentChapterProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'readerCurrentChapterProvider',
        isAutoDispose: false,
        dependencies: <ProviderOrFamily>[readerSeamlessProvider],
        $allTransitiveDependencies: <ProviderOrFamily>{
          ReaderCurrentChapterProvider.$allTransitiveDependencies0,
          ReaderCurrentChapterProvider.$allTransitiveDependencies1,
          ReaderCurrentChapterProvider.$allTransitiveDependencies2,
          ReaderCurrentChapterProvider.$allTransitiveDependencies3,
        },
      );

  static final $allTransitiveDependencies0 = readerSeamlessProvider;
  static final $allTransitiveDependencies1 =
      ReaderSeamlessProvider.$allTransitiveDependencies0;
  static final $allTransitiveDependencies2 =
      ReaderSeamlessProvider.$allTransitiveDependencies1;
  static final $allTransitiveDependencies3 =
      ReaderSeamlessProvider.$allTransitiveDependencies2;

  @override
  String debugGetCreateSourceHash() => _$readerCurrentChapterHash();

  @$internal
  @override
  $ProviderElement<SeamlessChapter?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  SeamlessChapter? create(Ref ref) {
    return readerCurrentChapter(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SeamlessChapter? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SeamlessChapter?>(value),
    );
  }
}

String _$readerCurrentChapterHash() =>
    r'e3b86ea1f519d33783104c5509af96ec70e80374';

/// 上下章边界是否还可加载（仅在首尾章节变化时通知）。

@ProviderFor(readerBoundaryCapability)
final readerBoundaryCapabilityProvider = ReaderBoundaryCapabilityProvider._();

/// 上下章边界是否还可加载（仅在首尾章节变化时通知）。

final class ReaderBoundaryCapabilityProvider
    extends
        $FunctionalProvider<
          ({bool canLoadNext, bool canLoadPrev}),
          ({bool canLoadNext, bool canLoadPrev}),
          ({bool canLoadNext, bool canLoadPrev})
        >
    with $Provider<({bool canLoadNext, bool canLoadPrev})> {
  /// 上下章边界是否还可加载（仅在首尾章节变化时通知）。
  ReaderBoundaryCapabilityProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'readerBoundaryCapabilityProvider',
        isAutoDispose: false,
        dependencies: <ProviderOrFamily>[
          readerChapterCatalogProvider,
          readerSeamlessProvider,
        ],
        $allTransitiveDependencies: <ProviderOrFamily>{
          ReaderBoundaryCapabilityProvider.$allTransitiveDependencies0,
          ReaderBoundaryCapabilityProvider.$allTransitiveDependencies1,
          ReaderBoundaryCapabilityProvider.$allTransitiveDependencies2,
          ReaderBoundaryCapabilityProvider.$allTransitiveDependencies3,
        },
      );

  static final $allTransitiveDependencies0 = readerChapterCatalogProvider;
  static final $allTransitiveDependencies1 =
      ReaderChapterCatalogProvider.$allTransitiveDependencies0;
  static final $allTransitiveDependencies2 = readerSeamlessProvider;
  static final $allTransitiveDependencies3 =
      ReaderSeamlessProvider.$allTransitiveDependencies2;

  @override
  String debugGetCreateSourceHash() => _$readerBoundaryCapabilityHash();

  @$internal
  @override
  $ProviderElement<({bool canLoadNext, bool canLoadPrev})> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ({bool canLoadNext, bool canLoadPrev}) create(Ref ref) {
    return readerBoundaryCapability(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(({bool canLoadNext, bool canLoadPrev}) value) {
    return $ProviderOverride(
      origin: this,
      providerOverride:
          $SyncValueProvider<({bool canLoadNext, bool canLoadPrev})>(value),
    );
  }
}

String _$readerBoundaryCapabilityHash() =>
    r'46a601519e925af4506b28f601268e15c44c8027';

/// 当前活跃章节的槽位范围（供进度条与页码浮层独立监听）。

@ProviderFor(readerChapterSlotRange)
final readerChapterSlotRangeProvider = ReaderChapterSlotRangeProvider._();

/// 当前活跃章节的槽位范围（供进度条与页码浮层独立监听）。

final class ReaderChapterSlotRangeProvider
    extends
        $FunctionalProvider<
          ({int slotCount, int startSlot}),
          ({int slotCount, int startSlot}),
          ({int slotCount, int startSlot})
        >
    with $Provider<({int slotCount, int startSlot})> {
  /// 当前活跃章节的槽位范围（供进度条与页码浮层独立监听）。
  ReaderChapterSlotRangeProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'readerChapterSlotRangeProvider',
        isAutoDispose: false,
        dependencies: <ProviderOrFamily>[readerSeamlessProvider],
        $allTransitiveDependencies: <ProviderOrFamily>{
          ReaderChapterSlotRangeProvider.$allTransitiveDependencies0,
          ReaderChapterSlotRangeProvider.$allTransitiveDependencies1,
          ReaderChapterSlotRangeProvider.$allTransitiveDependencies2,
          ReaderChapterSlotRangeProvider.$allTransitiveDependencies3,
        },
      );

  static final $allTransitiveDependencies0 = readerSeamlessProvider;
  static final $allTransitiveDependencies1 =
      ReaderSeamlessProvider.$allTransitiveDependencies0;
  static final $allTransitiveDependencies2 =
      ReaderSeamlessProvider.$allTransitiveDependencies1;
  static final $allTransitiveDependencies3 =
      ReaderSeamlessProvider.$allTransitiveDependencies2;

  @override
  String debugGetCreateSourceHash() => _$readerChapterSlotRangeHash();

  @$internal
  @override
  $ProviderElement<({int slotCount, int startSlot})> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ({int slotCount, int startSlot}) create(Ref ref) {
    return readerChapterSlotRange(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(({int slotCount, int startSlot}) value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<({int slotCount, int startSlot})>(
        value,
      ),
    );
  }
}

String _$readerChapterSlotRangeHash() =>
    r'182b71b84ebb13aa76872eb0808c8782b7c4031f';
