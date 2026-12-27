import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scrollview_observer/scrollview_observer.dart';
import 'package:zephyr/config/global/global_setting.dart';
import 'package:zephyr/page/comic_read/controller/reader_volume_controller.dart';
import 'package:zephyr/page/comic_read/method/webtoon_scroll_physics.dart';
import 'package:zephyr/page/comic_read/provider/reader_interaction_providers.dart';
import 'package:zephyr/page/comic_read/provider/reader_seamless_provider.dart';
import 'package:zephyr/page/comic_read/widgets/layout/read_layout.dart';
import 'package:zephyr/page/comic_read/widgets/modes/read_mode_slot_builder.dart';
import 'package:zephyr/page/comic_read/widgets/modes/read_mode_transition_style.dart';
import 'package:zephyr/page/comic_read/widgets/modes/read_mode_utils.dart';
import 'package:zephyr/provider/comic_read_preference_provider.dart';
import 'package:zephyr/provider/local_preference_provider.dart';
import 'package:zephyr/util/context/context_extensions.dart';

class ColumnModeWidget extends ConsumerStatefulWidget {
  final String comicId;
  final ListObserverController observerController;
  final ScrollController scrollController;
  final String from;
  final ScrollPhysics? parentPhysics;
  final ReaderVolumeController volumeController;
  final ValueChanged<bool> onUserScrollActiveChanged;
  final ValueChanged<int> onGlobalSlotChanged;
  final ValueChanged<int> onTransitionAction;
  final bool Function()? shouldIgnoreSlotSync;

  const ColumnModeWidget({
    super.key,
    required this.comicId,
    required this.observerController,
    required this.scrollController,
    required this.from,
    this.parentPhysics,
    required this.volumeController,
    required this.onUserScrollActiveChanged,
    required this.onGlobalSlotChanged,
    required this.onTransitionAction,
    this.shouldIgnoreSlotSync,
  });

  @override
  ConsumerState<ColumnModeWidget> createState() => _ColumnModeWidgetState();
}

class _ColumnModeWidgetState extends ConsumerState<ColumnModeWidget> {
  @override
  void dispose() {
    widget.onUserScrollActiveChanged(false);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scrollConfig = ref.watch(
      localPreferenceProvider.select(
        (state) => (state.webtoon.limitEnabled, state.webtoon.speedPercent),
      ),
    );
    // 仅监听条漫容器自身排版相关的阅读设置字段。
    final columnConfig = ref.watch(
      effectiveReadSettingProvider.select(
        (s) => (
          comicReadTopContainer: s.comicReadTopContainer,
          bgMode: s.readerBackgroundMode,
          sidePaddingEnabled: s.sidePaddingEnabled,
          sidePaddingPercent: s.sidePaddingPercent,
          isRtl: isReverseRowReadMode(s.readMode),
          preserveScrollPhysics:
              s.zoomedContinuousScroll && isColumnReadMode(s.readMode),
        ),
      ),
    );
    final disableScroll = ref.watch(
      readerZoomStateProvider.select((s) => s.isScrollLocked),
    );
    // 直接消费已预计算的槽位布局，无需在 build 内重算 doublePageSlots。
    final layout = ref.watch(readerSlotLayoutProvider);

    final rawBasePhysics = widget.parentPhysics != null
        ? widget.parentPhysics!.applyTo(const AlwaysScrollableScrollPhysics())
        : const AlwaysScrollableScrollPhysics();
    final basePhysics = scrollConfig.$1
        ? WebtoonDampedScrollPhysics(
            speedPercent: scrollConfig.$2,
            parent: rawBasePhysics,
          )
        : rawBasePhysics;
    // 锁定时仍挂父级物理：列表自身不接手势，但手工 drag 进来的
    // 滚动需要父级的边界回弹和松手惯性。
    final physics = !disableScroll
        ? basePhysics
        : columnConfig.preserveScrollPhysics
        ? NeverScrollableScrollPhysics(parent: basePhysics)
        : const NeverScrollableScrollPhysics();

    final isDoublePage = layout.enableDoublePage;
    final entries = layout.entries;
    final doublePageSlots = layout.doublePageSlots;
    final slotCount = layout.totalSlots;

    return LayoutBuilder(
      builder: (context, constraints) {
        final hideTop = !columnConfig.comicReadTopContainer;
        final padding = MediaQuery.paddingOf(context);
        final viewPadding = MediaQuery.viewPaddingOf(context);
        final backgroundColor = ReadSettingState(
          readerBackgroundMode: columnConfig.bgMode,
        ).resolveReaderBackgroundColor(Theme.of(context).brightness);
        final topInset = padding.top > 0 ? padding.top : viewPadding.top;
        final bottomInset = padding.bottom > 0
            ? padding.bottom
            : viewPadding.bottom;

        final double topPadding = hideTop ? 0 : topInset;
        final double bottomPadding = bottomInset + 50;

        final containerWidth = constraints.maxWidth;
        final contentWidth = getConstrainedImageWidth(
          containerWidth: containerWidth,
          enableSidePadding: columnConfig.sidePaddingEnabled,
          sidePaddingPercent: columnConfig.sidePaddingPercent,
        );

        const transitionStyle = ReadModeTransitionStyle.column;

        final listView = ListView.builder(
          padding: EdgeInsets.only(top: topPadding, bottom: bottomPadding),
          physics: physics,
          itemCount: slotCount,
          itemBuilder: (ctx, index) => buildReadModeSlot(
            context: ctx,
            slotIndex: index,
            singleItem: isDoublePage
                ? null
                : ReadModeSlotItem(entryIndex: index, entry: entries[index]),
            doublePageSlot: isDoublePage ? doublePageSlots[index] : null,
            axis: ReadModeAxis.column,
            containerWidth: containerWidth,
            contentWidth: contentWidth,
            backgroundColor: backgroundColor,
            isRtl: columnConfig.isRtl,
            comicId: widget.comicId,
            from: widget.from,
            onTransitionAction: widget.onTransitionAction,
            transitionStyle: transitionStyle,
          ),
          // Flutter 3.50 推荐 scrollCacheExtent，但 OHOS fork(3.47) 没有；
          // cacheExtent 两端都可用，保留并忽略弃用提示。
          // ignore: deprecated_member_use
          cacheExtent: context.screenHeight * 2,
          controller: widget.scrollController,
          addRepaintBoundaries: false,
        );

        // 维护"用户正在滚动"标记：仅由真实拖拽（dragDetails 非空）开始，
        // 直到松手后的惯性/回弹完全结束（ScrollEnd）才复位，供自动滚动让位。
        return NotificationListener<ScrollNotification>(
          onNotification: (notification) {
            if (notification is ScrollStartNotification &&
                notification.dragDetails != null) {
              widget.onUserScrollActiveChanged(true);
            } else if (notification is ScrollEndNotification) {
              widget.onUserScrollActiveChanged(false);
            }
            return false;
          },
          child: ListViewObserver(
            controller: widget.observerController,
            onObserve: (resultMap) {
              if (widget.shouldIgnoreSlotSync?.call() ?? false) return;
              final all = resultMap.displayingChildIndexList;
              if (all.isEmpty) return;

              final int middleValue = all[all.length ~/ 2];
              if (slotCount <= 0) return;

              final clampedPageIndex = middleValue.clamp(0, slotCount - 1);
              widget.onGlobalSlotChanged(clampedPageIndex);

              final progressNotifier = ref.read(
                readerProgressProvider.notifier,
              );
              if (ref.read(readerProgressProvider).currentSlot !=
                  clampedPageIndex) {
                progressNotifier.updateCurrentSlot(clampedPageIndex);
              }

              if (ref.read(readerMenuVisibleProvider)) {
                ref.read(readerMenuVisibleProvider.notifier).setVisible(false);
                widget.volumeController.enableInterception();
              }
            },
            child: listView,
          ),
        );
      },
    );
  }
}
