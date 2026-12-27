import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scrollview_observer/scrollview_observer.dart';
import 'package:zephyr/config/global/global_setting.dart';
import 'package:zephyr/page/comic_read/controller/reader_column_scroll_handle.dart';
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
  final ReaderColumnScrollHandle columnScrollHandle;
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
    required this.columnScrollHandle,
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
  final GlobalKey _centerKey = GlobalKey();
  final GlobalKey _reverseSliverKey = GlobalKey();
  final GlobalKey _forwardSliverKey = GlobalKey();
  late final ReaderColumnSliverBinding _sliverBinding;

  List<int> _visibleReverseIndices = const <int>[];
  List<int> _visibleForwardIndices = const <int>[];

  @override
  void initState() {
    super.initState();
    _sliverBinding = ReaderColumnSliverBinding(
      getReverseSliverContext: () => _reverseSliverKey.currentContext,
      getForwardSliverContext: () => _forwardSliverKey.currentContext,
    );
    widget.columnScrollHandle.attach(_sliverBinding);
  }

  @override
  void didUpdateWidget(covariant ColumnModeWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.columnScrollHandle, widget.columnScrollHandle)) {
      oldWidget.columnScrollHandle.detach(_sliverBinding);
      widget.columnScrollHandle.attach(_sliverBinding);
    }
  }

  @override
  void dispose() {
    widget.columnScrollHandle.detach(_sliverBinding);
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
    final pivotSlot = layout.columnCenterSlot.clamp(0, slotCount);
    final leadingCount = pivotSlot;
    final trailingCount = slotCount - pivotSlot;

    if (leadingCount == 0 && _visibleReverseIndices.isNotEmpty) {
      _visibleReverseIndices = const <int>[];
    }
    if (trailingCount == 0 && _visibleForwardIndices.isNotEmpty) {
      _visibleForwardIndices = const <int>[];
    }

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

        Widget buildSlot(BuildContext ctx, int globalSlot) {
          return buildReadModeSlot(
            context: ctx,
            slotIndex: globalSlot,
            singleItem: isDoublePage
                ? null
                : ReadModeSlotItem(
                    entryIndex: globalSlot,
                    entry: entries[globalSlot],
                  ),
            doublePageSlot: isDoublePage ? doublePageSlots[globalSlot] : null,
            axis: ReadModeAxis.column,
            containerWidth: containerWidth,
            contentWidth: contentWidth,
            backgroundColor: backgroundColor,
            isRtl: columnConfig.isRtl,
            comicId: widget.comicId,
            from: widget.from,
            onTransitionAction: widget.onTransitionAction,
            transitionStyle: transitionStyle,
          );
        }

        // 采用 CustomScrollView(center: _centerKey) 双向增长：
        // - 反向 sliver（位于 center 之前）：存放 [0, pivotSlot) 的前置章节与前导衔接卡，
        //   以倒序向上增长（负偏移）。追加任意多个上一话只在该 sliver 远端扩展，
        //   当前视口像素与已有槽位索引完全不变；且上一话图片异步撑开时向上扩展，不会顶动阅读位置。
        // - 正向 sliver（center）：存放 [pivotSlot, slotCount) 的初始章与后续章节。
        final scrollView = CustomScrollView(
          controller: widget.scrollController,
          physics: physics,
          center: _centerKey,
          // Flutter 3.50 推荐 scrollCacheExtent，但 OHOS fork(3.47) 没有；
          // cacheExtent 两端都可用，保留并忽略弃用提示。
          // ignore: deprecated_member_use
          cacheExtent: context.screenHeight * 2,
          slivers: [
            SliverPadding(
              padding: EdgeInsets.only(top: leadingCount > 0 ? topPadding : 0),
              sliver: SliverList.builder(
                key: _reverseSliverKey,
                itemCount: leadingCount,
                addRepaintBoundaries: false,
                itemBuilder: (ctx, reverseIndex) {
                  final globalSlot = pivotSlot - 1 - reverseIndex;
                  return buildSlot(ctx, globalSlot);
                },
              ),
            ),
            SliverPadding(
              key: _centerKey,
              padding: EdgeInsets.only(
                top: leadingCount == 0 ? topPadding : 0,
                bottom: bottomPadding,
              ),
              sliver: SliverList.builder(
                key: _forwardSliverKey,
                itemCount: trailingCount,
                addRepaintBoundaries: false,
                itemBuilder: (ctx, forwardIndex) {
                  final globalSlot = pivotSlot + forwardIndex;
                  return buildSlot(ctx, globalSlot);
                },
              ),
            ),
          ],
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
          child: SliverViewObserver(
            controller: widget.columnScrollHandle.observerController,
            sliverContexts: () => [
              if (_reverseSliverKey.currentContext != null)
                _reverseSliverKey.currentContext!,
              if (_forwardSliverKey.currentContext != null)
                _forwardSliverKey.currentContext!,
            ],
            onObserveAll: (resultMap) {
              if (widget.shouldIgnoreSlotSync?.call() ?? false) return;
              if (slotCount <= 0) return;

              final reverseCtx = _reverseSliverKey.currentContext;
              if (reverseCtx != null && resultMap.containsKey(reverseCtx)) {
                final model = resultMap[reverseCtx];
                _visibleReverseIndices =
                    model is ListViewObserveModel && model.visible
                    ? model.displayingChildIndexList
                    : const <int>[];
              }
              final forwardCtx = _forwardSliverKey.currentContext;
              if (forwardCtx != null && resultMap.containsKey(forwardCtx)) {
                final model = resultMap[forwardCtx];
                _visibleForwardIndices =
                    model is ListViewObserveModel && model.visible
                    ? model.displayingChildIndexList
                    : const <int>[];
              }

              final visibleGlobalSlots = <int>[];
              for (final reverseIndex in _visibleReverseIndices.reversed) {
                if (reverseIndex < 0 || reverseIndex >= leadingCount) continue;
                visibleGlobalSlots.add(pivotSlot - 1 - reverseIndex);
              }
              for (final forwardIndex in _visibleForwardIndices) {
                if (forwardIndex < 0 || forwardIndex >= trailingCount) continue;
                visibleGlobalSlots.add(pivotSlot + forwardIndex);
              }
              if (visibleGlobalSlots.isEmpty) return;

              final int middleValue =
                  visibleGlobalSlots[visibleGlobalSlots.length ~/ 2];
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
            child: scrollView,
          ),
        );
      },
    );
  }
}
