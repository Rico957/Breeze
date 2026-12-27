import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:zephyr/i18n/strings.g.dart';
import 'package:zephyr/main.dart';
import 'package:zephyr/network/http/plugin/unauthorized_payload.dart';
import 'package:zephyr/network/http/plugin/unified_comic_plugin.dart';
import 'package:zephyr/network/http/plugin/unified_plugin_envelope.dart';
import 'package:zephyr/page/comic_list/models/comic_list_scene.dart';
import 'package:zephyr/page/comic_list/models/list_filter_bundle.dart';
import 'package:zephyr/page/comic_list/scene_filter/plugin_list_filter_schema.dart';
import 'package:zephyr/util/error/error_filter.dart';
import 'package:zephyr/util/json/json_value.dart';

part 'comic_list_provider.freezed.dart';
part 'comic_list_provider.g.dart';

@freezed
abstract class ComicListState with _$ComicListState {
  const ComicListState._();

  const factory ComicListState({
    @Default('') String currentFrom,
    ComicListScene? scene,
    @Default(false) bool sceneLoading,
    String? sceneError,
    @Default('') String sceneLoginPluginId,
    @Default(false) bool filterLoading,
    String? filterError,
    @Default('') String filterLoginPluginId,
    ListFilterBundle? filterBundle,
    @Default({}) Map<String, String> filterSelections,
    @Default({}) Map<String, dynamic> resolvedUiParams,
    @Default({}) Map<String, dynamic> resolvedFilterCore,
    @Default({}) Map<String, dynamic> resolvedFilterExtern,
    @Default(1) int startPage,
    @Default(1) int currentPage,
    @Default(0) int pageJumpNonce,
  }) = _ComicListState;

  bool get requiresFilter => scene?.filter != null;
  bool get hasResolvedFilter => filterBundle != null;
  bool get canOpenFilter =>
      scene?.body.request != null &&
      scene!.body.request!.fnPath.trim().isNotEmpty &&
      !sceneLoading &&
      sceneError == null;

  bool get hasActiveFilter {
    if (startPage > 1) return true;
    final bundle = filterBundle;
    if (bundle == null || filterSelections.isEmpty) return false;
    final defaults = bundle.defaultSelections;
    for (final entry in filterSelections.entries) {
      if (defaults[entry.key] != entry.value) return true;
    }
    return false;
  }
}

class ComicListSessionConfig {
  const ComicListSessionConfig({
    this.initialScene,
    this.sceneSource,
    this.sceneBundleFnPath,
    this.sceneBundleFnPathFallback,
    this.suppressNeedLoginEvent = false,
  });

  final ComicListScene? initialScene;
  final String? sceneSource;
  final String? sceneBundleFnPath;
  final String? sceneBundleFnPathFallback;
  final bool suppressNeedLoginEvent;
}

int _comicListSessionSeq = 0;
final Map<String, ComicListSessionConfig> _pendingComicListConfigs =
    <String, ComicListSessionConfig>{};

/// 为单个 `ComicList` 实例生成稳定会话 ID 并暂存配置
/// （因 `ComicListScene` 未覆写值相等，避免直接作为 `.family` 键）。
String createComicListSession(ComicListSessionConfig config) {
  final id = 'comic_list_${++_comicListSessionSeq}';
  _pendingComicListConfigs[id] = config;
  return id;
}

@riverpod
class ComicList extends _$ComicList {
  late ComicListSessionConfig _config;

  @override
  ComicListState build(String sessionId) {
    _config =
        _pendingComicListConfigs.remove(sessionId) ??
        const ComicListSessionConfig();
    ref.onDispose(() {
      _pendingComicListConfigs.remove(sessionId);
    });
    final currentFrom =
        _config.initialScene?.from ?? (_config.sceneSource ?? '').trim();
    if (currentFrom.isEmpty) {
      return const ComicListState();
    }
    if (_config.initialScene != null) {
      final scene = _config.initialScene!;
      final validationError = _validateScene(scene);
      final initialState = ComicListState(
        currentFrom: currentFrom,
        scene: scene,
        sceneError: validationError,
      );
      if (validationError == null && initialState.requiresFilter) {
        unawaited(Future.microtask(() => _loadFilter(currentFrom)));
      }
      return initialState;
    }
    unawaited(Future.microtask(() => _loadScene(currentFrom)));
    return ComicListState(currentFrom: currentFrom);
  }

  @visibleForTesting
  void debugSetState(ComicListState next) {
    if (!ref.mounted) return;
    state = next;
  }

  Future<void> reload() async {
    if (!ref.mounted) return;
    final from = state.currentFrom;
    state = ComicListState(currentFrom: from);
    if (from.isEmpty) return;
    if (_config.initialScene != null) {
      state = state.copyWith(scene: _config.initialScene);
      _onSceneAvailable(from);
      return;
    }
    await _loadScene(from);
  }

  Future<void> _loadScene(String from) async {
    if (!ref.mounted || state.sceneLoading) return;
    state = state.copyWith(
      sceneLoading: true,
      sceneError: null,
      sceneLoginPluginId: '',
    );

    try {
      final sceneFnPath = _config.sceneBundleFnPath?.trim().isNotEmpty == true
          ? _config.sceneBundleFnPath!.trim()
          : 'getComicListSceneBundle';

      UnifiedPluginResult response;
      try {
        response = await callUnifiedComicPlugin(
          from: from,
          fnPath: sceneFnPath,
          core: const <String, dynamic>{},
          extern: const <String, dynamic>{},
          suppressNeedLoginEvent: _config.suppressNeedLoginEvent,
        );
      } catch (_) {
        final fallback = _config.sceneBundleFnPathFallback?.trim() ?? '';
        if (fallback.isEmpty || fallback == sceneFnPath) rethrow;
        response = await callUnifiedComicPlugin(
          from: from,
          fnPath: fallback,
          core: const <String, dynamic>{},
          suppressNeedLoginEvent: _config.suppressNeedLoginEvent,
        );
      }

      final envelope = UnifiedPluginEnvelope.fromMap(
        response.data,
        source: response.source,
      );
      final sceneMap = asJsonMap(envelope.data['scene']);
      final loadedScene = ComicListScene.fromMap(
        sceneMap.isNotEmpty ? sceneMap : envelope.data,
        source: envelope.source,
      );

      if (!ref.mounted) return;
      state = state.copyWith(
        scene: loadedScene,
        sceneLoading: false,
        sceneError: null,
        sceneLoginPluginId: '',
      );
    } catch (e) {
      logger.e(e);
      if (!ref.mounted) return;
      state = state.copyWith(
        sceneError: normalizeSearchErrorMessage(e),
        sceneLoading: false,
        sceneLoginPluginId: _loginPluginId(e, from),
      );
    }
  }

  void _onSceneAvailable(String from) {
    final validationError = _validateScene(state.scene);
    if (validationError != null) {
      state = state.copyWith(sceneError: validationError);
      return;
    }
    if (state.requiresFilter &&
        !state.hasResolvedFilter &&
        !state.filterLoading) {
      unawaited(_loadFilter(from));
    }
  }

  String? _validateScene(ComicListScene? scene) {
    final request = scene?.body.request;
    if (request == null) return t.comicList.missingListConfig;
    if (request.fnPath.trim().isEmpty) return t.comicList.missingFnPath;
    return null;
  }

  Future<void> loadFilter() async {
    if (!ref.mounted || state.currentFrom.isEmpty) return;
    await _loadFilter(state.currentFrom);
  }

  Future<void> _loadFilter(String from) async {
    if (!ref.mounted) return;
    final filterRequest = state.scene?.filter;
    if (filterRequest == null || state.filterLoading) return;

    state = state.copyWith(
      filterLoading: true,
      filterError: null,
      filterLoginPluginId: '',
    );

    try {
      final response = await callUnifiedComicPlugin(
        from: from,
        fnPath: filterRequest.fnPath,
        core: filterRequest.core,
        extern: filterRequest.extern,
        suppressNeedLoginEvent: _config.suppressNeedLoginEvent,
      );
      final envelope = UnifiedPluginEnvelope.fromMap(
        response.data,
        source: response.source,
      );
      final bundle = _parseFilterBundle(envelope);
      if (!ref.mounted) return;
      _applyFilterBundle(bundle, state.filterSelections);
    } catch (e) {
      logger.e(e);
      if (!ref.mounted) return;
      state = state.copyWith(
        filterError: normalizeSearchErrorMessage(e),
        filterLoading: false,
        filterLoginPluginId: _loginPluginId(e, from),
      );
    }
  }

  void applyFilterSelections(Map<String, String> selections) =>
      applyFilterResult(selections: selections);

  void applyFilterResult({Map<String, String>? selections, int? jumpPage}) {
    if (!ref.mounted) return;
    final normalizedJumpPage = (jumpPage != null && jumpPage >= 1)
        ? jumpPage
        : null;
    final bundle = state.filterBundle;

    if (bundle == null) {
      if (normalizedJumpPage != null) jumpToPage(normalizedJumpPage);
      return;
    }

    final resolved = bundle.scheme.resolve(
      requestedSelections: selections ?? state.filterSelections,
      defaultSelections: bundle.defaultSelections,
    );
    final filterChanged = !mapEquals(
      state.filterSelections,
      resolved.selections,
    );
    if (!filterChanged && normalizedJumpPage == null) return;

    final nextStartPage =
        normalizedJumpPage ?? (filterChanged ? 1 : state.startPage);
    state = state.copyWith(
      filterBundle: bundle,
      filterSelections: resolved.selections,
      resolvedUiParams: resolved.params,
      resolvedFilterCore: resolved.core,
      resolvedFilterExtern: resolved.extern,
      filterLoading: false,
      filterError: null,
      filterLoginPluginId: '',
      startPage: nextStartPage,
      currentPage: nextStartPage,
      pageJumpNonce: state.pageJumpNonce + 1,
    );
  }

  void jumpToPage(int page) {
    if (!ref.mounted || page < 1) return;
    state = state.copyWith(
      startPage: page,
      currentPage: page,
      pageJumpNonce: state.pageJumpNonce + 1,
    );
  }

  void updateCurrentPage(int page) {
    if (!ref.mounted || page < 1 || page == state.currentPage) return;
    state = state.copyWith(currentPage: page);
  }

  void _applyFilterBundle(
    ListFilterBundle bundle,
    Map<String, String> selections,
  ) {
    final resolved = bundle.scheme.resolve(
      requestedSelections: selections,
      defaultSelections: bundle.defaultSelections,
    );
    state = state.copyWith(
      filterBundle: bundle,
      filterSelections: resolved.selections,
      resolvedUiParams: resolved.params,
      resolvedFilterCore: resolved.core,
      resolvedFilterExtern: resolved.extern,
      filterLoading: false,
      filterError: null,
      filterLoginPluginId: '',
    );
  }

  String _loginPluginId(Object e, String from) {
    if (e is PluginUnauthorizedException) {
      final id = e.pluginId.trim();
      return id.isNotEmpty ? id : from;
    }
    return '';
  }

  ListFilterBundle _parseFilterBundle(UnifiedPluginEnvelope envelope) {
    final values = asJsonMap(envelope.data['values']);
    final defaults = <String, String>{};
    values.forEach((key, value) {
      defaults[key] = value?.toString() ?? '';
    });
    return ListFilterBundle(
      scheme: PluginListFilterSchema.fromMap(envelope.scheme),
      defaultSelections: defaults,
    );
  }
}
