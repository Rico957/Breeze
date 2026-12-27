import 'package:auto_route/auto_route.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zephyr/config/router/router.gr.dart';
import 'package:zephyr/page/search/provider/search_query_provider.dart';
import 'package:zephyr/page/search_result/provider/search_result_provider.dart';
import 'package:zephyr/plugin/local_comic_plugin.dart';
import 'package:zephyr/plugin/plugin_registry_service.dart';
import 'package:zephyr/provider/plugin_registry_provider.dart';

void onSearch(
  BuildContext context,
  WidgetRef ref,
  String keyword, {
  Map<String, dynamic>? pluginExtern,
  bool aggregateMode = true,
  Map<String, bool>? aggregateSources,
}) async {
  final sessionId = ref.read(currentSearchSessionIdProvider);
  final queryProvider = searchQueryProvider(sessionId);
  final current = ref.read(queryProvider);
  final nextExtern = pluginExtern == null
      ? Map<String, dynamic>.from(current.pluginExtern)
      : Map<String, dynamic>.from(pluginExtern);
  final nextAggregateSources = aggregateSources == null
      ? Map<String, bool>.from(current.aggregateSources)
      : Map<String, bool>.from(aggregateSources);
  final nextState = current.copyWith(
    searchKeyword: keyword,
    pluginExtern: nextExtern,
    aggregateSources: nextAggregateSources,
  );
  ref.read(queryProvider.notifier).update(nextState);

  final event = const SearchEvent().copyWith(searchStates: nextState);

  if (aggregateMode) {
    final registry = ref.read(pluginRegistryProvider);
    final availableSources = PluginRegistryService.I
        .sortPlugins(
          registry.plugins.values.where(
            (plugin) =>
                plugin.isEnabled &&
                !plugin.isDeleted &&
                !isLocalComicPluginId(plugin.uuid),
          ),
        )
        .map((plugin) => plugin.uuid)
        .toList();
    final selected = nextAggregateSources.isNotEmpty
        ? nextAggregateSources
        : {for (final source in availableSources) source: true};
    context.pushRoute(
      SearchAggregateResultRoute(
        searchEvent: event,
        searchSessionId: sessionId,
        selectedSources: selected,
      ),
    );
    return;
  }

  context.pushRoute(
    SearchResultRoute(searchEvent: event, searchSessionId: sessionId),
  );
}
