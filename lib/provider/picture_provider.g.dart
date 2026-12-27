// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'picture_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// 按 [PictureInfo] 缓存并加载图片路径。
///
/// 使用 Riverpod `FutureProvider.autoDispose.family` 自动按值去重并管理取消与释放；
/// 失败时通过 `ref.invalidate(cachedPictureProvider(...))` 触发重试。

@ProviderFor(cachedPicture)
final cachedPictureProvider = CachedPictureFamily._();

/// 按 [PictureInfo] 缓存并加载图片路径。
///
/// 使用 Riverpod `FutureProvider.autoDispose.family` 自动按值去重并管理取消与释放；
/// 失败时通过 `ref.invalidate(cachedPictureProvider(...))` 触发重试。

final class CachedPictureProvider
    extends $FunctionalProvider<AsyncValue<String>, String, FutureOr<String>>
    with $FutureModifier<String>, $FutureProvider<String> {
  /// 按 [PictureInfo] 缓存并加载图片路径。
  ///
  /// 使用 Riverpod `FutureProvider.autoDispose.family` 自动按值去重并管理取消与释放；
  /// 失败时通过 `ref.invalidate(cachedPictureProvider(...))` 触发重试。
  CachedPictureProvider._({
    required CachedPictureFamily super.from,
    required ({PictureInfo pictureInfo, bool usePlugin}) super.argument,
  }) : super(
         retry: _noRetry,
         name: r'cachedPictureProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$cachedPictureHash();

  @override
  String toString() {
    return r'cachedPictureProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $FutureProviderElement<String> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<String> create(Ref ref) {
    final argument =
        this.argument as ({PictureInfo pictureInfo, bool usePlugin});
    return cachedPicture(
      ref,
      pictureInfo: argument.pictureInfo,
      usePlugin: argument.usePlugin,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is CachedPictureProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$cachedPictureHash() => r'380f48dd8e5d0fc0817377f1172919de42155649';

/// 按 [PictureInfo] 缓存并加载图片路径。
///
/// 使用 Riverpod `FutureProvider.autoDispose.family` 自动按值去重并管理取消与释放；
/// 失败时通过 `ref.invalidate(cachedPictureProvider(...))` 触发重试。

final class CachedPictureFamily extends $Family
    with
        $FunctionalFamilyOverride<
          FutureOr<String>,
          ({PictureInfo pictureInfo, bool usePlugin})
        > {
  CachedPictureFamily._()
    : super(
        retry: _noRetry,
        name: r'cachedPictureProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// 按 [PictureInfo] 缓存并加载图片路径。
  ///
  /// 使用 Riverpod `FutureProvider.autoDispose.family` 自动按值去重并管理取消与释放；
  /// 失败时通过 `ref.invalidate(cachedPictureProvider(...))` 触发重试。

  CachedPictureProvider call({
    required PictureInfo pictureInfo,
    bool usePlugin = true,
  }) => CachedPictureProvider._(
    argument: (pictureInfo: pictureInfo, usePlugin: usePlugin),
    from: this,
  );

  @override
  String toString() => r'cachedPictureProvider';
}
