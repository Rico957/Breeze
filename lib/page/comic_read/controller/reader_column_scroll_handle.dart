import 'package:flutter/widgets.dart';
import 'package:scrollview_observer/scrollview_observer.dart';
import 'package:zephyr/page/comic_read/domain/reader_slot_mapper.dart';

/// 列模式双向 sliver（反向 sliver + 中心正向 sliver）的上下文绑定。
class ReaderColumnSliverBinding {
  const ReaderColumnSliverBinding({
    required this.getReverseSliverContext,
    required this.getForwardSliverContext,
  });

  final BuildContext? Function() getReverseSliverContext;
  final BuildContext? Function() getForwardSliverContext;
}

/// 统一管理条漫双向 `CustomScrollView(center: ...)` 的观察与精准跳转。
///
/// 反向 sliver 承载 `[0, columnCenterSlot)`（倒序向上增长，对应负滚动偏移），
/// 正向 sliver 承载 `[columnCenterSlot, totalSlots)`（顺序向下增长，对应非负滚动偏移）。
class ReaderColumnScrollHandle {
  ReaderColumnScrollHandle({ScrollController? scrollController})
    : scrollController = scrollController ?? ScrollController(),
      observerController = SliverObserverController(
        controller: scrollController,
      );

  final ScrollController scrollController;
  final SliverObserverController observerController;

  ReaderColumnSliverBinding? _binding;

  BuildContext? get reverseSliverContext => _binding?.getReverseSliverContext();

  BuildContext? get forwardSliverContext => _binding?.getForwardSliverContext();

  void attach(ReaderColumnSliverBinding binding) {
    _binding = binding;
  }

  void detach(ReaderColumnSliverBinding binding) {
    if (identical(_binding, binding)) {
      _binding = null;
    }
  }

  void clearScrollIndexCache() {
    final reverseCtx = reverseSliverContext;
    if (reverseCtx != null) {
      observerController.clearScrollIndexCache(sliverContext: reverseCtx);
    }
    final forwardCtx = forwardSliverContext;
    if (forwardCtx != null) {
      observerController.clearScrollIndexCache(sliverContext: forwardCtx);
    }
    if (reverseCtx == null && forwardCtx == null) {
      observerController.clearScrollIndexCache();
    }
  }

  /// 使用缓存/默认高度做一次有符号粗定位（支持负偏移的上一话区域与正偏移的当前/下一话区域）。
  bool jumpRoughToGlobalSlot({
    required ReaderSlotLayout layout,
    required int targetGlobalSlot,
    required double contentWidth,
    required Size Function(int cacheIndex) getSizeValue,
    required double defaultHeight,
    required double topPadding,
    required double topOffset,
  }) {
    if (!scrollController.hasClients || layout.isEmpty) return false;
    final position = scrollController.position;
    final estimatedOffset = layout.estimateColumnOffsetForSlot(
      targetGlobalSlot: targetGlobalSlot,
      contentWidth: contentWidth,
      getSizeValue: getSizeValue,
      defaultHeight: defaultHeight,
      topPadding: topPadding,
      topOffset: topOffset,
    );
    final clampedOffset = estimatedOffset.clamp(
      position.minScrollExtent,
      position.maxScrollExtent,
    );
    scrollController.jumpTo(clampedOffset);
    return true;
  }

  /// 通过 `SliverObserverController` 精确定位到指定全局槽位。
  Future<void> jumpPreciseToGlobalSlot({
    required ReaderSlotLayout layout,
    required int targetGlobalSlot,
    required double topOffset,
  }) async {
    if (!scrollController.hasClients || layout.isEmpty) return;

    final clampedTarget = targetGlobalSlot.clamp(0, layout.totalSlots - 1);
    final pivot = layout.columnCenterSlot.clamp(0, layout.totalSlots);

    if (clampedTarget == pivot) {
      final position = scrollController.position;
      final targetOffset = pivot == 0 ? 0.0 : -topOffset;
      scrollController.jumpTo(
        targetOffset.clamp(position.minScrollExtent, position.maxScrollExtent),
      );
      return;
    }

    if (clampedTarget < pivot) {
      final reverseCtx = reverseSliverContext;
      if (reverseCtx == null || !reverseCtx.mounted) return;
      final reverseIndex = pivot - 1 - clampedTarget;
      await observerController.jumpTo(
        sliverContext: reverseCtx,
        index: reverseIndex,
        alignment: 1.0,
        offset: (_) => -topOffset,
      );
      return;
    }

    final forwardCtx = forwardSliverContext;
    if (forwardCtx == null || !forwardCtx.mounted) return;
    final forwardIndex = clampedTarget - pivot;
    await observerController.jumpTo(
      sliverContext: forwardCtx,
      index: forwardIndex,
      alignment: 0.0,
      offset: (_) => topOffset,
    );
  }
}
