import 'package:auto_route/auto_route.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zephyr/config/router/router.gr.dart';
import 'package:zephyr/i18n/strings.g.dart';
import 'package:zephyr/page/comic_info/models/unified_plugin_preview.dart';
import 'package:zephyr/page/comic_info/provider/comic_preview_provider.dart';
import 'package:zephyr/type/enum.dart';
import 'package:zephyr/ui/ui.dart';
import 'package:zephyr/provider/picture_provider.dart';
import 'package:zephyr/util/io/local_image.dart';

class ComicPreviewSliver extends ConsumerWidget {
  const ComicPreviewSliver({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(comicPreviewProvider);
    final cfg = ref.watch(comicPreviewConfigProvider);
    final comicId = cfg?.comicId ?? '';
    final from = cfg?.from ?? '';
    if (state.status == ComicPreviewStatus.failure && state.items.isEmpty) {
      return SliverMainAxisGroup(
        slivers: [
          _header(context),
          SliverToBoxAdapter(child: _initialFailure(context, ref)),
        ],
      );
    }

    if (state.status == ComicPreviewStatus.success &&
        state.items.isEmpty &&
        state.hasReachedMax) {
      return const SliverToBoxAdapter(child: SizedBox.shrink());
    }

    return SliverMainAxisGroup(
      slivers: [
        _header(context),
        if (state.status == ComicPreviewStatus.initial && state.items.isEmpty)
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 14),
              child: Center(child: CalmLoading()),
            ),
          )
        else ...[
          SliverGrid(
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 180,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 0.72,
            ),
            delegate: SliverChildBuilderDelegate(
              (context, index) => _ComicPreviewTile(
                key: ValueKey(_itemKey(state.items[index], index)),
                item: state.items[index],
                comicId: comicId,
                from: from,
              ),
              childCount: state.items.length,
            ),
          ),
          if (state.status == ComicPreviewStatus.loadingMore)
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 14),
                child: Center(child: CalmLoading()),
              ),
            ),
          _footer(context, ref, state),
        ],
      ],
    );
  }

  SliverToBoxAdapter _header(BuildContext context) {
    return SliverToBoxAdapter(
      child: Column(
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 10),
            child: CalmDivider(),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 10, bottom: 12),
            child: CalmSectionHeader(title: t.comicInfo.preview),
          ),
        ],
      ),
    );
  }

  Widget _initialFailure(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Center(
        child: CalmButton(
          label: t.searchResult.retry,
          icon: Icons.refresh_rounded,
          variant: CalmButtonVariant.tonal,
          onPressed: () => ref.read(comicPreviewProvider.notifier).load(),
        ),
      ),
    );
  }

  Widget _footer(BuildContext context, WidgetRef ref, ComicPreviewState state) {
    if (state.hasReachedMax) {
      return const SliverToBoxAdapter(child: SizedBox.shrink());
    }
    if (state.status == ComicPreviewStatus.getMoreFailure) {
      return SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Center(
            child: CalmButton(
              label: t.oldHome.loadMoreFailed,
              icon: Icons.refresh_rounded,
              variant: CalmButtonVariant.tonal,
              size: CalmButtonSize.xs,
              onPressed: () =>
                  ref.read(comicPreviewProvider.notifier).load(loadMore: true),
            ),
          ),
        ),
      );
    }
    if (state.status == ComicPreviewStatus.loadingMore) {
      return const SliverToBoxAdapter(child: SizedBox.shrink());
    }
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.only(top: 6, bottom: 14),
        child: Center(
          child: CalmButton(
            label: t.oldHome.loadMore,
            trailingIcon: Icons.keyboard_arrow_down_rounded,
            variant: CalmButtonVariant.ghost,
            size: CalmButtonSize.xs,
            onPressed: () =>
                ref.read(comicPreviewProvider.notifier).load(loadMore: true),
          ),
        ),
      ),
    );
  }

  String _itemKey(UnifiedPluginPreviewItem item, int index) {
    if (item.id.trim().isNotEmpty) return item.id;
    return '${item.path}|${item.url}|$index';
  }
}

class _ComicPreviewTile extends ConsumerWidget {
  const _ComicPreviewTile({
    super.key,
    required this.item,
    required this.comicId,
    required this.from,
  });

  final UnifiedPluginPreviewItem item;
  final String comicId;
  final String from;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final m = context.calmMetrics;
    final pictureInfo = PictureInfo(
      from: from,
      url: item.url,
      path: item.path,
      cartoonId: comicId,
      chapterId: 'preview',
      pictureType: PictureType.comic,
      extern: item.extern,
    );
    return ref
        .watch(cachedPictureProvider(pictureInfo: pictureInfo))
        .when(
          loading: () => _tileBackground(
            context,
            Icon(
              Icons.image_outlined,
              size: m.isMobile ? 22 : 18,
              color: context.calm.text3.withValues(alpha: 0.7),
            ),
          ),
          data: (imagePath) => _HoverablePreviewImage(
            imagePath: imagePath,
            onTap: () =>
                context.pushRoute(FullRouteImageRoute(imagePath: imagePath)),
          ),
          error: (_, _) => MouseRegion(
            cursor: SystemMouseCursors.click,
            child: GestureDetector(
              onTap: () => ref.invalidate(
                cachedPictureProvider(pictureInfo: pictureInfo),
              ),
              child: _tileBackground(
                context,
                Icon(
                  Icons.refresh_rounded,
                  size: m.isMobile ? 22 : 18,
                  color: context.calm.text2,
                ),
              ),
            ),
          ),
        );
  }

  Widget _tileBackground(BuildContext context, Widget child) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.calm.surface2,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Center(child: child),
    );
  }
}

class _HoverablePreviewImage extends StatefulWidget {
  const _HoverablePreviewImage({required this.imagePath, required this.onTap});

  final String imagePath;
  final VoidCallback onTap;

  @override
  State<_HoverablePreviewImage> createState() => _HoverablePreviewImageState();
}

class _HoverablePreviewImageState extends State<_HoverablePreviewImage> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final c = context.calm;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          curve: Curves.easeOut,
          decoration: BoxDecoration(
            color: c.surface2,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: _hovered
                  ? c.accentBorder
                  : c.accentBorder.withValues(alpha: 0),
              width: 1.5,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: Center(
            child: localImage(
              widget.imagePath,
              fit: BoxFit.contain,
              cacheWidth: 360,
            ),
          ),
        ),
      ),
    );
  }
}
