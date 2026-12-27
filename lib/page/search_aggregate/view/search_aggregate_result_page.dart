import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:zephyr/widgets/comic_cover_transition.dart';
import 'package:zephyr/provider/global_setting_provider.dart';
import 'package:zephyr/provider/plugin_registry_provider.dart';
import 'package:zephyr/plugin/plugin_registry_service.dart';
import 'package:zephyr/plugin/local_comic_plugin.dart';
import 'package:zephyr/page/search/provider/search_query_provider.dart';
import 'package:zephyr/page/search/widget/search_input_dialog.dart';
import 'package:zephyr/page/search/widget/source_select_dialog.dart';
import 'package:zephyr/page/search_result/provider/search_result_provider.dart';
import 'package:zephyr/config/router/router.gr.dart';
import 'package:zephyr/ui/ui.dart';
import 'package:zephyr/widgets/comic_simplify_entry/comic_simplify_entry.dart';
import 'package:zephyr/widgets/comic_simplify_entry/comic_simplify_entry_info.dart';
import 'package:zephyr/widgets/comic_simplify_entry/comic_simplify_entry_mapper.dart';

import 'package:zephyr/i18n/strings.g.dart';
import 'package:zephyr/page/search_aggregate/provider/search_aggregate_provider.dart';

@RoutePage()
class SearchAggregateResultPage extends ConsumerStatefulWidget {
  const SearchAggregateResultPage({
    super.key,
    required this.searchEvent,
    this.searchSessionId,
    this.selectedSources = const <String, bool>{},
  });

  final SearchEvent searchEvent;
  final String? searchSessionId;
  final Map<String, bool> selectedSources;

  @override
  ConsumerState<SearchAggregateResultPage> createState() =>
      _SearchAggregateResultPageWrapperState();
}

class _SearchAggregateResultPageWrapperState
    extends ConsumerState<SearchAggregateResultPage> {
  late final String _sessionId;
  late final AggregateSearchConfig _config;

  @override
  void initState() {
    super.initState();
    _sessionId =
        widget.searchSessionId ??
        createSearchSession(widget.searchEvent.searchStates);
    final registry = ref.read(pluginRegistryProvider);
    final visiblePlugins = PluginRegistryService.I.sortPlugins(
      registry.plugins.values.where(
        (state) => state.isActive && !isLocalComicPluginId(state.uuid),
      ),
    );
    final visibleIds = {for (final plugin in visiblePlugins) plugin.uuid};
    final initial = widget.selectedSources.isNotEmpty
        ? {
            for (final entry in widget.selectedSources.entries)
              if (visibleIds.contains(entry.key)) entry.key: entry.value,
          }
        : {for (final plugin in visiblePlugins) plugin.uuid: true};
    _config = AggregateSearchConfig(
      baseEvent: widget.searchEvent,
      initialSelectedSources: initial,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ProviderScope(
      overrides: [
        currentSearchSessionIdProvider.overrideWithValue(_sessionId),
        aggregateSearchConfigProvider.overrideWithValue(_config),
        aggregateSearchProvider.overrideWith(AggregateSearch.new),
      ],
      child: _SearchAggregateResultPage(searchEvent: widget.searchEvent),
    );
  }
}

class _SearchAggregateResultPage extends ConsumerStatefulWidget {
  const _SearchAggregateResultPage({required this.searchEvent});

  final SearchEvent searchEvent;

  @override
  ConsumerState<_SearchAggregateResultPage> createState() =>
      _SearchAggregateResultPageState();
}

class _SearchAggregateResultPageState
    extends ConsumerState<_SearchAggregateResultPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (mounted) {
        unawaited(ref.read(aggregateSearchProvider.notifier).search());
      }
      final keyword = widget.searchEvent.searchStates.searchKeyword.trim();
      if (keyword.isEmpty || !mounted) {
        return;
      }
      final historyItem = _buildHistoryItem(widget.searchEvent);
      final settingNotifier = ref.read(globalSettingNotifierProvider.notifier);
      final history = settingNotifier.currentState.searchHistory.toList();
      history
        ..remove(historyItem)
        ..insert(0, historyItem);
      await Future.delayed(const Duration(milliseconds: 200));
      if (!mounted) {
        return;
      }
      settingNotifier.updateState(
        (current) =>
            current.copyWith(searchHistory: history.take(200).toList()),
      );
    });
  }

  String _buildHistoryItem(SearchEvent event) {
    return event.searchStates.searchKeyword.trim();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.calm;
    return Scaffold(
      backgroundColor: c.bg,
      appBar: AppBar(
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: c.bg,
        foregroundColor: c.text,
        surfaceTintColor: Colors.transparent,
        automaticallyImplyLeading: false,
        titleSpacing: 0,
        title: _SearchBarTrigger(searchEvent: widget.searchEvent),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(height: 1, thickness: 1, color: c.border),
        ),
      ),
      body: Column(
        children: [
          const _FilterChipsRow(),
          Expanded(
            child: Consumer(
              builder: (context, ref, _) {
                final (status, hasAnyResponse) = ref.watch(
                  aggregateSearchProvider.select(
                    (s) =>
                        (s.status, s.results.isNotEmpty || s.errors.isNotEmpty),
                  ),
                );
                if (status == AggregateSearchStatus.loading &&
                    !hasAnyResponse) {
                  return const Center(child: CalmLoading());
                }
                return Stack(
                  children: [
                    _ResultList(searchEvent: widget.searchEvent),
                    if (status == AggregateSearchStatus.loading)
                      const Align(
                        alignment: Alignment.topCenter,
                        child: CalmProgressBar(height: 3),
                      ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _SearchBarTrigger extends ConsumerWidget {
  const _SearchBarTrigger({required this.searchEvent});

  final SearchEvent searchEvent;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.only(left: 10, right: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          CalmIconButton(
            icon: Icons.arrow_back_rounded,
            tooltip: t.common.back,
            onPressed: () => context.maybePop(),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: SearchQueryField(
              query: searchEvent.searchStates.searchKeyword,
              hintText: t.search.searchHint,
              semanticLabel: t.search.title,
              onTap: () => _openSearchPage(context),
            ),
          ),
          const SizedBox(width: 6),
          CalmIconButton(
            icon: Icons.tune_rounded,
            tooltip: t.search.selectSourceTooltip,
            onPressed: () => _showSourceDialog(context, ref),
          ),
        ],
      ),
    );
  }

  void _openSearchPage(BuildContext context) {
    final stack = context.router.stack;
    if (stack.length > 1 && stack[stack.length - 2].name == SearchRoute.name) {
      context.maybePop();
      return;
    }

    final sessionId = ProviderScope.containerOf(
      context,
      listen: false,
    ).read(currentSearchSessionIdProvider);
    context.replaceRoute(
      SearchRoute(
        key: ValueKey(const Uuid().v4()),
        searchState: ProviderScope.containerOf(
          context,
          listen: false,
        ).read(searchQueryProvider(sessionId)),
        aggregateMode: true,
      ),
    );
  }

  Future<void> _showSourceDialog(BuildContext context, WidgetRef ref) async {
    final notifier = ref.read(aggregateSearchProvider.notifier);
    final selectedSources = ref.read(aggregateSearchProvider).selectedSources;
    final options = _sourceOptions(context, ref, selectedSources.keys);
    final selected = await showSourceSelectDialog(
      context,
      initial: selectedSources,
      sourceOptions: options,
    );
    if (selected != null) {
      await notifier.applySelectedSources(selected);
    }
  }

  List<({String pluginId, String title})> _sourceOptions(
    BuildContext context,
    WidgetRef ref,
    Iterable<String> selectedKeys,
  ) {
    final registry = ref.read(pluginRegistryProvider);
    final ordered = PluginRegistryService.I.sortPlugins(
      registry.plugins.values.where(
        (state) => state.isActive && !isLocalComicPluginId(state.uuid),
      ),
    );
    final selectedSet = selectedKeys.toSet();
    final result = <({String pluginId, String title})>[];
    for (final plugin in ordered) {
      if (!selectedSet.contains(plugin.uuid)) {
        continue;
      }
      result.add((
        pluginId: plugin.uuid,
        title: registry.pluginName(plugin.uuid),
      ));
    }
    return result;
  }
}

class _FilterChipsRow extends ConsumerWidget {
  const _FilterChipsRow();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final showHasResults = ref.watch(
      aggregateSearchProvider.select((s) => s.showHasResults),
    );
    final showErrors = ref.watch(
      aggregateSearchProvider.select((s) => s.showErrors),
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Wrap(
          alignment: WrapAlignment.start,
          spacing: 8,
          runSpacing: 8,
          children: [
            CalmFilterChip(
              label: t.search.hasResults,
              selected: showHasResults,
              onSelected: (value) => ref
                  .read(aggregateSearchProvider.notifier)
                  .toggleHasResults(value),
            ),
            CalmFilterChip(
              label: t.search.showErrors,
              selected: showErrors,
              onSelected: (value) => ref
                  .read(aggregateSearchProvider.notifier)
                  .toggleShowErrors(value),
            ),
          ],
        ),
      ),
    );
  }
}

class _ResultList extends ConsumerWidget {
  const _ResultList({required this.searchEvent});

  final SearchEvent searchEvent;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (selectedSources, showHasResults, showErrors) = ref.watch(
      aggregateSearchProvider.select(
        (s) => (s.selectedSources, s.showHasResults, s.showErrors),
      ),
    );
    final registry = ref.watch(pluginRegistryProvider);
    final selectedIds = selectedSources.keys.toSet();
    final pluginIds = PluginRegistryService.I
        .sortPlugins(
          registry.plugins.values.where(
            (plugin) =>
                selectedIds.contains(plugin.uuid) &&
                plugin.isActive &&
                !isLocalComicPluginId(plugin.uuid),
          ),
        )
        .map((plugin) => plugin.uuid)
        .where((id) => selectedSources[id] ?? false)
        .toList();

    if (pluginIds.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: CalmEmptyState(
            icon: Icons.travel_explore_rounded,
            title: t.search.noResults,
          ),
        ),
      );
    }

    return ComicCoverSurface(
      child: ListView(
        children: [
          for (final pluginId in pluginIds)
            _AggregateSourceSection(
              key: ValueKey('aggregate-source-section-$pluginId'),
              pluginId: pluginId,
              searchEvent: searchEvent,
              showHasResults: showHasResults,
              showErrors: showErrors,
            ),
        ],
      ).withWindowsWheel(),
    );
  }
}

class _AggregateSourceSection extends ConsumerWidget {
  const _AggregateSourceSection({
    super.key,
    required this.pluginId,
    required this.searchEvent,
    required this.showHasResults,
    required this.showErrors,
  });

  final String pluginId;
  final SearchEvent searchEvent;
  final bool showHasResults;
  final bool showErrors;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.calm;
    final m = context.calmMetrics;
    final (items: rawItems, error: rawError, refreshing: refreshing) = ref
        .watch(aggregateSourceSectionProvider(pluginId));
    final items = rawItems ?? const <dynamic>[];
    final error = rawError ?? '';
    final shouldShowResultSection = items.isNotEmpty || !showHasResults;
    final showErrorCard = showErrors && error.isNotEmpty;

    if (!shouldShowResultSection && !showErrorCard) {
      return const SizedBox.shrink();
    }

    final List<ComicSimplifyEntryInfo> entries = items.isNotEmpty
        ? mapToUnifiedComicSimplifyEntryInfoList(items)
        : const <ComicSimplifyEntryInfo>[];

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (shouldShowResultSection)
          Padding(
            key: ValueKey('aggregate-source-$pluginId'),
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _openSourceSearch(context, pluginId),
                  child: CalmSectionHeader(
                    title: _sourceTitle(ref, pluginId),
                    countText: t.search.resultCount(count: items.length),
                    actionLabel: t.common.more,
                    onActionTap: () => _openSourceSearch(context, pluginId),
                  ),
                ),
                const SizedBox(height: 8),
                if (entries.isNotEmpty)
                  ComicFixedSizeHorizontalList(
                    key: ValueKey('aggregate-list-$pluginId'),
                    entries: entries,
                    spacing: 10,
                    itemWidth: 112,
                  ),
                if (entries.isEmpty)
                  CalmStatusBanner(title: t.search.noResults),
              ],
            ),
          ),
        if (showErrorCard)
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CalmStatusBanner(
                  title: t.search.loadFailedForSource(
                    source: _sourceTitle(ref, pluginId),
                  ),
                  tone: CalmTone.danger,
                  trailing: refreshing
                      ? const CalmLoading(size: 16)
                      : CalmIconButton(
                          icon: Icons.refresh_rounded,
                          tooltip: t.common.refresh,
                          size: m.isMobile ? 32 : 26,
                          iconSize: m.isMobile ? 18 : 14,
                          onPressed: () => ref
                              .read(aggregateSearchProvider.notifier)
                              .refreshSource(pluginId),
                        ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 5, 4, 0),
                  child: Text(
                    error,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: m.caption, color: c.text2),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  String _sourceTitle(WidgetRef ref, String pluginId) {
    return ref.watch(
      pluginRegistryProvider.select(
        (registry) => registry.pluginName(pluginId),
      ),
    );
  }

  void _openSourceSearch(BuildContext context, String pluginId) {
    final currentStates = searchEvent.searchStates;
    final sessionId = ProviderScope.containerOf(
      context,
      listen: false,
    ).read(currentSearchSessionIdProvider);
    context.pushRoute(
      SearchResultRoute(
        key: ValueKey(const Uuid().v4()),
        searchEvent: searchEvent.copyWith(
          searchStates: currentStates.copyWith(from: pluginId),
          page: 1,
        ),
        searchSessionId: sessionId,
      ),
    );
  }
}
