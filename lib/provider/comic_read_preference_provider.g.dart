// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'comic_read_preference_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// 全局的本漫独立阅读设置：只有当前阅读页会 [bind]。
///
/// 显式指定 provider 名：riverpod_generator 会把类名里的 `Notifier` 后缀
/// 剥掉，不写 `name` 生成的是 `comicReadPreferenceProvider`。

@ProviderFor(ComicReadPreferenceNotifier)
final comicReadPreferenceNotifierProvider =
    ComicReadPreferenceNotifierProvider._();

/// 全局的本漫独立阅读设置：只有当前阅读页会 [bind]。
///
/// 显式指定 provider 名：riverpod_generator 会把类名里的 `Notifier` 后缀
/// 剥掉，不写 `name` 生成的是 `comicReadPreferenceProvider`。
final class ComicReadPreferenceNotifierProvider
    extends
        $NotifierProvider<
          ComicReadPreferenceNotifier,
          ComicReadPreferenceState
        > {
  /// 全局的本漫独立阅读设置：只有当前阅读页会 [bind]。
  ///
  /// 显式指定 provider 名：riverpod_generator 会把类名里的 `Notifier` 后缀
  /// 剥掉，不写 `name` 生成的是 `comicReadPreferenceProvider`。
  ComicReadPreferenceNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'comicReadPreferenceNotifierProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$comicReadPreferenceNotifierHash();

  @$internal
  @override
  ComicReadPreferenceNotifier create() => ComicReadPreferenceNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ComicReadPreferenceState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ComicReadPreferenceState>(value),
    );
  }
}

String _$comicReadPreferenceNotifierHash() =>
    r'9ce293a8ac4a1a326133e3ecf7151193fbe3ce3e';

/// 全局的本漫独立阅读设置：只有当前阅读页会 [bind]。
///
/// 显式指定 provider 名：riverpod_generator 会把类名里的 `Notifier` 后缀
/// 剥掉，不写 `name` 生成的是 `comicReadPreferenceProvider`。

abstract class _$ComicReadPreferenceNotifier
    extends $Notifier<ComicReadPreferenceState> {
  ComicReadPreferenceState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<ComicReadPreferenceState, ComicReadPreferenceState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<ComicReadPreferenceState, ComicReadPreferenceState>,
              ComicReadPreferenceState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// 当前阅读页有效阅读设置（全局 + 本漫覆盖合并结果）。
///
/// 仅订阅 `globalSettingNotifierProvider` 的 `readSetting` 子字段与
/// `comicReadPreferenceNotifierProvider` 的 `override` 字段，避免主题、书架、同步等
/// 无关全局设置变化时触发重算或导致阅读页重建；同时把 `resolveEffective` 合并结果
/// 缓存为单个 Provider，供各子组件按需 `select` 自己关心的字段。

@ProviderFor(effectiveReadSetting)
final effectiveReadSettingProvider = EffectiveReadSettingProvider._();

/// 当前阅读页有效阅读设置（全局 + 本漫覆盖合并结果）。
///
/// 仅订阅 `globalSettingNotifierProvider` 的 `readSetting` 子字段与
/// `comicReadPreferenceNotifierProvider` 的 `override` 字段，避免主题、书架、同步等
/// 无关全局设置变化时触发重算或导致阅读页重建；同时把 `resolveEffective` 合并结果
/// 缓存为单个 Provider，供各子组件按需 `select` 自己关心的字段。

final class EffectiveReadSettingProvider
    extends
        $FunctionalProvider<
          ReadSettingState,
          ReadSettingState,
          ReadSettingState
        >
    with $Provider<ReadSettingState> {
  /// 当前阅读页有效阅读设置（全局 + 本漫覆盖合并结果）。
  ///
  /// 仅订阅 `globalSettingNotifierProvider` 的 `readSetting` 子字段与
  /// `comicReadPreferenceNotifierProvider` 的 `override` 字段，避免主题、书架、同步等
  /// 无关全局设置变化时触发重算或导致阅读页重建；同时把 `resolveEffective` 合并结果
  /// 缓存为单个 Provider，供各子组件按需 `select` 自己关心的字段。
  EffectiveReadSettingProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'effectiveReadSettingProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$effectiveReadSettingHash();

  @$internal
  @override
  $ProviderElement<ReadSettingState> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ReadSettingState create(Ref ref) {
    return effectiveReadSetting(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ReadSettingState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ReadSettingState>(value),
    );
  }
}

String _$effectiveReadSettingHash() =>
    r'10c45ca052b7d09d8fd3cd32e0572388d82699a2';
