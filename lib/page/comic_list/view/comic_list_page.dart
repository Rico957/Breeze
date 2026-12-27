import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zephyr/i18n/strings.g.dart';
import 'package:zephyr/page/comic_list/models/comic_list_scene.dart';
import 'package:zephyr/page/comic_list/provider/comic_list_provider.dart';
import 'package:zephyr/page/comic_list/scene_filter/plugin_list_filter_dialog.dart';
import 'package:zephyr/page/comic_list/scene_filter/plugin_list_filter_schema.dart';
import 'package:zephyr/page/comic_list/view/plugin_paged_comic_list_view.dart';
import 'package:zephyr/provider/global_setting_provider.dart';
import 'package:zephyr/ui/ui.dart';
import 'package:zephyr/widgets/error_view.dart';

@RoutePage()
class ComicListPage extends StatefulWidget {
  const ComicListPage({
    super.key,
    this.title,
    this.scene,
    this.sceneSource,
    this.sceneBundleFnPath,
    this.sceneBundleFnPathFallback,
  });

  final String? title;
  final ComicListScene? scene;
  final String? sceneSource;
  final String? sceneBundleFnPath;
  final String? sceneBundleFnPathFallback;

  @override
  State<ComicListPage> createState() => _ComicListPageState();
}

class _ComicListPageState extends State<ComicListPage> {
  late final String _sessionId;

  @override
  void initState() {
    super.initState();
    _sessionId = createComicListSession(
      ComicListSessionConfig(
        initialScene: widget.scene,
        sceneSource: widget.sceneSource,
        sceneBundleFnPath: widget.sceneBundleFnPath,
        sceneBundleFnPathFallback: widget.sceneBundleFnPathFallback,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return _ComicListView(sessionId: _sessionId, title: widget.title);
  }
}

class _ComicListView extends ConsumerStatefulWidget {
  const _ComicListView({required this.sessionId, this.title});

  final String sessionId;
  final String? title;

  @override
  ConsumerState<_ComicListView> createState() => _ComicListViewState();
}

class _ComicListViewState extends ConsumerState<_ComicListView>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  ComicListProvider get _provider => comicListProvider(widget.sessionId);

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final state = ref.watch(_provider);
    final pageTitle =
        widget.title ?? (state.scene?.title ?? t.comicList.defaultTitle);

    return CalmPageScaffold(
      title: pageTitle,
      // 漫画宫格需要占满整行（桌面端也铺满），限宽交给宫格自身的断点。
      maxContentWidth: null,
      actions: [
        CalmAnimatedAction(
          child: state.canOpenFilter
              ? CalmIconButton(
                  icon: Icons.tune_rounded,
                  tooltip: t.comicList.filter,
                  selected: state.hasActiveFilter,
                  onPressed: () => _openFilterDialog(context),
                )
              : null,
        ),
      ],
      body: _buildBody(context, state),
    );
  }

  Widget _buildBody(BuildContext context, ComicListState state) {
    final currentFrom = state.currentFrom;

    if (currentFrom.isEmpty) {
      return _centered(
        CalmEmptyState(
          icon: Icons.extension_off_rounded,
          title: t.comicList.missingSource,
        ),
      );
    }

    if (state.sceneLoading) {
      return const Center(child: CalmLoading(size: 22));
    }

    if (state.sceneError != null) {
      return _centered(
        ErrorView(
          errorMessage: state.sceneError!,
          loginPluginId: state.sceneLoginPluginId,
          onRetry: () => unawaited(ref.read(_provider.notifier).reload()),
        ),
      );
    }

    if (state.requiresFilter &&
        state.filterLoading &&
        !state.hasResolvedFilter) {
      return const Center(child: CalmLoading(size: 22));
    }

    if (state.requiresFilter &&
        state.filterError != null &&
        !state.hasResolvedFilter) {
      return _centered(
        ErrorView(
          errorMessage: state.filterError!,
          loginPluginId: state.filterLoginPluginId,
          onRetry: () => unawaited(ref.read(_provider.notifier).loadFilter()),
        ),
      );
    }

    final scene = state.scene;
    if (scene != null) {
      return _buildSceneBody(state, scene);
    }

    return _centered(
      CalmEmptyState(icon: Icons.inbox_rounded, title: t.comicList.nothingHere),
    );
  }

  Widget _centered(Widget child) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: Padding(padding: const EdgeInsets.all(16), child: child),
      ),
    );
  }

  Widget _buildSceneBody(ComicListState state, ComicListScene scene) {
    final request = scene.body.request!;
    final filterCore = state.resolvedFilterCore;
    final filterExtern = state.resolvedFilterExtern;
    final listCore = <String, dynamic>{...request.core, ...filterCore};
    final listExtern = <String, dynamic>{...request.extern, ...filterExtern};
    final collectionTargetId = _resolveCollectionTargetId(
      request: request,
      core: listCore,
      extern: listExtern,
    );

    return PluginPagedComicListView(
      key: ValueKey(
        '${request.fnPath}_${listCore}_${listExtern}_${state.startPage}_${state.pageJumpNonce}',
      ),
      pluginId: state.currentFrom,
      fnPath: request.fnPath,
      initialPage: state.startPage,
      onPageChanged: (page) =>
          ref.read(_provider.notifier).updateCurrentPage(page),
      coreBuilder: (page) => {...listCore, 'page': page},
      externBuilder: (_) => listExtern,
      collectionTargetId: collectionTargetId,
      detailed: ref.watch(
        globalSettingNotifierProvider.select(
          (state) => state.bookshelfSetting.detailLayout,
        ),
      ),
    );
  }

  String? _resolveCollectionTargetId({
    required ComicListRequestConfig request,
    required Map<String, dynamic> core,
    required Map<String, dynamic> extern,
  }) {
    final isCloudFavoriteScene =
        request.fnPath == 'getCloudFavoriteData' ||
        extern['source']?.toString() == 'cloudFavorite';
    if (!isCloudFavoriteScene) {
      return null;
    }
    final targetId = core['folderId'] ?? extern['folderId'];
    final normalized = targetId?.toString().trim() ?? '';
    return normalized.isEmpty ? null : normalized;
  }

  Future<void> _openFilterDialog(BuildContext context) async {
    final notifier = ref.read(_provider.notifier);
    var current = ref.read(_provider);

    if (current.requiresFilter && !current.hasResolvedFilter) {
      await notifier.loadFilter();
    }
    if (!context.mounted) return;

    current = ref.read(_provider);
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
}
