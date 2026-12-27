import 'package:flutter/foundation.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:zephyr/main.dart';
import 'package:zephyr/network/http/plugin/unauthorized_payload.dart';
import 'package:zephyr/network/http/plugin/unified_comic_plugin.dart';
import 'package:zephyr/network/http/plugin/unified_plugin_envelope.dart';
import 'package:zephyr/util/error/error_filter.dart';
import 'package:zephyr/util/json/json_dispose.dart';
import 'package:zephyr/util/json/json_value.dart';
import 'package:zephyr/widgets/comic_entry/models/models.dart';

part 'plugin_paged_comic_list_provider.freezed.dart';
part 'plugin_paged_comic_list_provider.g.dart';

typedef PluginPageCoreBuilder = Map<String, dynamic> Function(int page);
typedef PluginPageExternBuilder = Map<String, dynamic> Function(int page);

enum PluginPagedComicListStatus {
  initial,
  success,
  failure,
  loadingMore,
  loadingMoreFailure,
}

@freezed
abstract class PluginPagedComicListState with _$PluginPagedComicListState {
  const factory PluginPagedComicListState({
    @Default(PluginPagedComicListStatus.initial)
    PluginPagedComicListStatus status,
    @Default(<UnifiedComicListItem>[]) List<UnifiedComicListItem> list,
    @Default(false) bool hasReachedMax,
    @Default(1) int page,
    @Default('') String result,
    @Default('') String loginPluginId,
  }) = _PluginPagedComicListState;
}

class PluginPagedComicListConfig {
  const PluginPagedComicListConfig({
    required this.pluginId,
    required this.fnPath,
    required this.coreBuilder,
    required this.externBuilder,
    this.initialPage = 1,
    this.onPageChanged,
    this.suppressNeedLoginEvent = false,
  });

  final String pluginId;
  final String fnPath;
  final PluginPageCoreBuilder coreBuilder;
  final PluginPageExternBuilder externBuilder;
  final int initialPage;
  final ValueChanged<int>? onPageChanged;
  final bool suppressNeedLoginEvent;
}

@Riverpod(keepAlive: true)
PluginPagedComicListConfig? pluginPagedComicListConfig(Ref ref) => null;

Map<String, dynamic> _sanitizePluginItemMap(dynamic item) {
  return asJsonMap(replaceNestedNullList(asJsonMap(item)));
}

/// 分页漫画列表 Notifier（由 `PluginPagedComicListView` 局部 `ProviderScope` 隔离）。
@Riverpod(keepAlive: true, dependencies: [pluginPagedComicListConfig])
class PluginPagedComicList extends _$PluginPagedComicList {
  @override
  PluginPagedComicListState build() {
    // 仅在初始化时读取配置；父级重建会生成新的 config 实例（含闭包），
    // 若用 watch 会在翻页/布局切换等无关重建时重置列表为 initial 并卡在加载中。
    final config = ref.read(pluginPagedComicListConfigProvider);
    final startPage = (config?.initialPage ?? 1) < 1 ? 1 : config!.initialPage;
    return PluginPagedComicListState(page: startPage);
  }

  Future<void> loadInitial() async {
    final config = ref.read(pluginPagedComicListConfigProvider);
    if (config == null || !ref.mounted) return;
    final startPage = config.initialPage < 1 ? 1 : config.initialPage;
    state = state.copyWith(
      status: PluginPagedComicListStatus.initial,
      list: const <UnifiedComicListItem>[],
      hasReachedMax: false,
      page: startPage,
      result: '',
      loginPluginId: '',
    );
    await _fetchPage(config: config, page: startPage, append: false);
  }

  Future<void> loadMore() async {
    final config = ref.read(pluginPagedComicListConfigProvider);
    if (config == null || !ref.mounted) return;
    if (state.hasReachedMax ||
        state.status == PluginPagedComicListStatus.loadingMore) {
      return;
    }
    state = state.copyWith(status: PluginPagedComicListStatus.loadingMore);
    await _fetchPage(config: config, page: state.page + 1, append: true);
  }

  Future<void> retryLoadMore() => loadMore();

  Future<void> _fetchPage({
    required PluginPagedComicListConfig config,
    required int page,
    required bool append,
  }) async {
    final currentList = append ? state.list : const <UnifiedComicListItem>[];
    final resolvedFnPath = config.fnPath.trim();

    try {
      if (resolvedFnPath.isEmpty) {
        throw StateError('插件列表请求缺少 fnPath: pluginId=${config.pluginId}');
      }
      final pluginResponse = await callUnifiedComicPlugin(
        pluginId: config.pluginId,
        fnPath: resolvedFnPath,
        core: config.coreBuilder(page),
        extern: config.externBuilder(page),
        suppressNeedLoginEvent: config.suppressNeedLoginEvent,
      );
      final envelope = UnifiedPluginEnvelope.fromMap(
        pluginResponse.data,
        source: pluginResponse.source,
      );
      final data = asJsonMap(envelope.data);
      final source = pluginResponse.source.trim().isNotEmpty
          ? pluginResponse.source.trim()
          : config.pluginId;
      final items = asJsonList(data['items'])
          .map(_sanitizePluginItemMap)
          .toList();
      final raw = replaceNestedNullList(asJsonMap(data['raw']));
      final listLikeKeys = ['content', 'list'];

      List<UnifiedComicListItem> nextItems = items
          .map((item) => unifiedComicFromPluginListMap(item, source: source))
          .toList();
      if (nextItems.isEmpty) {
        for (final key in listLikeKeys) {
          final rawList = asJsonList(raw[key])
              .map(_sanitizePluginItemMap)
              .toList();
          if (rawList.isNotEmpty) {
            nextItems = rawList
                .map(
                  (item) => unifiedComicFromPluginListMap(item, source: source),
                )
                .toList();
            break;
          }
        }
      }

      if (!ref.mounted) return;
      final mergedList = [...currentList, ...nextItems];
      final hasReachedMax = data['hasReachedMax'] == true || nextItems.isEmpty;

      state = state.copyWith(
        status: PluginPagedComicListStatus.success,
        list: mergedList,
        hasReachedMax: hasReachedMax,
        page: page,
        result: page.toString(),
      );
      config.onPageChanged?.call(page);
    } catch (e, stackTrace) {
      logger.e(e, stackTrace: stackTrace);
      var loginPluginId = '';
      if (e is PluginUnauthorizedException) {
        final id = e.pluginId.trim();
        loginPluginId = id.isNotEmpty ? id : config.pluginId;
      }
      if (!ref.mounted) return;
      state = state.copyWith(
        status: currentList.isNotEmpty
            ? PluginPagedComicListStatus.loadingMoreFailure
            : PluginPagedComicListStatus.failure,
        list: currentList,
        result: normalizeSearchErrorMessage(e),
        loginPluginId: loginPluginId,
      );
    }
  }
}
