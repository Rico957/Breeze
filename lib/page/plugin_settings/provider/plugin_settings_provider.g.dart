// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'plugin_settings_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// 单个插件的设置页 Notifier（按插件 uuid [from] 隔离）。

@ProviderFor(PluginSettings)
final pluginSettingsProvider = PluginSettingsFamily._();

/// 单个插件的设置页 Notifier（按插件 uuid [from] 隔离）。
final class PluginSettingsProvider
    extends $NotifierProvider<PluginSettings, PluginSettingsState> {
  /// 单个插件的设置页 Notifier（按插件 uuid [from] 隔离）。
  PluginSettingsProvider._({
    required PluginSettingsFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'pluginSettingsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$pluginSettingsHash();

  @override
  String toString() {
    return r'pluginSettingsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  PluginSettings create() => PluginSettings();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PluginSettingsState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PluginSettingsState>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is PluginSettingsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$pluginSettingsHash() => r'f756cac0052137c689ec6dcc26f0d68461d873fe';

/// 单个插件的设置页 Notifier（按插件 uuid [from] 隔离）。

final class PluginSettingsFamily extends $Family
    with
        $ClassFamilyOverride<
          PluginSettings,
          PluginSettingsState,
          PluginSettingsState,
          PluginSettingsState,
          String
        > {
  PluginSettingsFamily._()
    : super(
        retry: null,
        name: r'pluginSettingsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// 单个插件的设置页 Notifier（按插件 uuid [from] 隔离）。

  PluginSettingsProvider call(String from) =>
      PluginSettingsProvider._(argument: from, from: this);

  @override
  String toString() => r'pluginSettingsProvider';
}

/// 单个插件的设置页 Notifier（按插件 uuid [from] 隔离）。

abstract class _$PluginSettings extends $Notifier<PluginSettingsState> {
  late final _$args = ref.$arg as String;
  String get from => _$args;

  PluginSettingsState build(String from);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<PluginSettingsState, PluginSettingsState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<PluginSettingsState, PluginSettingsState>,
              PluginSettingsState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
