import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:zephyr/config/global/global_setting.dart';
import 'package:zephyr/main.dart';
import 'package:zephyr/page/search_result/method/get_plugin_result.dart';
import 'package:zephyr/page/search_result/models/bloc_state.dart';
import 'package:zephyr/page/search_result/models/models.dart';
import 'package:zephyr/page/search_result/provider/search_result_provider.dart';
import 'package:zephyr/util/async/worker_pool.dart';
import 'package:zephyr/util/error/error_filter.dart';
import 'package:zephyr/util/rust/rust_loader.dart';
import 'package:zephyr/util/text/chinese_convert.dart';

part 'search_aggregate_provider.freezed.dart';
part 'search_aggregate_provider.g.dart';

enum AggregateSearchStatus { initial, loading, success, failure }

@freezed
abstract class AggregateSearchState with _$AggregateSearchState {
  const factory AggregateSearchState({
    @Default(AggregateSearchStatus.initial) AggregateSearchStatus status,
    @Default(<String, List<dynamic>>{}) Map<String, List<dynamic>> results,
    @Default(<String, String>{}) Map<String, String> errors,
    @Default(<String, bool>{}) Map<String, bool> selectedSources,
    @Default(<String>{}) Set<String> refreshingSources,
    @Default(true) bool showHasResults,
    @Default(true) bool showErrors,
  }) = _AggregateSearchState;
}

class AggregateSearchConfig {
  const AggregateSearchConfig({
    required this.baseEvent,
    this.initialSelectedSources = const <String, bool>{},
  });

  final SearchEvent baseEvent;
  final Map<String, bool> initialSelectedSources;
}

@Riverpod(keepAlive: true)
AggregateSearchConfig? aggregateSearchConfig(Ref ref) => null;

/// 聚合搜索并发扇出 Notifier（按页面局部 `ProviderScope` 隔离）。
@Riverpod(keepAlive: true, dependencies: [aggregateSearchConfig])
class AggregateSearch extends _$AggregateSearch {
  int _searchVersion = 0;

  @override
  AggregateSearchState build() {
    ref.onDispose(() {
      _searchVersion++;
    });
    final config = ref.watch(aggregateSearchConfigProvider);
    final initialSources = config == null
        ? const <String, bool>{}
        : Map<String, bool>.from(config.initialSelectedSources);
    return AggregateSearchState(selectedSources: initialSources);
  }

  SearchEvent get baseEvent =>
      ref.read(aggregateSearchConfigProvider)?.baseEvent ?? const SearchEvent();

  Future<void> search() async {
    if (!ref.mounted) return;
    final currentVersion = ++_searchVersion;
    final selected = state.selectedSources.entries
        .where((e) => e.value)
        .map((e) => e.key)
        .toList();

    if (selected.isEmpty) {
      state = state.copyWith(
        status: AggregateSearchStatus.success,
        results: const <String, List<dynamic>>{},
        errors: const <String, String>{},
        refreshingSources: const <String>{},
      );
      return;
    }

    state = state.copyWith(
      status: AggregateSearchStatus.loading,
      results: const <String, List<dynamic>>{},
      errors: const <String, String>{},
      refreshingSources: const <String>{},
    );

    final results = <String, List<dynamic>>{};
    final errors = <String, String>{};

    await Future.wait(
      selected.map((pluginId) async {
        try {
          final list = await _searchSingleSource(pluginId);
          if (!ref.mounted || currentVersion != _searchVersion) return;
          results[pluginId] = list;
        } catch (e, s) {
          logger.e(e, stackTrace: s);
          if (!ref.mounted || currentVersion != _searchVersion) return;
          errors[pluginId] = normalizeSearchErrorMessage(e);
        }
        if (!ref.mounted || currentVersion != _searchVersion) return;
        state = state.copyWith(
          results: Map<String, List<dynamic>>.from(results),
          errors: Map<String, String>.from(errors),
        );
      }),
    );

    if (!ref.mounted || currentVersion != _searchVersion) return;
    state = state.copyWith(
      status: results.isEmpty && errors.isNotEmpty
          ? AggregateSearchStatus.failure
          : AggregateSearchStatus.success,
      results: Map<String, List<dynamic>>.from(results),
      errors: Map<String, String>.from(errors),
      refreshingSources: const <String>{},
    );
  }

  Future<void> toggleSource(String pluginId, bool enabled) async {
    if (!ref.mounted) return;
    final next = Map<String, bool>.from(state.selectedSources);
    next[pluginId] = enabled;
    state = state.copyWith(selectedSources: next);
    await search();
  }

  Future<void> applySelectedSources(Map<String, bool> selectedSources) async {
    if (!ref.mounted) return;
    state = state.copyWith(
      selectedSources: Map<String, bool>.from(selectedSources),
    );
    await search();
  }

  Future<void> refreshSource(String pluginId) async {
    if (!ref.mounted || state.refreshingSources.contains(pluginId)) return;
    final currentVersion = _searchVersion;
    final nextRefreshing = Set<String>.from(state.refreshingSources)
      ..add(pluginId);
    final nextErrors = Map<String, String>.from(state.errors)..remove(pluginId);
    state = state.copyWith(
      refreshingSources: nextRefreshing,
      errors: nextErrors,
    );

    final results = Map<String, List<dynamic>>.from(state.results);
    final errors = Map<String, String>.from(nextErrors);
    try {
      results[pluginId] = await _searchSingleSource(pluginId);
      errors.remove(pluginId);
    } catch (e, s) {
      logger.e(e, stackTrace: s);
      errors[pluginId] = normalizeSearchErrorMessage(e);
      results.remove(pluginId);
    }

    if (!ref.mounted || currentVersion != _searchVersion) return;
    final doneRefreshing = Set<String>.from(state.refreshingSources)
      ..remove(pluginId);
    state = state.copyWith(
      status: results.isEmpty && errors.isNotEmpty
          ? AggregateSearchStatus.failure
          : AggregateSearchStatus.success,
      results: results,
      errors: errors,
      refreshingSources: doneRefreshing,
    );
  }

  void toggleHasResults(bool value) {
    if (!ref.mounted || state.showHasResults == value) return;
    state = state.copyWith(showHasResults: value);
  }

  void toggleShowErrors(bool value) {
    if (!ref.mounted || state.showErrors == value) return;
    state = state.copyWith(showErrors: value);
  }

  Future<List<dynamic>> _searchSingleSource(String pluginId) async {
    final event = baseEvent.copyWith(
      status: SearchStatus.initial,
      page: 1,
      searchStates: baseEvent.searchStates.copyWith(
        from: pluginId,
        pluginExtern: const <String, dynamic>{},
      ),
    );
    final blocState = await getPluginSearchResult(event, BlocState());
    final maskedKeywords = globalSetting.maskedKeywords
        .where((k) => k.trim().isNotEmpty)
        .map((k) => _normalizeMaskedText(k.trim()))
        .where((k) => k.isNotEmpty)
        .toSet()
        .toList();
    if (maskedKeywords.isEmpty || blocState.comics.isEmpty) {
      return blocState.comics;
    }
    final payload = <String, dynamic>{
      'comics': blocState.comics.map((item) => item.toJson()).toList(),
      'maskedKeywords': maskedKeywords,
    };
    try {
      final filtered = await runInIsolate(_filterAggregateComics, payload);
      return filtered.map(ComicNumber.fromJson).toList();
    } catch (_) {
      return blocState.comics;
    }
  }
}

/// 单个图源的聚合结果切片（并发返回时只重建对应图源分区）。
@Riverpod(dependencies: [AggregateSearch])
({List<dynamic>? items, String? error, bool refreshing}) aggregateSourceSection(
  Ref ref,
  String pluginId,
) {
  return ref.watch(
    aggregateSearchProvider.select(
      (s) => (
        items: s.results[pluginId],
        error: s.errors[pluginId],
        refreshing: s.refreshingSources.contains(pluginId),
      ),
    ),
  );
}

String _normalizeMaskedText(String text) {
  final lower = text.toLowerCase();
  try {
    return t2s(lower);
  } catch (_) {
    return lower;
  }
}

Future<List<Map<String, dynamic>>> _filterAggregateComics(
  Map<String, dynamic> payload,
) async {
  await initRustLib(silent: true);
  return filterShieldedComicJsonList(payload);
}
