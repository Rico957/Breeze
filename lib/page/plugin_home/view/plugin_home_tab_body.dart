import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zephyr/i18n/strings.g.dart';
import 'package:zephyr/page/comic_list/models/comic_list_scene.dart';
import 'package:zephyr/page/comic_list/provider/comic_list_provider.dart';
import 'package:zephyr/page/comic_list/scene_filter/plugin_list_filter_dialog.dart';
import 'package:zephyr/page/comic_list/scene_filter/plugin_list_filter_schema.dart';
import 'package:zephyr/page/comic_list/view/plugin_paged_comic_list_view.dart';
import 'package:zephyr/page/discover/service/discover_router.dart';
import 'package:zephyr/page/discover/view/discover_scheme_renderer.dart';
import 'package:zephyr/page/mobile_nav_metrics.dart';
import 'package:zephyr/page/plugin_home/plugin_home_bundle.dart';
import 'package:zephyr/provider/global_setting_provider.dart';
import 'package:zephyr/ui/ui.dart';
import 'package:zephyr/widgets/error_view.dart';

/// tab 内容：scene 走 ComicList 现成渲染管线（无独立 Scaffold/AppBar），
/// page 走 DiscoverSchemeRenderer。
class PluginHomeTabBody extends ConsumerStatefulWidget {
  const PluginHomeTabBody({
    super.key,
    required this.pluginId,
    required this.tab,
    this.sceneSessionId,
  });

  final String pluginId;
  final PluginHomeTab tab;
  final String? sceneSessionId;

  @override
  ConsumerState<PluginHomeTabBody> createState() => _PluginHomeTabBodyState();
}

class _PluginHomeTabBodyState extends ConsumerState<PluginHomeTabBody>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final scene = widget.tab.scene;
    final sessionId = widget.sceneSessionId;
    if (scene != null && sessionId != null) {
      return _PluginHomeSceneBody(scene: scene, sessionId: sessionId);
    }
    if (scene != null) {
      return const _CalmBooting();
    }
    return _PluginHomePageBody(pluginId: widget.pluginId, tab: widget.tab);
  }
}

class _PluginHomeSceneBody extends ConsumerWidget {
  const _PluginHomeSceneBody({required this.scene, required this.sessionId});

  final ComicListScene scene;
  final String sessionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = comicListProvider(sessionId);
    final state = ref.watch(provider);
    final from = state.currentFrom;
    if (from.isEmpty) {
      return _missingSource();
    }
    if (state.sceneLoading) {
      return Center(child: CalmLoading(label: t.common.loading));
    }
    if (state.sceneError != null) {
      return ErrorView(
        errorMessage: state.sceneError!,
        loginPluginId: state.sceneLoginPluginId,
        onRetry: () => unawaited(ref.read(provider.notifier).reload()),
      );
    }
    if (state.requiresFilter &&
        state.filterLoading &&
        !state.hasResolvedFilter) {
      return Center(child: CalmLoading(label: t.common.loading));
    }
    if (state.requiresFilter &&
        state.filterError != null &&
        !state.hasResolvedFilter) {
      return ErrorView(
        errorMessage: state.filterError!,
        loginPluginId: state.filterLoginPluginId,
        onRetry: () => unawaited(ref.read(provider.notifier).loadFilter()),
      );
    }
    final loadedScene = state.scene;
    if (loadedScene == null) {
      return const SizedBox.shrink();
    }
    final request = loadedScene.body.request;
    if (request == null) {
      return _missingSource();
    }
    final filterCore = state.resolvedFilterCore;
    final filterExtern = state.resolvedFilterExtern;
    final listCore = <String, dynamic>{...request.core, ...filterCore};
    final listExtern = <String, dynamic>{...request.extern, ...filterExtern};
    return PluginPagedComicListView(
      key: ValueKey(
        '${request.fnPath}_${listCore}_${listExtern}_${state.startPage}_${state.pageJumpNonce}',
      ),
      pluginId: from,
      fnPath: request.fnPath,
      initialPage: state.startPage,
      onPageChanged: ref.read(provider.notifier).updateCurrentPage,
      coreBuilder: (page) => {...listCore, 'page': page},
      externBuilder: (_) => listExtern,
      suppressNeedLoginEvent: true,
      bottomPadding: MobileNavScope.maybeInsetOf(context),
      detailed: ref.watch(
        globalSettingNotifierProvider.select(
          (state) => state.bookshelfSetting.detailLayout,
        ),
      ),
    );
  }
}

class _PluginHomePageBody extends StatelessWidget {
  const _PluginHomePageBody({required this.pluginId, required this.tab});

  final String pluginId;
  final PluginHomeTab tab;

  @override
  Widget build(BuildContext context) {
    const renderer = DiscoverSchemeRenderer();
    return renderer.buildPage(
      context,
      from: pluginId,
      scheme: tab.pageScheme,
      data: tab.pageData,
      bottomPadding: MobileNavScope.maybeInsetOf(context),
      onReachBottom: () async {},
      onAction: (action, [coverContext]) => DiscoverRouter.route(
        context,
        action: action,
        currentFrom: pluginId,
        coverContext: coverContext,
      ),
      isLoadingMore: false,
      showLoadMoreRetry: false,
      onRetryLoadMore: () {},
    );
  }
}

Widget _missingSource() {
  return Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 440),
      child: CalmEmptyState(
        icon: Icons.link_off_rounded,
        title: t.comicList.missingSource,
      ),
    ),
  );
}

class _CalmBooting extends StatelessWidget {
  const _CalmBooting();

  @override
  Widget build(BuildContext context) {
    return Center(child: CalmLoading(label: t.common.loading));
  }
}

/// 打开 tab 对应 filter 对话框。
Future<void> openPluginHomeFilterDialog(
  BuildContext context,
  WidgetRef ref,
  String sessionId,
) async {
  final provider = comicListProvider(sessionId);
  final notifier = ref.read(provider.notifier);
  var current = ref.read(provider);
  if (current.requiresFilter && !current.hasResolvedFilter) {
    await notifier.loadFilter();
  }
  if (!context.mounted) return;
  current = ref.read(provider);
  final bundle = current.filterBundle;
  if (current.requiresFilter && bundle == null) return;
  final result = await PluginListFilterDialog.show(
    context,
    scheme:
        bundle?.scheme ?? const PluginListFilterSchema(title: '', fields: []),
    initialSelections: current.filterSelections.isNotEmpty
        ? current.filterSelections
        : (bundle?.defaultSelections ?? const <String, String>{}),
    currentPage: current.currentPage,
  );
  if (result == null || !context.mounted) return;
  notifier.applyFilterResult(
    selections: result.selections,
    jumpPage: result.jumpPage,
  );
}
