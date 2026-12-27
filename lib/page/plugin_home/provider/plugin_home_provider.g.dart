// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'plugin_home_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(pluginHomeReadMemory)
final pluginHomeReadMemoryProvider = PluginHomeReadMemoryProvider._();

final class PluginHomeReadMemoryProvider
    extends
        $FunctionalProvider<
          PluginHomeReadMemoryFn,
          PluginHomeReadMemoryFn,
          PluginHomeReadMemoryFn
        >
    with $Provider<PluginHomeReadMemoryFn> {
  PluginHomeReadMemoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'pluginHomeReadMemoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$pluginHomeReadMemoryHash();

  @$internal
  @override
  $ProviderElement<PluginHomeReadMemoryFn> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  PluginHomeReadMemoryFn create(Ref ref) {
    return pluginHomeReadMemory(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PluginHomeReadMemoryFn value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PluginHomeReadMemoryFn>(value),
    );
  }
}

String _$pluginHomeReadMemoryHash() =>
    r'411e69f88385210c609722452ad2a6faa393d278';

@ProviderFor(pluginHomeWriteMemory)
final pluginHomeWriteMemoryProvider = PluginHomeWriteMemoryProvider._();

final class PluginHomeWriteMemoryProvider
    extends
        $FunctionalProvider<
          PluginHomeWriteMemoryFn,
          PluginHomeWriteMemoryFn,
          PluginHomeWriteMemoryFn
        >
    with $Provider<PluginHomeWriteMemoryFn> {
  PluginHomeWriteMemoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'pluginHomeWriteMemoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$pluginHomeWriteMemoryHash();

  @$internal
  @override
  $ProviderElement<PluginHomeWriteMemoryFn> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  PluginHomeWriteMemoryFn create(Ref ref) {
    return pluginHomeWriteMemory(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PluginHomeWriteMemoryFn value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PluginHomeWriteMemoryFn>(value),
    );
  }
}

String _$pluginHomeWriteMemoryHash() =>
    r'006a75fe93b364659fdf84c3f6292a9e6a9fc47c';

/// 插件首页 / 云端收藏 bundle 加载 Notifier（按 [PluginHomeMode] 隔离）。

@ProviderFor(PluginHome)
final pluginHomeProvider = PluginHomeFamily._();

/// 插件首页 / 云端收藏 bundle 加载 Notifier（按 [PluginHomeMode] 隔离）。
final class PluginHomeProvider
    extends $NotifierProvider<PluginHome, PluginHomeState> {
  /// 插件首页 / 云端收藏 bundle 加载 Notifier（按 [PluginHomeMode] 隔离）。
  PluginHomeProvider._({
    required PluginHomeFamily super.from,
    required PluginHomeMode super.argument,
  }) : super(
         retry: null,
         name: r'pluginHomeProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$pluginHomeHash();

  @override
  String toString() {
    return r'pluginHomeProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  PluginHome create() => PluginHome();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PluginHomeState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PluginHomeState>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is PluginHomeProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$pluginHomeHash() => r'a75235ddaed40290765642639e4afc7e2a4c6592';

/// 插件首页 / 云端收藏 bundle 加载 Notifier（按 [PluginHomeMode] 隔离）。

final class PluginHomeFamily extends $Family
    with
        $ClassFamilyOverride<
          PluginHome,
          PluginHomeState,
          PluginHomeState,
          PluginHomeState,
          PluginHomeMode
        > {
  PluginHomeFamily._()
    : super(
        retry: null,
        name: r'pluginHomeProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// 插件首页 / 云端收藏 bundle 加载 Notifier（按 [PluginHomeMode] 隔离）。

  PluginHomeProvider call(PluginHomeMode mode) =>
      PluginHomeProvider._(argument: mode, from: this);

  @override
  String toString() => r'pluginHomeProvider';
}

/// 插件首页 / 云端收藏 bundle 加载 Notifier（按 [PluginHomeMode] 隔离）。

abstract class _$PluginHome extends $Notifier<PluginHomeState> {
  late final _$args = ref.$arg as PluginHomeMode;
  PluginHomeMode get mode => _$args;

  PluginHomeState build(PluginHomeMode mode);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<PluginHomeState, PluginHomeState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<PluginHomeState, PluginHomeState>,
              PluginHomeState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
