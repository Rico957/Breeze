// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reader_session_config.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// 当前阅读页会话配置。
///
/// 在 `ComicReadPage` 的局部 `ProviderScope` 中通过 `overrideWithValue` 注入；
/// 独立组件测试未注入时默认返回 `null`。

@ProviderFor(readerSessionConfig)
final readerSessionConfigProvider = ReaderSessionConfigProvider._();

/// 当前阅读页会话配置。
///
/// 在 `ComicReadPage` 的局部 `ProviderScope` 中通过 `overrideWithValue` 注入；
/// 独立组件测试未注入时默认返回 `null`。

final class ReaderSessionConfigProvider
    extends
        $FunctionalProvider<
          ReaderSessionConfig?,
          ReaderSessionConfig?,
          ReaderSessionConfig?
        >
    with $Provider<ReaderSessionConfig?> {
  /// 当前阅读页会话配置。
  ///
  /// 在 `ComicReadPage` 的局部 `ProviderScope` 中通过 `overrideWithValue` 注入；
  /// 独立组件测试未注入时默认返回 `null`。
  ReaderSessionConfigProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'readerSessionConfigProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$readerSessionConfigHash();

  @$internal
  @override
  $ProviderElement<ReaderSessionConfig?> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ReaderSessionConfig? create(Ref ref) {
    return readerSessionConfig(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ReaderSessionConfig? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ReaderSessionConfig?>(value),
    );
  }
}

String _$readerSessionConfigHash() =>
    r'34bb8781997e5215ec42113e51b29efc2f22770b';

/// 当前漫画的只读章节目录索引（直接由会话配置派生）。

@ProviderFor(readerChapterCatalog)
final readerChapterCatalogProvider = ReaderChapterCatalogProvider._();

/// 当前漫画的只读章节目录索引（直接由会话配置派生）。

final class ReaderChapterCatalogProvider
    extends
        $FunctionalProvider<
          ReaderChapterCatalog,
          ReaderChapterCatalog,
          ReaderChapterCatalog
        >
    with $Provider<ReaderChapterCatalog> {
  /// 当前漫画的只读章节目录索引（直接由会话配置派生）。
  ReaderChapterCatalogProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'readerChapterCatalogProvider',
        isAutoDispose: false,
        dependencies: <ProviderOrFamily>[readerSessionConfigProvider],
        $allTransitiveDependencies: <ProviderOrFamily>[
          ReaderChapterCatalogProvider.$allTransitiveDependencies0,
        ],
      );

  static final $allTransitiveDependencies0 = readerSessionConfigProvider;

  @override
  String debugGetCreateSourceHash() => _$readerChapterCatalogHash();

  @$internal
  @override
  $ProviderElement<ReaderChapterCatalog> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ReaderChapterCatalog create(Ref ref) {
    return readerChapterCatalog(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ReaderChapterCatalog value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ReaderChapterCatalog>(value),
    );
  }
}

String _$readerChapterCatalogHash() =>
    r'a7154a95e848dceabffc1dc4dbaca4ad2f4d24da';
