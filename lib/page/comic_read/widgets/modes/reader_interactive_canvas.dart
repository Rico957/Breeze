import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zephyr/page/comic_read/controller/reader_column_scroll_handle.dart';
import 'package:zephyr/page/comic_read/controller/reader_input_controller.dart';
import 'package:zephyr/page/comic_read/controller/reader_volume_controller.dart';
import 'package:zephyr/page/comic_read/method/jump_chapter.dart';
import 'package:zephyr/page/comic_read/provider/reader_interaction_providers.dart';
import 'package:zephyr/page/comic_read/provider/reader_seamless_provider.dart';
import 'package:zephyr/page/comic_read/widgets/layout/read_layout.dart';
import 'package:zephyr/page/comic_read/widgets/modes/column_mode.dart';
import 'package:zephyr/page/comic_read/widgets/modes/row_mode.dart';
import 'package:zephyr/page/comic_read/widgets/navigation/vertical_pull_navigator.dart';
import 'package:zephyr/provider/comic_read_preference_provider.dart';
import 'package:zephyr/service/download/reader_activity_gate.dart';

/// 阅读器核心交互画布：承载键盘焦点、手势/缩放、以及列/行阅读模式切换。
///
/// 替代原先散落在 `ReaderInputController.buildInteractiveViewer` 与
/// `comic_read_interaction_part.dart` 中的混合拼装逻辑，通过 Riverpod
/// 精细监听自身所需的交互与模式字段，彻底与外层页/工具栏解耦。
class ReaderInteractiveCanvas extends ConsumerWidget {
  const ReaderInteractiveCanvas({
    super.key,
    required this.comicId,
    required this.from,
    required this.inputController,
    required this.columnScrollHandle,
    required this.scrollController,
    required this.pageController,
    required this.volumeController,
    required this.jumpChapter,
    required this.shouldIgnoreSlotSync,
    required this.onUserScrollActiveChanged,
    required this.onPrefetchAroundSlot,
    required this.onJumpToGlobalSlot,
  });

  final String comicId;
  final String from;
  final ReaderInputController inputController;
  final ReaderColumnScrollHandle columnScrollHandle;
  final ScrollController scrollController;
  final PageController pageController;
  final ReaderVolumeController volumeController;
  final JumpChapter jumpChapter;
  final bool Function() shouldIgnoreSlotSync;
  final ValueChanged<bool> onUserScrollActiveChanged;
  final ValueChanged<int> onPrefetchAroundSlot;
  final Future<void> Function(int targetGlobalSlot, {int prependedSlotCount})
  onJumpToGlobalSlot;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final config = ref.watch(
      effectiveReadSettingProvider.select(
        (s) => (
          readMode: s.readMode,
          doublePageMode: s.doublePageMode,
          doublePageLeadingBlank: s.doublePageLeadingBlank,
          doubleTapZoom: s.doubleTapZoom,
          doubleTapOpenMenu: s.doubleTapOpenMenu,
          zoomedContinuousScroll: s.zoomedContinuousScroll,
        ),
      ),
    );
    final (isCtrlPressed, isScrollLocked) = ref.watch(
      readerZoomStateProvider.select(
        (s) => (s.isCtrlPressed, s.isScrollLocked),
      ),
    );

    final isColumn = isColumnReadMode(config.readMode);
    final isDoubleTapActionEnabled =
        config.doubleTapZoom || config.doubleTapOpenMenu;
    final continuousScroll = config.zoomedContinuousScroll && isColumn;
    final scaleEnabled =
        !inputController.isDesktopPlatform ||
        isCtrlPressed ||
        isScrollLocked ||
        inputController.hasMultiTouchPointers ||
        inputController.isScaleAboveLockThreshold;

    final seamless = ref.read(readerSeamlessProvider.notifier);
    final seamlessEnabled = seamless.isSeamlessEnabled;

    Future<void> handleGlobalSlotChanged(int globalSlot) async {
      onPrefetchAroundSlot(globalSlot);
      if (!seamlessEnabled) return;
      final readSetting = ref.readEffectiveReadSetting();
      final result = await seamless.onGlobalSlotObserved(
        globalSlot,
        readSetting,
      );
      onPrefetchAroundSlot(globalSlot);
      if (result.targetGlobalSlot != null && context.mounted) {
        await onJumpToGlobalSlot(
          result.targetGlobalSlot!,
          prependedSlotCount: result.prependedSlotCount,
        );
      }
    }

    Future<void> handleBoundary({required bool previous}) async {
      if (!context.mounted) return;
      if (!seamlessEnabled) {
        await jumpChapter.jumpToChapter(context, previous);
        return;
      }
      final readSetting = ref.readEffectiveReadSetting();
      final currentSlot = ref.read(readerProgressProvider).currentSlot;
      final result = await seamless.triggerBoundary(
        previous: previous,
        readSetting: readSetting,
        currentGlobalSlot: currentSlot,
      );
      if (result.targetGlobalSlot != null && context.mounted) {
        await onJumpToGlobalSlot(
          result.targetGlobalSlot!,
          prependedSlotCount: result.prependedSlotCount,
        );
      }
    }

    Future<void> handleTransitionAction(int nextOrder) async {
      if (!seamlessEnabled || !context.mounted) return;
      final readSetting = ref.readEffectiveReadSetting();
      final currentSlot = ref.read(readerProgressProvider).currentSlot;
      final result = await seamless.onTransitionAction(
        nextOrder,
        readSetting,
        currentSlot,
      );
      if (result.targetGlobalSlot != null && context.mounted) {
        await onJumpToGlobalSlot(
          result.targetGlobalSlot!,
          prependedSlotCount: result.prependedSlotCount,
        );
      }
    }

    return Focus(
      focusNode: inputController.focusNode,
      autofocus: true,
      onKeyEvent: inputController.handleKeyEvent,
      child: Listener(
        onPointerDown: inputController.handlePointerDown,
        onPointerUp: inputController.handlePointerUpOrCancel,
        onPointerCancel: inputController.handlePointerUpOrCancel,
        onPointerSignal: inputController.handlePointerSignal,
        child: GestureDetector(
          onTap: () => unawaited(inputController.handleTap()),
          onTapDown: inputController.handleTapDown,
          onDoubleTapDown: isDoubleTapActionEnabled
              ? inputController.handleDoubleTapDown
              : null,
          onDoubleTap: isDoubleTapActionEnabled
              ? inputController.handleDoubleTap
              : null,
          child: InteractiveViewer(
            panAxis: continuousScroll ? PanAxis.horizontal : PanAxis.free,
            transformationController: inputController.transformationController,
            boundaryMargin: EdgeInsets.zero,
            minScale: kMinReaderScale,
            maxScale: kMaxReaderScale,
            scaleEnabled: scaleEnabled,
            interactionEndFrictionCoefficient: kReaderPanFriction,
            onInteractionStart: continuousScroll
                ? inputController.handleInteractionStart
                : null,
            onInteractionUpdate: (details) =>
                inputController.handleInteractionUpdate(
                  details,
                  continuousScroll: continuousScroll,
                ),
            onInteractionEnd: inputController.handleInteractionEnd,
            child: isColumn
                ? _ColumnReaderPane(
                    comicId: comicId,
                    from: from,
                    doublePageMode: config.doublePageMode,
                    doublePageLeadingBlank: config.doublePageLeadingBlank,
                    columnScrollHandle: columnScrollHandle,
                    scrollController: scrollController,
                    volumeController: volumeController,
                    jumpChapter: jumpChapter,
                    shouldIgnoreSlotSync: shouldIgnoreSlotSync,
                    onUserScrollActiveChanged: (active) {
                      onUserScrollActiveChanged(active);
                      ReaderActivityGate.instance.setScrolling(active);
                    },
                    onPrev: () => handleBoundary(previous: true),
                    onNext: () => handleBoundary(previous: false),
                    onGlobalSlotChanged: (slot) =>
                        unawaited(handleGlobalSlotChanged(slot)),
                    onTransitionAction: (order) =>
                        unawaited(handleTransitionAction(order)),
                  )
                : RowModeWidget(
                    key: ValueKey(config.readMode.toString()),
                    comicId: comicId,
                    pageController: pageController,
                    onPageDragStart: inputController.restoreScaleForPageDrag,
                    from: from,
                    jumpChapter: jumpChapter,
                    volumeController: volumeController,
                    shouldIgnoreSlotSync: shouldIgnoreSlotSync,
                    onUserScrollActiveChanged: onUserScrollActiveChanged,
                    onGlobalSlotChanged: (slot) =>
                        unawaited(handleGlobalSlotChanged(slot)),
                    onEdgePrevious: seamlessEnabled
                        ? () => handleBoundary(previous: true)
                        : null,
                    onEdgeNext: seamlessEnabled
                        ? () => handleBoundary(previous: false)
                        : null,
                    onTransitionAction: (order) =>
                        unawaited(handleTransitionAction(order)),
                  ),
          ),
        ),
      ),
    );
  }
}

/// 隔离监听上下章边界能力，避免边界变化重建外层 InteractiveViewer。
class _ColumnReaderPane extends ConsumerWidget {
  const _ColumnReaderPane({
    required this.comicId,
    required this.from,
    required this.doublePageMode,
    required this.doublePageLeadingBlank,
    required this.columnScrollHandle,
    required this.scrollController,
    required this.volumeController,
    required this.jumpChapter,
    required this.shouldIgnoreSlotSync,
    required this.onUserScrollActiveChanged,
    required this.onPrev,
    required this.onNext,
    required this.onGlobalSlotChanged,
    required this.onTransitionAction,
  });

  final String comicId;
  final String from;
  final bool doublePageMode;
  final bool doublePageLeadingBlank;
  final ReaderColumnScrollHandle columnScrollHandle;
  final ScrollController scrollController;
  final ReaderVolumeController volumeController;
  final JumpChapter jumpChapter;
  final bool Function() shouldIgnoreSlotSync;
  final ValueChanged<bool> onUserScrollActiveChanged;
  final Future<void> Function() onPrev;
  final Future<void> Function() onNext;
  final ValueChanged<int> onGlobalSlotChanged;
  final ValueChanged<int> onTransitionAction;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final seamlessEnabled = ref
        .read(readerSeamlessProvider.notifier)
        .isSeamlessEnabled;
    final boundary = ref.watch(readerBoundaryCapabilityProvider);
    final canLoadPrev = seamlessEnabled
        ? boundary.canLoadPrev
        : jumpChapter.havePrev;
    final canLoadNext = seamlessEnabled
        ? boundary.canLoadNext
        : jumpChapter.haveNext;

    return VerticalPullNavigator(
      havePrev: canLoadPrev,
      haveNext: canLoadNext,
      onPrev: onPrev,
      onNext: onNext,
      builder: (context, physics) {
        return ColumnModeWidget(
          key: ValueKey('col_${doublePageMode}_$doublePageLeadingBlank'),
          comicId: comicId,
          columnScrollHandle: columnScrollHandle,
          scrollController: scrollController,
          from: from,
          parentPhysics: physics,
          volumeController: volumeController,
          shouldIgnoreSlotSync: shouldIgnoreSlotSync,
          onUserScrollActiveChanged: onUserScrollActiveChanged,
          onGlobalSlotChanged: onGlobalSlotChanged,
          onTransitionAction: onTransitionAction,
        );
      },
    );
  }
}
