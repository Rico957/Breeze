import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:zephyr/i18n/strings.g.dart';
import 'package:zephyr/main.dart';
import 'package:zephyr/plugin/local_comic_plugin.dart';
import 'package:zephyr/plugin/plugin_registry_service.dart';
import 'package:zephyr/provider/plugin_registry_provider.dart';
import 'package:zephyr/widgets/toast.dart';

part 'discover_provider.freezed.dart';
part 'discover_provider.g.dart';

@freezed
abstract class DiscoverState with _$DiscoverState {
  const factory DiscoverState({
    @Default(<String, PluginRuntimeState>{})
    Map<String, PluginRuntimeState> plugins,
    @Default(<String, Map<String, dynamic>>{})
    Map<String, Map<String, dynamic>> infos,
    @Default(<String, String>{}) Map<String, String> infoErrors,
    @Default(<String>{}) Set<String> togglingUuids,
  }) = _DiscoverState;
}

/// Discover 页 Notifier：订阅全局 [pluginRegistryProvider] 并保持 `togglingUuids`。
@riverpod
class Discover extends _$Discover {
  final Set<String> _togglingUuids = <String>{};

  @override
  DiscoverState build() {
    final service = ref.watch(pluginRegistryServiceProvider);
    final initial = ref.read(pluginRegistryProvider);
    ref.listen<PluginRegistryState>(pluginRegistryProvider, (_, next) {
      if (!ref.mounted) return;
      state = state.copyWith(
        plugins: _visiblePlugins(service, next.plugins),
        infos: _withDbFallback(service, next.infos),
        infoErrors: next.infoErrors,
      );
    });
    return DiscoverState(
      plugins: _visiblePlugins(service, initial.plugins),
      infos: _withDbFallback(service, initial.infos),
      infoErrors: initial.infoErrors,
    );
  }

  PluginRegistryService get _service => ref.read(pluginRegistryServiceProvider);

  String get currentFrom {
    final active = state.plugins.values.where((s) => s.isActive).toList();
    if (active.isNotEmpty) return active.first.uuid;
    return state.plugins.values.firstOrNull?.uuid ?? '';
  }

  static Map<String, Map<String, dynamic>> _withDbFallback(
    PluginRegistryService service,
    Map<String, Map<String, dynamic>> infos,
  ) {
    final merged = Map<String, Map<String, dynamic>>.from(infos);
    for (final uuid in _visiblePlugins(service, service.snapshot).keys) {
      if (!merged.containsKey(uuid)) {
        final cached = service.getCachedPluginInfo(uuid);
        if (cached != null) merged[uuid] = cached;
      }
    }
    return merged;
  }

  static Map<String, PluginRuntimeState> _visiblePlugins(
    PluginRegistryService service,
    Map<String, PluginRuntimeState> all,
  ) {
    final sorted = service.sortPlugins(
      all.values.where(
        (plugin) => !plugin.isDeleted && !isLocalComicPluginId(plugin.uuid),
      ),
    );
    return {for (final plugin in sorted) plugin.uuid: plugin};
  }

  Future<void> toggleEnabled(String uuid, bool enabled) async {
    if (!ref.mounted || _togglingUuids.contains(uuid)) return;
    _togglingUuids.add(uuid);
    _emitToggling();
    try {
      await _service.setEnabled(uuid, enabled);
    } catch (e) {
      logger.e(e);
      showErrorToast(
        enabled
            ? t.discover.pluginEnableFailed(error: e)
            : t.discover.pluginCloseFailed(error: e),
      );
    } finally {
      _togglingUuids.remove(uuid);
      _emitToggling();
    }
  }

  void _emitToggling() {
    if (!ref.mounted) return;
    state = state.copyWith(togglingUuids: Set<String>.from(_togglingUuids));
  }

  void load() => unawaited(_service.loadMissingPluginInfos());

  Future<void> reload() => _service.loadMissingPluginInfos();

  Future<void> retryLoadInfo(String uuid) =>
      _service.fetchPluginInfo(uuid: uuid, runtimeName: uuid).then((_) {});
}

/// 单个插件卡片的按需派生 Provider（仅在自身状态变化时重建）。
@riverpod
({
  PluginRuntimeState? plugin,
  Map<String, dynamic>? info,
  String? error,
  bool toggling,
})
discoverPluginCard(Ref ref, String uuid) {
  return ref.watch(
    discoverProvider.select(
      (s) => (
        plugin: s.plugins[uuid],
        info: s.infos[uuid],
        error: s.infoErrors[uuid],
        toggling: s.togglingUuids.contains(uuid),
      ),
    ),
  );
}
