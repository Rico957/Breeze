// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'discover_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Discover 页 Notifier：订阅全局 [pluginRegistryProvider] 并保持 `togglingUuids`。

@ProviderFor(Discover)
final discoverProvider = DiscoverProvider._();

/// Discover 页 Notifier：订阅全局 [pluginRegistryProvider] 并保持 `togglingUuids`。
final class DiscoverProvider
    extends $NotifierProvider<Discover, DiscoverState> {
  /// Discover 页 Notifier：订阅全局 [pluginRegistryProvider] 并保持 `togglingUuids`。
  DiscoverProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'discoverProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$discoverHash();

  @$internal
  @override
  Discover create() => Discover();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DiscoverState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DiscoverState>(value),
    );
  }
}

String _$discoverHash() => r'0b6de3c5d5d3ce0051a9645461b50faca970c0c1';

/// Discover 页 Notifier：订阅全局 [pluginRegistryProvider] 并保持 `togglingUuids`。

abstract class _$Discover extends $Notifier<DiscoverState> {
  DiscoverState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<DiscoverState, DiscoverState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<DiscoverState, DiscoverState>,
              DiscoverState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// 单个插件卡片的按需派生 Provider（仅在自身状态变化时重建）。

@ProviderFor(discoverPluginCard)
final discoverPluginCardProvider = DiscoverPluginCardFamily._();

/// 单个插件卡片的按需派生 Provider（仅在自身状态变化时重建）。

final class DiscoverPluginCardProvider
    extends
        $FunctionalProvider<
          ({
            String? error,
            Map<String, dynamic>? info,
            PluginRuntimeState? plugin,
            bool toggling,
          }),
          ({
            String? error,
            Map<String, dynamic>? info,
            PluginRuntimeState? plugin,
            bool toggling,
          }),
          ({
            String? error,
            Map<String, dynamic>? info,
            PluginRuntimeState? plugin,
            bool toggling,
          })
        >
    with
        $Provider<
          ({
            String? error,
            Map<String, dynamic>? info,
            PluginRuntimeState? plugin,
            bool toggling,
          })
        > {
  /// 单个插件卡片的按需派生 Provider（仅在自身状态变化时重建）。
  DiscoverPluginCardProvider._({
    required DiscoverPluginCardFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'discoverPluginCardProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$discoverPluginCardHash();

  @override
  String toString() {
    return r'discoverPluginCardProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<
    ({
      String? error,
      Map<String, dynamic>? info,
      PluginRuntimeState? plugin,
      bool toggling,
    })
  >
  $createElement($ProviderPointer pointer) => $ProviderElement(pointer);

  @override
  ({
    String? error,
    Map<String, dynamic>? info,
    PluginRuntimeState? plugin,
    bool toggling,
  })
  create(Ref ref) {
    final argument = this.argument as String;
    return discoverPluginCard(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(
    ({
      String? error,
      Map<String, dynamic>? info,
      PluginRuntimeState? plugin,
      bool toggling,
    })
    value,
  ) {
    return $ProviderOverride(
      origin: this,
      providerOverride:
          $SyncValueProvider<
            ({
              String? error,
              Map<String, dynamic>? info,
              PluginRuntimeState? plugin,
              bool toggling,
            })
          >(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is DiscoverPluginCardProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$discoverPluginCardHash() =>
    r'011f3651760d32f2303608e8055bed9359acdd14';

/// 单个插件卡片的按需派生 Provider（仅在自身状态变化时重建）。

final class DiscoverPluginCardFamily extends $Family
    with
        $FunctionalFamilyOverride<
          ({
            String? error,
            Map<String, dynamic>? info,
            PluginRuntimeState? plugin,
            bool toggling,
          }),
          String
        > {
  DiscoverPluginCardFamily._()
    : super(
        retry: null,
        name: r'discoverPluginCardProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// 单个插件卡片的按需派生 Provider（仅在自身状态变化时重建）。

  DiscoverPluginCardProvider call(String uuid) =>
      DiscoverPluginCardProvider._(argument: uuid, from: this);

  @override
  String toString() => r'discoverPluginCardProvider';
}
