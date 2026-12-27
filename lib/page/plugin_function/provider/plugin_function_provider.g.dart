// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'plugin_function_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// 插件功能页异步数据加载 Provider。

@ProviderFor(pluginFunction)
final pluginFunctionProvider = PluginFunctionFamily._();

/// 插件功能页异步数据加载 Provider。

final class PluginFunctionProvider
    extends
        $FunctionalProvider<
          AsyncValue<PluginFunctionData>,
          PluginFunctionData,
          FutureOr<PluginFunctionData>
        >
    with
        $FutureModifier<PluginFunctionData>,
        $FutureProvider<PluginFunctionData> {
  /// 插件功能页异步数据加载 Provider。
  PluginFunctionProvider._({
    required PluginFunctionFamily super.from,
    required ({String from, String functionId}) super.argument,
  }) : super(
         retry: _noRetry,
         name: r'pluginFunctionProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$pluginFunctionHash();

  @override
  String toString() {
    return r'pluginFunctionProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $FutureProviderElement<PluginFunctionData> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<PluginFunctionData> create(Ref ref) {
    final argument = this.argument as ({String from, String functionId});
    return pluginFunction(
      ref,
      from: argument.from,
      functionId: argument.functionId,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is PluginFunctionProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$pluginFunctionHash() => r'f51747376126d4495d0ad7b7d82843f86c777951';

/// 插件功能页异步数据加载 Provider。

final class PluginFunctionFamily extends $Family
    with
        $FunctionalFamilyOverride<
          FutureOr<PluginFunctionData>,
          ({String from, String functionId})
        > {
  PluginFunctionFamily._()
    : super(
        retry: _noRetry,
        name: r'pluginFunctionProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// 插件功能页异步数据加载 Provider。

  PluginFunctionProvider call({
    required String from,
    required String functionId,
  }) => PluginFunctionProvider._(
    argument: (from: from, functionId: functionId),
    from: this,
  );

  @override
  String toString() => r'pluginFunctionProvider';
}
