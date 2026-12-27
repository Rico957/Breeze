import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:zephyr/main.dart';
import 'package:zephyr/network/http/plugin/unified_comic_plugin.dart';
import 'package:zephyr/network/http/plugin/unified_plugin_envelope.dart';
import 'package:zephyr/util/error/error_filter.dart';
import 'package:zephyr/util/json/json_value.dart';

part 'plugin_function_provider.freezed.dart';
part 'plugin_function_provider.g.dart';

@freezed
abstract class PluginFunctionData with _$PluginFunctionData {
  const factory PluginFunctionData({
    @Default(<String, dynamic>{}) Map<String, dynamic> scheme,
    @Default(<String, dynamic>{}) Map<String, dynamic> data,
  }) = _PluginFunctionData;
}

Duration? _noRetry(int retryCount, Object error) => null;

/// 插件功能页异步数据加载 Provider。
@Riverpod(retry: _noRetry)
Future<PluginFunctionData> pluginFunction(
  Ref ref, {
  required String from,
  required String functionId,
}) async {
  try {
    final response = await callUnifiedComicPlugin(
      from: from,
      fnPath: 'getFunctionPage',
      core: {'id': functionId},
      extern: const <String, dynamic>{},
    );
    final envelope = UnifiedPluginEnvelope.fromMap(
      response.data,
      source: response.source,
    );
    return PluginFunctionData(
      scheme: envelope.scheme,
      data: asJsonMap(envelope.data),
    );
  } catch (e) {
    logger.e(e);
    throw Exception(normalizeSearchErrorMessage(e));
  }
}
