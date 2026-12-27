// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reader_image_size_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// 图片尺寸运行时缓存与防抖落盘 Notifier。
///
/// 直接订阅 [readerInitialChapterProvider]：首章与本地缓存就绪时自动水合，
/// 不再需要 Widget 层手动调 `configureForChapter`；退出阅读页时通过
/// `ref.onDispose` 自动把未落盘尺寸写入磁盘。

@ProviderFor(ReaderImageSize)
final readerImageSizeProvider = ReaderImageSizeProvider._();

/// 图片尺寸运行时缓存与防抖落盘 Notifier。
///
/// 直接订阅 [readerInitialChapterProvider]：首章与本地缓存就绪时自动水合，
/// 不再需要 Widget 层手动调 `configureForChapter`；退出阅读页时通过
/// `ref.onDispose` 自动把未落盘尺寸写入磁盘。
final class ReaderImageSizeProvider
    extends $NotifierProvider<ReaderImageSize, ImageSizeState> {
  /// 图片尺寸运行时缓存与防抖落盘 Notifier。
  ///
  /// 直接订阅 [readerInitialChapterProvider]：首章与本地缓存就绪时自动水合，
  /// 不再需要 Widget 层手动调 `configureForChapter`；退出阅读页时通过
  /// `ref.onDispose` 自动把未落盘尺寸写入磁盘。
  ReaderImageSizeProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'readerImageSizeProvider',
        isAutoDispose: false,
        dependencies: <ProviderOrFamily>[
          readerSessionConfigProvider,
          readerInitialChapterProvider,
        ],
        $allTransitiveDependencies: <ProviderOrFamily>[
          ReaderImageSizeProvider.$allTransitiveDependencies0,
          ReaderImageSizeProvider.$allTransitiveDependencies1,
        ],
      );

  static final $allTransitiveDependencies0 = readerSessionConfigProvider;
  static final $allTransitiveDependencies1 = readerInitialChapterProvider;

  @override
  String debugGetCreateSourceHash() => _$readerImageSizeHash();

  @$internal
  @override
  ReaderImageSize create() => ReaderImageSize();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ImageSizeState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ImageSizeState>(value),
    );
  }
}

String _$readerImageSizeHash() => r'925d610235cb8bf84c6b64e3cd599165afabb110';

/// 图片尺寸运行时缓存与防抖落盘 Notifier。
///
/// 直接订阅 [readerInitialChapterProvider]：首章与本地缓存就绪时自动水合，
/// 不再需要 Widget 层手动调 `configureForChapter`；退出阅读页时通过
/// `ref.onDispose` 自动把未落盘尺寸写入磁盘。

abstract class _$ReaderImageSize extends $Notifier<ImageSizeState> {
  ImageSizeState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<ImageSizeState, ImageSizeState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<ImageSizeState, ImageSizeState>,
              ImageSizeState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// 单张图片槽位尺寸的按需 family Provider（autoDispose）。
///
/// 槽位滚出屏幕释放后自动回收订阅；仅当该 [cacheIndex] 对应尺寸变化时通知。

@ProviderFor(readerSlotImageSize)
final readerSlotImageSizeProvider = ReaderSlotImageSizeFamily._();

/// 单张图片槽位尺寸的按需 family Provider（autoDispose）。
///
/// 槽位滚出屏幕释放后自动回收订阅；仅当该 [cacheIndex] 对应尺寸变化时通知。

final class ReaderSlotImageSizeProvider
    extends $FunctionalProvider<Size, Size, Size>
    with $Provider<Size> {
  /// 单张图片槽位尺寸的按需 family Provider（autoDispose）。
  ///
  /// 槽位滚出屏幕释放后自动回收订阅；仅当该 [cacheIndex] 对应尺寸变化时通知。
  ReaderSlotImageSizeProvider._({
    required ReaderSlotImageSizeFamily super.from,
    required int super.argument,
  }) : super(
         retry: null,
         name: r'readerSlotImageSizeProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  static final $allTransitiveDependencies0 = readerImageSizeProvider;
  static final $allTransitiveDependencies1 =
      ReaderImageSizeProvider.$allTransitiveDependencies0;
  static final $allTransitiveDependencies2 =
      ReaderImageSizeProvider.$allTransitiveDependencies1;

  @override
  String debugGetCreateSourceHash() => _$readerSlotImageSizeHash();

  @override
  String toString() {
    return r'readerSlotImageSizeProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<Size> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Size create(Ref ref) {
    final argument = this.argument as int;
    return readerSlotImageSize(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Size value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Size>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is ReaderSlotImageSizeProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$readerSlotImageSizeHash() =>
    r'dfc5450a0cd3d3a9230e07a5b507b7ddce03f71f';

/// 单张图片槽位尺寸的按需 family Provider（autoDispose）。
///
/// 槽位滚出屏幕释放后自动回收订阅；仅当该 [cacheIndex] 对应尺寸变化时通知。

final class ReaderSlotImageSizeFamily extends $Family
    with $FunctionalFamilyOverride<Size, int> {
  ReaderSlotImageSizeFamily._()
    : super(
        retry: null,
        name: r'readerSlotImageSizeProvider',
        dependencies: <ProviderOrFamily>[readerImageSizeProvider],
        $allTransitiveDependencies: <ProviderOrFamily>[
          ReaderSlotImageSizeProvider.$allTransitiveDependencies0,
          ReaderSlotImageSizeProvider.$allTransitiveDependencies1,
          ReaderSlotImageSizeProvider.$allTransitiveDependencies2,
        ],
        isAutoDispose: true,
      );

  /// 单张图片槽位尺寸的按需 family Provider（autoDispose）。
  ///
  /// 槽位滚出屏幕释放后自动回收订阅；仅当该 [cacheIndex] 对应尺寸变化时通知。

  ReaderSlotImageSizeProvider call(int cacheIndex) =>
      ReaderSlotImageSizeProvider._(argument: cacheIndex, from: this);

  @override
  String toString() => r'readerSlotImageSizeProvider';
}

/// 条漫双页槽位左右两张图片尺寸的按需 family Provider（autoDispose）。

@ProviderFor(readerDoubleSlotImageSize)
final readerDoubleSlotImageSizeProvider = ReaderDoubleSlotImageSizeFamily._();

/// 条漫双页槽位左右两张图片尺寸的按需 family Provider（autoDispose）。

final class ReaderDoubleSlotImageSizeProvider
    extends $FunctionalProvider<(Size, Size), (Size, Size), (Size, Size)>
    with $Provider<(Size, Size)> {
  /// 条漫双页槽位左右两张图片尺寸的按需 family Provider（autoDispose）。
  ReaderDoubleSlotImageSizeProvider._({
    required ReaderDoubleSlotImageSizeFamily super.from,
    required ({int? leftCacheIndex, int? rightCacheIndex}) super.argument,
  }) : super(
         retry: null,
         name: r'readerDoubleSlotImageSizeProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  static final $allTransitiveDependencies0 = readerImageSizeProvider;
  static final $allTransitiveDependencies1 =
      ReaderImageSizeProvider.$allTransitiveDependencies0;
  static final $allTransitiveDependencies2 =
      ReaderImageSizeProvider.$allTransitiveDependencies1;

  @override
  String debugGetCreateSourceHash() => _$readerDoubleSlotImageSizeHash();

  @override
  String toString() {
    return r'readerDoubleSlotImageSizeProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $ProviderElement<(Size, Size)> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  (Size, Size) create(Ref ref) {
    final argument =
        this.argument as ({int? leftCacheIndex, int? rightCacheIndex});
    return readerDoubleSlotImageSize(
      ref,
      leftCacheIndex: argument.leftCacheIndex,
      rightCacheIndex: argument.rightCacheIndex,
    );
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue((Size, Size) value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<(Size, Size)>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is ReaderDoubleSlotImageSizeProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$readerDoubleSlotImageSizeHash() =>
    r'7c85f3562c86f8570f0e284f285cd98df5ed3597';

/// 条漫双页槽位左右两张图片尺寸的按需 family Provider（autoDispose）。

final class ReaderDoubleSlotImageSizeFamily extends $Family
    with
        $FunctionalFamilyOverride<
          (Size, Size),
          ({int? leftCacheIndex, int? rightCacheIndex})
        > {
  ReaderDoubleSlotImageSizeFamily._()
    : super(
        retry: null,
        name: r'readerDoubleSlotImageSizeProvider',
        dependencies: <ProviderOrFamily>[readerImageSizeProvider],
        $allTransitiveDependencies: <ProviderOrFamily>[
          ReaderDoubleSlotImageSizeProvider.$allTransitiveDependencies0,
          ReaderDoubleSlotImageSizeProvider.$allTransitiveDependencies1,
          ReaderDoubleSlotImageSizeProvider.$allTransitiveDependencies2,
        ],
        isAutoDispose: true,
      );

  /// 条漫双页槽位左右两张图片尺寸的按需 family Provider（autoDispose）。

  ReaderDoubleSlotImageSizeProvider call({
    int? leftCacheIndex,
    int? rightCacheIndex,
  }) => ReaderDoubleSlotImageSizeProvider._(
    argument: (
      leftCacheIndex: leftCacheIndex,
      rightCacheIndex: rightCacheIndex,
    ),
    from: this,
  );

  @override
  String toString() => r'readerDoubleSlotImageSizeProvider';
}
