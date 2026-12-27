import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zephyr/i18n/strings.g.dart';
import 'package:zephyr/page/comic_list/provider/plugin_paged_comic_list_provider.dart';
import 'package:zephyr/page/comic_list/view/plugin_comic_grid_sliver.dart';
import 'package:zephyr/ui/ui.dart';
import 'package:zephyr/widgets/comic_simplify_entry/comic_simplify_entry_mapper.dart';
import 'package:zephyr/widgets/error_view.dart';

export 'package:zephyr/page/comic_list/provider/plugin_paged_comic_list_provider.dart';

class PluginPagedComicListView extends StatelessWidget {
  const PluginPagedComicListView({
    super.key,
    required this.pluginId,
    required this.fnPath,
    required this.coreBuilder,
    required this.externBuilder,
    this.initialPage = 1,
    this.onPageChanged,
    this.shrinkWrap = false,
    this.physics,
    this.collectionTargetId,
    this.collectionTargetName,
    this.suppressNeedLoginEvent = false,
    this.detailed = false,
    this.bottomPadding = 0,
  });

  final String pluginId;
  final String fnPath;
  final PluginPageCoreBuilder coreBuilder;
  final PluginPageExternBuilder externBuilder;
  final int initialPage;
  final ValueChanged<int>? onPageChanged;
  final bool shrinkWrap;
  final ScrollPhysics? physics;
  final String? collectionTargetId;
  final String? collectionTargetName;
  final bool suppressNeedLoginEvent;
  final bool detailed;
  final double bottomPadding;

  @override
  Widget build(BuildContext context) {
    final config = PluginPagedComicListConfig(
      pluginId: pluginId,
      fnPath: fnPath,
      coreBuilder: coreBuilder,
      externBuilder: externBuilder,
      initialPage: initialPage,
      onPageChanged: onPageChanged,
      suppressNeedLoginEvent: suppressNeedLoginEvent,
    );
    return ProviderScope(
      overrides: [
        pluginPagedComicListConfigProvider.overrideWithValue(config),
        pluginPagedComicListProvider.overrideWith(PluginPagedComicList.new),
      ],
      child: _PluginPagedComicListBody(
        shrinkWrap: shrinkWrap,
        physics: physics,
        collectionTargetId: collectionTargetId,
        collectionTargetName: collectionTargetName,
        detailed: detailed,
        bottomPadding: bottomPadding,
      ),
    );
  }
}

class _PluginPagedComicListBody extends ConsumerStatefulWidget {
  const _PluginPagedComicListBody({
    required this.shrinkWrap,
    required this.physics,
    this.collectionTargetId,
    this.collectionTargetName,
    this.detailed = false,
    this.bottomPadding = 0,
  });

  final bool shrinkWrap;
  final ScrollPhysics? physics;
  final String? collectionTargetId;
  final String? collectionTargetName;
  final bool detailed;
  final double bottomPadding;

  @override
  ConsumerState<_PluginPagedComicListBody> createState() =>
      _PluginPagedComicListBodyState();
}

class _PluginPagedComicListBodyState
    extends ConsumerState<_PluginPagedComicListBody>
    with AutomaticKeepAliveClientMixin {
  final ScrollController scrollController = CalmScrollController();

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    scrollController.addListener(_onScroll);
    Future.microtask(() {
      if (!mounted) return;
      unawaited(ref.read(pluginPagedComicListProvider.notifier).loadInitial());
    });
  }

  @override
  void dispose() {
    scrollController.removeListener(_onScroll);
    scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final state = ref.watch(pluginPagedComicListProvider);
    return RefreshIndicator(
      onRefresh: () =>
          ref.read(pluginPagedComicListProvider.notifier).loadInitial(),
      child: switch (state.status) {
        PluginPagedComicListStatus.initial => const CustomScrollView(
          physics: AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverFillRemaining(
              hasScrollBody: false,
              child: Center(child: CalmLoading(size: 22)),
            ),
          ],
        ).withWindowsWheel(),
        PluginPagedComicListStatus.failure => CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverFillRemaining(
              hasScrollBody: false,
              child: ErrorView(
                errorMessage: '${state.result}\n${t.comicList.loadFailedRetry}',
                loginPluginId: state.loginPluginId,
                onRetry: () => unawaited(
                  ref.read(pluginPagedComicListProvider.notifier).loadInitial(),
                ),
              ),
            ),
          ],
        ).withWindowsWheel(),
        PluginPagedComicListStatus.loadingMore ||
        PluginPagedComicListStatus.loadingMoreFailure ||
        PluginPagedComicListStatus.success => _buildContent(context, state),
      },
    );
  }

  Widget _buildContent(BuildContext context, PluginPagedComicListState state) {
    if (state.list.isEmpty &&
        state.status == PluginPagedComicListStatus.success) {
      return CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverFillRemaining(
            hasScrollBody: false,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: CalmEmptyState(
                    icon: Icons.inbox_rounded,
                    title: t.comicList.nothingHere,
                  ),
                ),
              ),
            ),
          ),
        ],
      ).withWindowsWheel();
    }

    final list = mapToUnifiedComicSimplifyEntryInfoList(state.list);

    return PluginComicGridSliver(
      controller: scrollController,
      entries: list,
      hasReachedMax: state.hasReachedMax,
      isLoadingMore: state.status == PluginPagedComicListStatus.loadingMore,
      loadMoreFailed:
          state.status == PluginPagedComicListStatus.loadingMoreFailure,
      onRetryLoadMore: () => unawaited(
        ref.read(pluginPagedComicListProvider.notifier).retryLoadMore(),
      ),
      onLoadMore: () =>
          unawaited(ref.read(pluginPagedComicListProvider.notifier).loadMore()),
      shrinkWrap: widget.shrinkWrap,
      physics: widget.physics ?? const AlwaysScrollableScrollPhysics(),
      collectionTargetId: widget.collectionTargetId,
      collectionTargetName: widget.collectionTargetName,
      detailed: widget.detailed,
      bottomPadding: widget.bottomPadding,
    );
  }

  void _onScroll() {
    if (_isBottom) {
      unawaited(ref.read(pluginPagedComicListProvider.notifier).loadMore());
    }
  }

  bool get _isBottom {
    if (!scrollController.hasClients) return false;
    final maxScroll = scrollController.position.maxScrollExtent;
    if (maxScroll <= 0) return false;
    final currentScroll = scrollController.offset;
    return currentScroll >= (maxScroll * 0.9);
  }
}
