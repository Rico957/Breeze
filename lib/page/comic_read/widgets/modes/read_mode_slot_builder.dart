import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zephyr/page/comic_read/provider/reader_image_size_provider.dart';
import 'package:zephyr/page/comic_read/widgets/layout/read_layout.dart';
import 'package:zephyr/page/comic_read/widgets/modes/read_mode_image_builder.dart';
import 'package:zephyr/page/comic_read/widgets/modes/read_mode_transition_style.dart';
import 'package:zephyr/page/comic_read/widgets/modes/read_mode_utils.dart';

/// 阅读模式渲染轴。
enum ReadModeAxis { column, row }

/// 把单个显示槽位渲染为 Widget，不关心外层滚动容器。
///
/// [singleItem] 与 [doublePageSlot] 有且仅有一个非 null：
/// - 单页模式使用 [singleItem]；
/// - 双页模式使用 [doublePageSlot]。
Widget buildReadModeSlot({
  required BuildContext context,
  required int slotIndex,
  required ReadModeSlotItem? singleItem,
  required ReadModeDoublePageSlot? doublePageSlot,
  required ReadModeAxis axis,
  required double containerWidth,
  required double contentWidth,
  required Color backgroundColor,
  required bool isRtl,
  required String comicId,
  required String from,
  required ValueChanged<int>? onTransitionAction,
  required ReadModeTransitionStyle transitionStyle,
  bool seamlessDoublePage = false,
}) {
  assert(
    (singleItem == null) != (doublePageSlot == null),
    '必须且只能传入 singleItem 或 doublePageSlot 之一',
  );

  if (singleItem != null) {
    final entry = singleItem.entry;
    if (entry.type == ReadModeEntryType.transition) {
      return buildReadModeTransitionItem(
        entry: entry,
        backgroundColor: backgroundColor,
        onTap: () => onTransitionAction?.call(entry.chapterOrder),
        containerWidth: containerWidth,
        contentWidth: contentWidth,
        fixedCardSize: transitionStyle.fixedCardSize,
        outerPadding: transitionStyle.outerPadding,
        cardPadding: transitionStyle.cardPadding,
        minHeight: transitionStyle.minHeight,
        lineSpacing: transitionStyle.lineSpacing,
      );
    }

    if (axis == ReadModeAxis.column) {
      return _ColumnSingleImageSlot(
        slotIndex: slotIndex,
        item: singleItem,
        containerWidth: containerWidth,
        contentWidth: contentWidth,
        backgroundColor: backgroundColor,
        comicId: comicId,
        from: from,
      );
    }

    return _buildRowSingleImage(
      context: context,
      slotIndex: slotIndex,
      item: singleItem,
      containerWidth: containerWidth,
      contentWidth: contentWidth,
      backgroundColor: backgroundColor,
      comicId: comicId,
      from: from,
    );
  }

  final slot = doublePageSlot!;
  if (slot.transition != null) {
    final entry = slot.transition!.entry;
    return buildReadModeTransitionItem(
      entry: entry,
      backgroundColor: backgroundColor,
      onTap: () => onTransitionAction?.call(entry.chapterOrder),
      containerWidth: containerWidth,
      contentWidth: contentWidth,
      fixedCardSize: transitionStyle.fixedCardSize,
      outerPadding: transitionStyle.outerPadding,
      cardPadding: transitionStyle.cardPadding,
      minHeight: transitionStyle.minHeight,
      lineSpacing: transitionStyle.lineSpacing,
    );
  }

  if (axis == ReadModeAxis.column) {
    return _ColumnDoublePageImageSlot(
      slot: slot,
      slotIndex: slotIndex,
      containerWidth: containerWidth,
      contentWidth: contentWidth,
      backgroundColor: backgroundColor,
      isRtl: isRtl,
      comicId: comicId,
      from: from,
    );
  }

  return _buildRowDoublePageImage(
    context: context,
    slot: slot,
    slotIndex: slotIndex,
    containerWidth: containerWidth,
    contentWidth: contentWidth,
    backgroundColor: backgroundColor,
    isRtl: isRtl,
    comicId: comicId,
    from: from,
    seamlessDoublePage: seamlessDoublePage,
  );
}

/// 条漫单页槽位：只监听本槽位 `cacheIndex` 对应的缓存尺寸。
class _ColumnSingleImageSlot extends ConsumerWidget {
  const _ColumnSingleImageSlot({
    required this.slotIndex,
    required this.item,
    required this.containerWidth,
    required this.contentWidth,
    required this.backgroundColor,
    required this.comicId,
    required this.from,
  });

  final int slotIndex;
  final ReadModeSlotItem item;
  final double containerWidth;
  final double contentWidth;
  final Color backgroundColor;
  final String comicId;
  final String from;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entry = item.entry;
    final cacheIndex = _resolveImageCacheIndex(entry, item.entryIndex);
    final cachedSize = ref.watch(readerSlotImageSizeProvider(cacheIndex));
    final finalHeight = _resolveDisplayHeight(
      cachedSize: cachedSize,
      targetWidth: contentWidth,
    );

    return Container(
      color: backgroundColor,
      height: finalHeight,
      width: containerWidth,
      alignment: Alignment.center,
      child: SizedBox(
        width: contentWidth,
        height: finalHeight,
        child: buildReadModeImage(
          context: context,
          entry: entry,
          comicId: comicId,
          from: from,
          slotIndex: slotIndex,
          cacheIndex: cacheIndex,
          displayNumber: (entry.chapterPageIndex ?? 0) + 1,
          isColumn: true,
        ),
      ),
    );
  }
}

Widget _buildRowSingleImage({
  required BuildContext context,
  required int slotIndex,
  required ReadModeSlotItem item,
  required double containerWidth,
  required double contentWidth,
  required Color backgroundColor,
  required String comicId,
  required String from,
}) {
  final entry = item.entry;

  return Container(
    color: backgroundColor,
    width: containerWidth,
    alignment: Alignment.center,
    child: SizedBox(
      width: contentWidth,
      child: buildReadModeImage(
        context: context,
        entry: entry,
        comicId: comicId,
        from: from,
        slotIndex: slotIndex,
        cacheIndex: _resolveImageCacheIndex(entry, item.entryIndex),
        displayNumber: (entry.chapterPageIndex ?? 0) + 1,
        isColumn: false,
      ),
    ),
  );
}

/// 条漫双页槽位：只监听左右两张图各自的缓存尺寸。
class _ColumnDoublePageImageSlot extends ConsumerWidget {
  const _ColumnDoublePageImageSlot({
    required this.slot,
    required this.slotIndex,
    required this.containerWidth,
    required this.contentWidth,
    required this.backgroundColor,
    required this.isRtl,
    required this.comicId,
    required this.from,
  });

  final ReadModeDoublePageSlot slot;
  final int slotIndex;
  final double containerWidth;
  final double contentWidth;
  final Color backgroundColor;
  final bool isRtl;
  final String comicId;
  final String from;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final left = slot.left;
    final right = slot.right;
    if (left == null && right == null) return const SizedBox.shrink();

    final panelWidth = (contentWidth / 2).clamp(1.0, contentWidth);
    final leftCacheIndex = left != null
        ? _resolveImageCacheIndex(left.entry, left.entryIndex)
        : null;
    final rightCacheIndex = right != null
        ? _resolveImageCacheIndex(right.entry, right.entryIndex)
        : null;

    final pairSize = ref.watch(
      readerDoubleSlotImageSizeProvider(
        leftCacheIndex: leftCacheIndex,
        rightCacheIndex: rightCacheIndex,
      ),
    );

    final leftHeight = left != null
        ? _resolveDisplayHeight(
            cachedSize: pairSize.$1,
            targetWidth: panelWidth,
          )
        : 0.0;
    final rightHeight = right != null
        ? _resolveDisplayHeight(
            cachedSize: pairSize.$2,
            targetWidth: panelWidth,
          )
        : 0.0;
    final rowHeight = math
        .max(leftHeight, rightHeight)
        .clamp(1.0, double.infinity);

    final leftChild = SizedBox(
      width: panelWidth,
      height: rowHeight,
      child: left != null
          ? buildReadModeImage(
              context: context,
              entry: left.entry,
              comicId: comicId,
              from: from,
              slotIndex: slotIndex,
              cacheIndex: leftCacheIndex!,
              displayNumber: (left.entry.chapterPageIndex ?? 0) + 1,
              isColumn: true,
            )
          : const SizedBox.shrink(),
    );
    final rightChild = SizedBox(
      width: panelWidth,
      height: rowHeight,
      child: right != null
          ? buildReadModeImage(
              context: context,
              entry: right.entry,
              comicId: comicId,
              from: from,
              slotIndex: slotIndex,
              cacheIndex: rightCacheIndex!,
              displayNumber: (right.entry.chapterPageIndex ?? 0) + 1,
              isColumn: true,
            )
          : const SizedBox.shrink(),
    );

    final children = isRtl ? [rightChild, leftChild] : [leftChild, rightChild];

    return Container(
      color: backgroundColor,
      width: containerWidth,
      height: rowHeight,
      alignment: Alignment.center,
      child: SizedBox(
        width: contentWidth,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: children,
        ),
      ),
    );
  }
}

Widget _buildRowDoublePageImage({
  required BuildContext context,
  required ReadModeDoublePageSlot slot,
  required int slotIndex,
  required double containerWidth,
  required double contentWidth,
  required Color backgroundColor,
  required bool isRtl,
  required String comicId,
  required String from,
  required bool seamlessDoublePage,
}) {
  final panelWidth = (contentWidth / 2).clamp(1.0, contentWidth);

  if (seamlessDoublePage) {
    return _buildSeamlessRowDoublePageImage(
      context: context,
      slot: slot,
      slotIndex: slotIndex,
      containerWidth: containerWidth,
      contentWidth: contentWidth,
      backgroundColor: backgroundColor,
      isRtl: isRtl,
      comicId: comicId,
      from: from,
      panelWidth: panelWidth,
    );
  }

  final leftChild = SizedBox(
    width: panelWidth,
    child: slot.left != null
        ? buildReadModeImage(
            context: context,
            entry: slot.left!.entry,
            comicId: comicId,
            from: from,
            slotIndex: slotIndex,
            cacheIndex: _resolveImageCacheIndex(
              slot.left!.entry,
              slot.left!.entryIndex,
            ),
            displayNumber: (slot.left!.entry.chapterPageIndex ?? 0) + 1,
            isColumn: false,
          )
        : const SizedBox.shrink(),
  );
  final rightChild = SizedBox(
    width: panelWidth,
    child: slot.right != null
        ? buildReadModeImage(
            context: context,
            entry: slot.right!.entry,
            comicId: comicId,
            from: from,
            slotIndex: slotIndex,
            cacheIndex: _resolveImageCacheIndex(
              slot.right!.entry,
              slot.right!.entryIndex,
            ),
            displayNumber: (slot.right!.entry.chapterPageIndex ?? 0) + 1,
            isColumn: false,
          )
        : const SizedBox.shrink(),
  );

  final children = isRtl ? [rightChild, leftChild] : [leftChild, rightChild];

  return Container(
    color: backgroundColor,
    width: containerWidth,
    alignment: Alignment.center,
    child: SizedBox(
      width: contentWidth,
      child: Row(children: children),
    ),
  );
}

Widget _buildSeamlessRowDoublePageImage({
  required BuildContext context,
  required ReadModeDoublePageSlot slot,
  required int slotIndex,
  required double containerWidth,
  required double contentWidth,
  required Color backgroundColor,
  required bool isRtl,
  required String comicId,
  required String from,
  required double panelWidth,
}) {
  final left = slot.left;
  final right = slot.right;
  if (left == null && right == null) return const SizedBox.shrink();

  // 图片可能因视口高度限制而在半宽槽位内缩小；无缝模式把它们贴向中间边缘，
  // 避免两张图各自居中后在接缝处留下空白。
  final leftImageAlignment = isRtl
      ? Alignment.centerLeft
      : Alignment.centerRight;
  final rightImageAlignment = isRtl
      ? Alignment.centerRight
      : Alignment.centerLeft;

  final leftChild = SizedBox(
    width: panelWidth,
    child: left != null
        ? buildReadModeImage(
            context: context,
            entry: left.entry,
            comicId: comicId,
            from: from,
            slotIndex: slotIndex,
            cacheIndex: _resolveImageCacheIndex(left.entry, left.entryIndex),
            displayNumber: (left.entry.chapterPageIndex ?? 0) + 1,
            isColumn: false,
            imageAlignment: leftImageAlignment,
          )
        : const SizedBox.shrink(),
  );
  final rightChild = SizedBox(
    width: panelWidth,
    child: right != null
        ? buildReadModeImage(
            context: context,
            entry: right.entry,
            comicId: comicId,
            from: from,
            slotIndex: slotIndex,
            cacheIndex: _resolveImageCacheIndex(right.entry, right.entryIndex),
            displayNumber: (right.entry.chapterPageIndex ?? 0) + 1,
            isColumn: false,
            imageAlignment: rightImageAlignment,
          )
        : const SizedBox.shrink(),
  );

  final children = isRtl ? [rightChild, leftChild] : [leftChild, rightChild];

  return Container(
    color: backgroundColor,
    width: containerWidth,
    alignment: Alignment.topCenter,
    child: SizedBox(
      width: contentWidth,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    ),
  );
}

int _resolveImageCacheIndex(ReadModeEntry entry, int fallbackIndex) {
  final localPageIndex = entry.chapterPageIndex;
  if (entry.type != ReadModeEntryType.image || localPageIndex == null) {
    return fallbackIndex;
  }
  return resolveStableSizeCacheIndex(
    chapterOrder: entry.chapterOrder,
    localPageIndex: localPageIndex,
  );
}

double _resolveDisplayHeight({
  required Size cachedSize,
  required double targetWidth,
}) {
  if (cachedSize.width <= 0 || cachedSize.height <= 0) {
    return 1;
  }

  if ((cachedSize.width - targetWidth).abs() < 0.1) {
    return cachedSize.height;
  }

  final aspectRatio = cachedSize.height / cachedSize.width;
  return (targetWidth * aspectRatio).clamp(1.0, double.infinity);
}
