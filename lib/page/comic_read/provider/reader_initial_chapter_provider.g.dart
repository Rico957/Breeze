// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reader_initial_chapter_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// 首章异步加载 Provider（Riverpod 原生 `FutureProvider` / `AsyncValue`）。
///
/// - 替代原手写 `Status { initial, success, failure }` 状态机；
/// - 重试直接调用 `ref.invalidate(readerInitialChapterProvider)`；
/// - 下游 `readerImageSizeProvider` 与 `readerSeamlessProvider` 直接 `watch` 本 Provider，
///   加载完成后自动完成水合与初始化，不再由 Widget 手动 `bootstrap`。

@ProviderFor(readerInitialChapter)
final readerInitialChapterProvider = ReaderInitialChapterProvider._();

/// 首章异步加载 Provider（Riverpod 原生 `FutureProvider` / `AsyncValue`）。
///
/// - 替代原手写 `Status { initial, success, failure }` 状态机；
/// - 重试直接调用 `ref.invalidate(readerInitialChapterProvider)`；
/// - 下游 `readerImageSizeProvider` 与 `readerSeamlessProvider` 直接 `watch` 本 Provider，
///   加载完成后自动完成水合与初始化，不再由 Widget 手动 `bootstrap`。

final class ReaderInitialChapterProvider
    extends
        $FunctionalProvider<
          AsyncValue<LoadedInitialChapter?>,
          LoadedInitialChapter?,
          FutureOr<LoadedInitialChapter?>
        >
    with
        $FutureModifier<LoadedInitialChapter?>,
        $FutureProvider<LoadedInitialChapter?> {
  /// 首章异步加载 Provider（Riverpod 原生 `FutureProvider` / `AsyncValue`）。
  ///
  /// - 替代原手写 `Status { initial, success, failure }` 状态机；
  /// - 重试直接调用 `ref.invalidate(readerInitialChapterProvider)`；
  /// - 下游 `readerImageSizeProvider` 与 `readerSeamlessProvider` 直接 `watch` 本 Provider，
  ///   加载完成后自动完成水合与初始化，不再由 Widget 手动 `bootstrap`。
  ReaderInitialChapterProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'readerInitialChapterProvider',
        isAutoDispose: false,
        dependencies: <ProviderOrFamily>[readerSessionConfigProvider],
        $allTransitiveDependencies: <ProviderOrFamily>[
          ReaderInitialChapterProvider.$allTransitiveDependencies0,
        ],
      );

  static final $allTransitiveDependencies0 = readerSessionConfigProvider;

  @override
  String debugGetCreateSourceHash() => _$readerInitialChapterHash();

  @$internal
  @override
  $FutureProviderElement<LoadedInitialChapter?> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<LoadedInitialChapter?> create(Ref ref) {
    return readerInitialChapter(ref);
  }
}

String _$readerInitialChapterHash() =>
    r'281b0a90154cc68c423a3bb8cfc1c2018e376ca5';
