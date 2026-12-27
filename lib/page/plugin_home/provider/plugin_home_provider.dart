import 'dart:async';

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:zephyr/main.dart';
import 'package:zephyr/network/http/plugin/unauthorized_payload.dart';
import 'package:zephyr/network/http/plugin/unified_comic_plugin.dart';
import 'package:zephyr/network/http/plugin/unified_plugin_envelope.dart';
import 'package:zephyr/page/plugin_home/plugin_home_bundle.dart';
import 'package:zephyr/page/plugin_home/plugin_home_memory.dart';
import 'package:zephyr/plugin/plugin_registry_service.dart';
import 'package:zephyr/provider/plugin_registry_provider.dart';
import 'package:zephyr/util/error/error_filter.dart';
import 'package:zephyr/util/json/json_value.dart';

part 'plugin_home_provider.freezed.dart';
part 'plugin_home_provider.g.dart';

enum PluginHomeMode {
  home(bundleFnPath: 'getPluginHomePagesBundle', capabilityFlag: 'haveHome'),
  cloudFavorite(
    bundleFnPath: 'getPluginCloudFavoritePagesBundle',
    capabilityFlag: 'haveCloudFavorite',
  );

  const PluginHomeMode({
    required this.bundleFnPath,
    required this.capabilityFlag,
  });

  final String bundleFnPath;
  final String capabilityFlag;
}

typedef PluginHomeReadMemoryFn = Future<String?> Function(PluginHomeMode mode);
typedef PluginHomeWriteMemoryFn = Future<void> Function(
  PluginHomeMode mode,
  String pluginId,
);

@Riverpod(keepAlive: true)
PluginHomeReadMemoryFn pluginHomeReadMemory(Ref ref) {
  return (mode) => switch (mode) {
    PluginHomeMode.home => PluginHomeMemory.readHomePluginId(),
    PluginHomeMode.cloudFavorite =>
      PluginHomeMemory.readCloudFavoritePluginId(),
  };
}

@Riverpod(keepAlive: true)
PluginHomeWriteMemoryFn pluginHomeWriteMemory(Ref ref) {
  return (mode, pluginId) => switch (mode) {
    PluginHomeMode.home => PluginHomeMemory.writeHomePluginId(pluginId),
    PluginHomeMode.cloudFavorite => PluginHomeMemory.writeCloudFavoritePluginId(
      pluginId,
    ),
  };
}

@freezed
abstract class PluginHomeState with _$PluginHomeState {
  const factory PluginHomeState({
    @Default(true) bool loading,
    @Default('') String error,
    @Default('') String loginPluginId,
    @Default('') String pluginId,
    PluginHomeBundle? bundle,
    @Default(<String>[]) List<String> candidates,
    @Default(0) int reloadSignal,
  }) = _PluginHomeState;
}

/// 插件首页 / 云端收藏 bundle 加载 Notifier（按 [PluginHomeMode] 隔离）。
@riverpod
class PluginHome extends _$PluginHome {
  bool _loading = false;
  late PluginRegistryState _registry;

  @override
  PluginHomeState build(PluginHomeMode mode) {
    _registry = ref.read(pluginRegistryProvider);
    ref.listen<PluginRegistryState>(pluginRegistryProvider, (_, next) {
      _registry = next;
      _onRegistryChanged();
    });
    return PluginHomeState(
      candidates: _registry.capablePlugins(mode.capabilityFlag),
    );
  }

  PluginRegistryService get _service => ref.read(pluginRegistryServiceProvider);

  Future<void> load() async {
    if (!ref.mounted || _loading) return;
    _loading = true;
    try {
      state = state.copyWith(
        loading: true,
        error: '',
        loginPluginId: '',
        bundle: null,
        reloadSignal: state.reloadSignal + 1,
      );
      var pluginId = '';
      try {
        var candidates = _resolveCandidates();
        if (candidates.isEmpty) {
          candidates = await _waitForCandidates();
        }
        if (!ref.mounted) return;
        state = state.copyWith(candidates: candidates);
        if (candidates.isEmpty) {
          state = state.copyWith(loading: false, pluginId: '');
          return;
        }
        final remembered =
            (await ref.read(pluginHomeReadMemoryProvider)(mode))?.trim() ?? '';
        if (!ref.mounted) return;
        pluginId = candidates.contains(remembered)
            ? remembered
            : candidates.first;
        state = state.copyWith(pluginId: pluginId);
        try {
          await ref.read(pluginHomeWriteMemoryProvider)(mode, pluginId);
        } catch (_) {}
        final bundle = await _loadBundle(pluginId);
        if (!ref.mounted) return;
        state = state.copyWith(
          loading: false,
          error: '',
          loginPluginId: '',
          pluginId: pluginId,
          bundle: bundle,
          candidates: _resolveCandidates(),
        );
      } catch (e) {
        logger.e(e);
        if (!ref.mounted) return;
        _emitFailure(e, fallbackPluginId: pluginId);
      }
    } finally {
      _loading = false;
    }
  }

  Future<List<String>> _waitForCandidates() async {
    unawaited(_service.loadMissingPluginInfos());
    for (var i = 0; i < 50; i++) {
      if (!ref.mounted) throw StateError('已关闭');
      final candidates = _resolveCandidates();
      if (candidates.isNotEmpty) return candidates;
      await Future<void>.delayed(const Duration(milliseconds: 200));
    }
    return _resolveCandidates();
  }

  void _emitFailure(Object e, {required String fallbackPluginId}) {
    var loginPluginId = '';
    if (e is PluginUnauthorizedException) {
      final id = e.pluginId.trim();
      loginPluginId = id.isNotEmpty ? id : fallbackPluginId;
    }
    state = state.copyWith(
      loading: false,
      error: normalizeSearchErrorMessage(e),
      loginPluginId: loginPluginId,
      bundle: null,
    );
  }

  Future<void> switchPlugin(String pluginId) async {
    final id = pluginId.trim();
    if (!ref.mounted || id.isEmpty || id == state.pluginId) return;
    try {
      await ref.read(pluginHomeWriteMemoryProvider)(mode, id);
    } catch (e) {
      logger.e('[plugin_home] writeMemory($id) failed: $e');
    }
    if (!ref.mounted) return;
    state = state.copyWith(
      loading: true,
      error: '',
      loginPluginId: '',
      pluginId: id,
      bundle: null,
      reloadSignal: state.reloadSignal + 1,
    );
    try {
      final bundle = await _loadBundle(id);
      if (!ref.mounted) return;
      state = state.copyWith(
        loading: false,
        error: '',
        loginPluginId: '',
        bundle: bundle,
        candidates: _resolveCandidates(),
      );
    } catch (e) {
      logger.e(e);
      if (!ref.mounted) return;
      _emitFailure(e, fallbackPluginId: id);
    }
  }

  Future<void> retry() => load();

  void _onRegistryChanged() {
    if (!ref.mounted || state.loading || state.bundle == null) return;
    final candidates = _resolveCandidates();
    if (candidates.isEmpty) {
      if (state.pluginId.isNotEmpty || state.bundle != null) {
        state = state.copyWith(
          pluginId: '',
          bundle: null,
          candidates: candidates,
        );
      }
      return;
    }
    if (candidates.contains(state.pluginId)) {
      if (!_sameList(candidates, state.candidates)) {
        state = state.copyWith(candidates: candidates);
      }
      return;
    }
    final current = _service.snapshot[state.pluginId];
    if (current != null && current.isActive) {
      if (!_sameList(candidates, state.candidates)) {
        state = state.copyWith(candidates: candidates);
      }
      return;
    }
    unawaited(switchPlugin(candidates.first));
  }

  List<String> _resolveCandidates() =>
      _registry.capablePlugins(mode.capabilityFlag);

  Future<PluginHomeBundle> _loadBundle(String pluginId) async {
    final response = await callUnifiedComicPlugin(
      pluginId: pluginId,
      fnPath: mode.bundleFnPath,
      core: const <String, dynamic>{},
      extern: <String, dynamic>{'source': pluginId},
      suppressNeedLoginEvent: true,
    );
    final envelope = UnifiedPluginEnvelope.fromMap(
      response.data,
      source: response.source,
    );
    final data = asJsonMap(envelope.data);
    if (data.isEmpty && envelope.scheme.isEmpty) {
      throw StateError('插件返回格式错误');
    }
    return PluginHomeBundle.fromResponse({
      'data': envelope.data,
      'scheme': envelope.scheme,
    }, response.source.isNotEmpty ? response.source : pluginId);
  }

  bool _sameList(List<String> a, List<String> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
