// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reader_interaction_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(ReaderProgress)
final readerProgressProvider = ReaderProgressProvider._();

final class ReaderProgressProvider
    extends $NotifierProvider<ReaderProgress, ReaderProgressState> {
  ReaderProgressProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'readerProgressProvider',
        isAutoDispose: false,
        dependencies: <ProviderOrFamily>[readerTotalSlotsProvider],
        $allTransitiveDependencies: <ProviderOrFamily>{
          ReaderProgressProvider.$allTransitiveDependencies0,
          ReaderProgressProvider.$allTransitiveDependencies1,
          ReaderProgressProvider.$allTransitiveDependencies2,
          ReaderProgressProvider.$allTransitiveDependencies3,
          ReaderProgressProvider.$allTransitiveDependencies4,
          ReaderProgressProvider.$allTransitiveDependencies5,
        },
      );

  static final $allTransitiveDependencies0 = readerTotalSlotsProvider;
  static final $allTransitiveDependencies1 =
      ReaderTotalSlotsProvider.$allTransitiveDependencies0;
  static final $allTransitiveDependencies2 =
      ReaderTotalSlotsProvider.$allTransitiveDependencies1;
  static final $allTransitiveDependencies3 =
      ReaderTotalSlotsProvider.$allTransitiveDependencies2;
  static final $allTransitiveDependencies4 =
      ReaderTotalSlotsProvider.$allTransitiveDependencies3;
  static final $allTransitiveDependencies5 =
      ReaderTotalSlotsProvider.$allTransitiveDependencies4;

  @override
  String debugGetCreateSourceHash() => _$readerProgressHash();

  @$internal
  @override
  ReaderProgress create() => ReaderProgress();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ReaderProgressState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ReaderProgressState>(value),
    );
  }
}

String _$readerProgressHash() => r'948d9a22d211e1c92b9411b74075d476b73d4374';

abstract class _$ReaderProgress extends $Notifier<ReaderProgressState> {
  ReaderProgressState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<ReaderProgressState, ReaderProgressState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<ReaderProgressState, ReaderProgressState>,
              ReaderProgressState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// 顶/底菜单栏显隐（原子 Provider，组件直接 `ref.watch(readerMenuVisibleProvider)`）。

@ProviderFor(ReaderMenuVisible)
final readerMenuVisibleProvider = ReaderMenuVisibleProvider._();

/// 顶/底菜单栏显隐（原子 Provider，组件直接 `ref.watch(readerMenuVisibleProvider)`）。
final class ReaderMenuVisibleProvider
    extends $NotifierProvider<ReaderMenuVisible, bool> {
  /// 顶/底菜单栏显隐（原子 Provider，组件直接 `ref.watch(readerMenuVisibleProvider)`）。
  ReaderMenuVisibleProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'readerMenuVisibleProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$readerMenuVisibleHash();

  @$internal
  @override
  ReaderMenuVisible create() => ReaderMenuVisible();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$readerMenuVisibleHash() => r'3d6b850c05e5766ce86a17741b7011d610b8fe1a';

/// 顶/底菜单栏显隐（原子 Provider，组件直接 `ref.watch(readerMenuVisibleProvider)`）。

abstract class _$ReaderMenuVisible extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// 桌面端全屏态（原子 Provider，仅 AppBar 全屏图标监听）。

@ProviderFor(ReaderDesktopFullscreen)
final readerDesktopFullscreenProvider = ReaderDesktopFullscreenProvider._();

/// 桌面端全屏态（原子 Provider，仅 AppBar 全屏图标监听）。
final class ReaderDesktopFullscreenProvider
    extends $NotifierProvider<ReaderDesktopFullscreen, bool> {
  /// 桌面端全屏态（原子 Provider，仅 AppBar 全屏图标监听）。
  ReaderDesktopFullscreenProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'readerDesktopFullscreenProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$readerDesktopFullscreenHash();

  @$internal
  @override
  ReaderDesktopFullscreen create() => ReaderDesktopFullscreen();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$readerDesktopFullscreenHash() =>
    r'9b4b5ec415bc015c164dba99861e1b1e6fb8656d';

/// 桌面端全屏态（原子 Provider，仅 AppBar 全屏图标监听）。

abstract class _$ReaderDesktopFullscreen extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// 自动阅读手动暂停态（原子 Provider，仅自动阅读悬浮按钮监听）。

@ProviderFor(ReaderAutoReadPaused)
final readerAutoReadPausedProvider = ReaderAutoReadPausedProvider._();

/// 自动阅读手动暂停态（原子 Provider，仅自动阅读悬浮按钮监听）。
final class ReaderAutoReadPausedProvider
    extends $NotifierProvider<ReaderAutoReadPaused, bool> {
  /// 自动阅读手动暂停态（原子 Provider，仅自动阅读悬浮按钮监听）。
  ReaderAutoReadPausedProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'readerAutoReadPausedProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$readerAutoReadPausedHash();

  @$internal
  @override
  ReaderAutoReadPaused create() => ReaderAutoReadPaused();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$readerAutoReadPausedHash() =>
    r'b69d6a2e0a5c778b34180287814a6e3ea877280a';

/// 自动阅读手动暂停态（原子 Provider，仅自动阅读悬浮按钮监听）。

abstract class _$ReaderAutoReadPaused extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(ReaderZoomState)
final readerZoomStateProvider = ReaderZoomStateProvider._();

final class ReaderZoomStateProvider
    extends $NotifierProvider<ReaderZoomState, ReaderZoomSnapshot> {
  ReaderZoomStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'readerZoomStateProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$readerZoomStateHash();

  @$internal
  @override
  ReaderZoomState create() => ReaderZoomState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ReaderZoomSnapshot value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ReaderZoomSnapshot>(value),
    );
  }
}

String _$readerZoomStateHash() => r'149cb7b022b7af39ebbdcd613efa6d6bdd2b3cd8';

abstract class _$ReaderZoomState extends $Notifier<ReaderZoomSnapshot> {
  ReaderZoomSnapshot build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<ReaderZoomSnapshot, ReaderZoomSnapshot>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<ReaderZoomSnapshot, ReaderZoomSnapshot>,
              ReaderZoomSnapshot,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// 智能高清模式下的单图按需派生 Provider（autoDispose family）。
///
/// 未放大时直接短路返回 `false`，绝不订阅 `currentSlot`；
/// 正常滚动翻页时所有已挂载图片 0 次重建。

@ProviderFor(readerShouldUpgradeImage)
final readerShouldUpgradeImageProvider = ReaderShouldUpgradeImageFamily._();

/// 智能高清模式下的单图按需派生 Provider（autoDispose family）。
///
/// 未放大时直接短路返回 `false`，绝不订阅 `currentSlot`；
/// 正常滚动翻页时所有已挂载图片 0 次重建。

final class ReaderShouldUpgradeImageProvider
    extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  /// 智能高清模式下的单图按需派生 Provider（autoDispose family）。
  ///
  /// 未放大时直接短路返回 `false`，绝不订阅 `currentSlot`；
  /// 正常滚动翻页时所有已挂载图片 0 次重建。
  ReaderShouldUpgradeImageProvider._({
    required ReaderShouldUpgradeImageFamily super.from,
    required ({int slotIndex, bool isColumn}) super.argument,
  }) : super(
         retry: null,
         name: r'readerShouldUpgradeImageProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  static final $allTransitiveDependencies0 = readerZoomStateProvider;
  static final $allTransitiveDependencies1 = readerProgressProvider;
  static final $allTransitiveDependencies2 =
      ReaderProgressProvider.$allTransitiveDependencies0;
  static final $allTransitiveDependencies3 =
      ReaderProgressProvider.$allTransitiveDependencies1;
  static final $allTransitiveDependencies4 =
      ReaderProgressProvider.$allTransitiveDependencies2;
  static final $allTransitiveDependencies5 =
      ReaderProgressProvider.$allTransitiveDependencies3;
  static final $allTransitiveDependencies6 =
      ReaderProgressProvider.$allTransitiveDependencies4;
  static final $allTransitiveDependencies7 =
      ReaderProgressProvider.$allTransitiveDependencies5;

  @override
  String debugGetCreateSourceHash() => _$readerShouldUpgradeImageHash();

  @override
  String toString() {
    return r'readerShouldUpgradeImageProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    final argument = this.argument as ({int slotIndex, bool isColumn});
    return readerShouldUpgradeImage(
      ref,
      slotIndex: argument.slotIndex,
      isColumn: argument.isColumn,
    );
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is ReaderShouldUpgradeImageProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$readerShouldUpgradeImageHash() =>
    r'a06eb1fd62245671cda7afa13ecf1a2841337cef';

/// 智能高清模式下的单图按需派生 Provider（autoDispose family）。
///
/// 未放大时直接短路返回 `false`，绝不订阅 `currentSlot`；
/// 正常滚动翻页时所有已挂载图片 0 次重建。

final class ReaderShouldUpgradeImageFamily extends $Family
    with $FunctionalFamilyOverride<bool, ({int slotIndex, bool isColumn})> {
  ReaderShouldUpgradeImageFamily._()
    : super(
        retry: null,
        name: r'readerShouldUpgradeImageProvider',
        dependencies: <ProviderOrFamily>[
          readerZoomStateProvider,
          readerProgressProvider,
        ],
        $allTransitiveDependencies: <ProviderOrFamily>{
          ReaderShouldUpgradeImageProvider.$allTransitiveDependencies0,
          ReaderShouldUpgradeImageProvider.$allTransitiveDependencies1,
          ReaderShouldUpgradeImageProvider.$allTransitiveDependencies2,
          ReaderShouldUpgradeImageProvider.$allTransitiveDependencies3,
          ReaderShouldUpgradeImageProvider.$allTransitiveDependencies4,
          ReaderShouldUpgradeImageProvider.$allTransitiveDependencies5,
          ReaderShouldUpgradeImageProvider.$allTransitiveDependencies6,
          ReaderShouldUpgradeImageProvider.$allTransitiveDependencies7,
        },
        isAutoDispose: true,
      );

  /// 智能高清模式下的单图按需派生 Provider（autoDispose family）。
  ///
  /// 未放大时直接短路返回 `false`，绝不订阅 `currentSlot`；
  /// 正常滚动翻页时所有已挂载图片 0 次重建。

  ReaderShouldUpgradeImageProvider call({
    required int slotIndex,
    required bool isColumn,
  }) => ReaderShouldUpgradeImageProvider._(
    argument: (slotIndex: slotIndex, isColumn: isColumn),
    from: this,
  );

  @override
  String toString() => r'readerShouldUpgradeImageProvider';
}

/// 横向墨水屏遮罩用的“当前页是否为本槽位”按需 family Provider（autoDispose）。

@ProviderFor(readerIsActiveRowSlot)
final readerIsActiveRowSlotProvider = ReaderIsActiveRowSlotFamily._();

/// 横向墨水屏遮罩用的“当前页是否为本槽位”按需 family Provider（autoDispose）。

final class ReaderIsActiveRowSlotProvider
    extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  /// 横向墨水屏遮罩用的“当前页是否为本槽位”按需 family Provider（autoDispose）。
  ReaderIsActiveRowSlotProvider._({
    required ReaderIsActiveRowSlotFamily super.from,
    required int super.argument,
  }) : super(
         retry: null,
         name: r'readerIsActiveRowSlotProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  static final $allTransitiveDependencies0 = readerProgressProvider;
  static final $allTransitiveDependencies1 =
      ReaderProgressProvider.$allTransitiveDependencies0;
  static final $allTransitiveDependencies2 =
      ReaderProgressProvider.$allTransitiveDependencies1;
  static final $allTransitiveDependencies3 =
      ReaderProgressProvider.$allTransitiveDependencies2;
  static final $allTransitiveDependencies4 =
      ReaderProgressProvider.$allTransitiveDependencies3;
  static final $allTransitiveDependencies5 =
      ReaderProgressProvider.$allTransitiveDependencies4;
  static final $allTransitiveDependencies6 =
      ReaderProgressProvider.$allTransitiveDependencies5;

  @override
  String debugGetCreateSourceHash() => _$readerIsActiveRowSlotHash();

  @override
  String toString() {
    return r'readerIsActiveRowSlotProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    final argument = this.argument as int;
    return readerIsActiveRowSlot(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is ReaderIsActiveRowSlotProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$readerIsActiveRowSlotHash() =>
    r'0b585a5afd65c91a04eaca84937289bdeb18d5c2';

/// 横向墨水屏遮罩用的“当前页是否为本槽位”按需 family Provider（autoDispose）。

final class ReaderIsActiveRowSlotFamily extends $Family
    with $FunctionalFamilyOverride<bool, int> {
  ReaderIsActiveRowSlotFamily._()
    : super(
        retry: null,
        name: r'readerIsActiveRowSlotProvider',
        dependencies: <ProviderOrFamily>[readerProgressProvider],
        $allTransitiveDependencies: <ProviderOrFamily>{
          ReaderIsActiveRowSlotProvider.$allTransitiveDependencies0,
          ReaderIsActiveRowSlotProvider.$allTransitiveDependencies1,
          ReaderIsActiveRowSlotProvider.$allTransitiveDependencies2,
          ReaderIsActiveRowSlotProvider.$allTransitiveDependencies3,
          ReaderIsActiveRowSlotProvider.$allTransitiveDependencies4,
          ReaderIsActiveRowSlotProvider.$allTransitiveDependencies5,
          ReaderIsActiveRowSlotProvider.$allTransitiveDependencies6,
        },
        isAutoDispose: true,
      );

  /// 横向墨水屏遮罩用的“当前页是否为本槽位”按需 family Provider（autoDispose）。

  ReaderIsActiveRowSlotProvider call(int slotIndex) =>
      ReaderIsActiveRowSlotProvider._(argument: slotIndex, from: this);

  @override
  String toString() => r'readerIsActiveRowSlotProvider';
}
