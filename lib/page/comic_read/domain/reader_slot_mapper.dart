import 'dart:math' as math;
import 'dart:ui' show Size;

import 'package:zephyr/config/global/global_setting.dart';
import 'package:zephyr/page/comic_read/domain/reader_chapter_catalog.dart';
import 'package:zephyr/page/comic_read/model/normal_comic_ep_info.dart';
import 'package:zephyr/page/comic_read/model/seamless_chapter.dart';
import 'package:zephyr/page/comic_read/model/seamless_transition_state.dart';
import 'package:zephyr/page/comic_read/widgets/layout/read_layout.dart';
import 'package:zephyr/page/comic_read/widgets/modes/read_mode_utils.dart';

/// 单个显示槽位在条目表中的索引跨度。
class DisplaySlotSpan {
  const DisplaySlotSpan({
    required this.slotIndex,
    required this.primaryEntryIndex,
    this.secondaryEntryIndex,
    required this.isTransition,
    required this.chapterOrder,
  });

  final int slotIndex;
  final int primaryEntryIndex;
  final int? secondaryEntryIndex;
  final bool isTransition;

  /// 图片槽位对应所属章节 order；过渡卡片槽位对应卡片指向的 nextOrder。
  final int chapterOrder;
}

/// 某一章节在当前全局槽位表中的起始位置与槽位数量。
class ChapterSlotRange {
  const ChapterSlotRange({
    required this.chapterOrder,
    required this.startSlot,
    required this.slotCount,
  });

  final int chapterOrder;
  final int startSlot;
  final int slotCount;
}

/// 当前阅读视图的预计算槽位布局快照。
///
/// 由派生 Provider 在章节列表、过渡卡片或双页设置变化时一次性计算并缓存，
/// 避免滚动/翻页期间反复重建 `entries` 或线性扫描 `_forEachDisplaySlot`。
class ReaderSlotLayout {
  const ReaderSlotLayout({
    required this.entries,
    required this.doublePageSlots,
    required this.slots,
    required this.chapterRanges,
    required this.enableDoublePage,
    required this.insertLeadingBlank,
    required this.showChapterTransitionCard,
    required this.hasLeadingTransition,
    this.columnCenterSlot = 0,
  });

  static const empty = ReaderSlotLayout(
    entries: <ReadModeEntry>[],
    doublePageSlots: <ReadModeDoublePageSlot>[],
    slots: <DisplaySlotSpan>[],
    chapterRanges: <int, ChapterSlotRange>{},
    enableDoublePage: false,
    insertLeadingBlank: false,
    showChapterTransitionCard: true,
    hasLeadingTransition: false,
    columnCenterSlot: 0,
  );

  final List<ReadModeEntry> entries;
  final List<ReadModeDoublePageSlot> doublePageSlots;
  final List<DisplaySlotSpan> slots;
  final Map<int, ChapterSlotRange> chapterRanges;
  final bool enableDoublePage;
  final bool insertLeadingBlank;
  final bool showChapterTransitionCard;
  final bool hasLeadingTransition;

  /// 条漫双向 `CustomScrollView(center: ...)` 的中心锚点槽位（初始章节首槽）。
  ///
  /// 位于 `[0, columnCenterSlot)` 的槽位放入向上增长的反向 sliver；
  /// 位于 `[columnCenterSlot, totalSlots)` 的槽位放入向下增长的正向 sliver。
  /// 这样向上加载任意多个上一话时，正向与已有反向槽位的索引和滚动偏移量都保持不变，
  /// 彻底消除“先跳到上一章顶部再往下滚回当前位置”的视觉跳动。
  final int columnCenterSlot;

  int get totalSlots => slots.length;

  bool get isEmpty => slots.isEmpty;

  DisplaySlotSpan? spanAt(int globalSlot) {
    if (globalSlot < 0 || globalSlot >= slots.length) return null;
    return slots[globalSlot];
  }

  ReadModeEntry? primaryEntryAt(int globalSlot) {
    final span = spanAt(globalSlot);
    if (span == null) return null;
    return entries[span.primaryEntryIndex];
  }

  bool isTransitionSlot(int globalSlot) =>
      spanAt(globalSlot)?.isTransition ?? false;

  int? transitionNextOrderAt(int globalSlot) {
    final span = spanAt(globalSlot);
    if (span == null || !span.isTransition) return null;
    return span.chapterOrder;
  }

  ChapterSlotRange? chapterRangeByOrder(int chapterOrder) =>
      chapterRanges[chapterOrder];

  ChapterSlotRange? chapterRangeAtSlot(int globalSlot) {
    final span = spanAt(globalSlot);
    if (span == null || span.isTransition) return null;
    return chapterRanges[span.chapterOrder];
  }

  /// 默认进入位置：若头部存在过渡卡片则跳过它落在首图（1），否则为 0。
  int get entryDefaultGlobalSlot => hasLeadingTransition ? 1 : 0;

  /// 把无过渡卡的章节本地槽位换算到含前导过渡卡的全局槽位。
  int resolveHistoryGlobalSlot(int baseGlobalSlot) =>
      hasLeadingTransition ? baseGlobalSlot + 1 : baseGlobalSlot;

  /// 返回 [globalSlot] 之后需要预缓存的图片条目，按实际显示顺序排列。
  List<ReadModeEntry> resolveImageEntriesForPrefetch({
    required int globalSlot,
    required int count,
  }) {
    if (count <= 0 || slots.isEmpty) return const <ReadModeEntry>[];
    final start = math.max(0, globalSlot + 1);
    if (start >= slots.length) return const <ReadModeEntry>[];

    final result = <ReadModeEntry>[];
    for (var i = start; i < slots.length && result.length < count; i++) {
      final span = slots[i];
      if (span.isTransition) continue;
      final primary = entries[span.primaryEntryIndex];
      if (primary.type == ReadModeEntryType.image) {
        result.add(primary);
      }
      final secondaryIndex = span.secondaryEntryIndex;
      if (secondaryIndex != null && result.length < count) {
        final secondary = entries[secondaryIndex];
        if (secondary.type == ReadModeEntryType.image) {
          result.add(secondary);
        }
      }
    }
    return result;
  }

  double _estimateSlotHeight({
    required int slotIndex,
    required double contentWidth,
    required Size Function(int cacheIndex) getSizeValue,
    required double defaultHeight,
  }) {
    final span = slots[slotIndex];
    if (span.isTransition) {
      return 220.0;
    }

    final panelWidth = enableDoublePage
        ? (contentWidth / 2).clamp(1.0, contentWidth)
        : contentWidth;

    double entryHeight(ReadModeEntry entry, double targetWidth) {
      final localPageIndex = entry.chapterPageIndex ?? 0;
      final cacheIndex = resolveStableSizeCacheIndex(
        chapterOrder: entry.chapterOrder,
        localPageIndex: localPageIndex,
      );
      final size = getSizeValue(cacheIndex);
      if (size.width > 0 && size.height > 0) {
        return (size.height * (targetWidth / size.width)).clamp(
          1.0,
          double.infinity,
        );
      }
      return defaultHeight;
    }

    final primaryH = entryHeight(entries[span.primaryEntryIndex], panelWidth);
    final secondaryIndex = span.secondaryEntryIndex;
    if (!enableDoublePage || secondaryIndex == null) {
      return primaryH;
    }
    final secondaryH = entryHeight(entries[secondaryIndex], panelWidth);
    return math.max(primaryH, secondaryH);
  }

  /// 估算列模式下 [targetGlobalSlot] 之前所有槽位的累计高度（不含顶部边距）。
  double estimateColumnHeightBeforeSlot({
    required int targetGlobalSlot,
    required double contentWidth,
    required Size Function(int cacheIndex) getSizeValue,
    required double defaultHeight,
  }) {
    if (targetGlobalSlot <= 0 || slots.isEmpty) return 0.0;

    final limit = math.min(targetGlobalSlot, slots.length);
    var totalHeight = 0.0;
    for (var i = 0; i < limit; i++) {
      totalHeight += _estimateSlotHeight(
        slotIndex: i,
        contentWidth: contentWidth,
        getSizeValue: getSizeValue,
        defaultHeight: defaultHeight,
      );
    }
    return totalHeight;
  }

  /// 估算双向列模式（以 [columnCenterSlot] 为中心锚点）下 [targetGlobalSlot]
  /// 的有符号目标滚动偏移量：
  /// - `targetGlobalSlot < columnCenterSlot`：位于反向 sliver（负偏移）；
  /// - `targetGlobalSlot == columnCenterSlot`：位于中心锚点（0.0）；
  /// - `targetGlobalSlot > columnCenterSlot`：位于正向 sliver（正偏移）。
  double estimateColumnOffsetForSlot({
    required int targetGlobalSlot,
    required double contentWidth,
    required Size Function(int cacheIndex) getSizeValue,
    required double defaultHeight,
    double topPadding = 0.0,
    double topOffset = 0.0,
  }) {
    if (slots.isEmpty) return 0.0;

    final clampedTarget = targetGlobalSlot.clamp(0, slots.length - 1);
    final pivot = columnCenterSlot.clamp(0, slots.length);

    if (clampedTarget == pivot) {
      return 0.0;
    }

    if (clampedTarget < pivot) {
      var distance = 0.0;
      for (var i = clampedTarget; i < pivot; i++) {
        distance += _estimateSlotHeight(
          slotIndex: i,
          contentWidth: contentWidth,
          getSizeValue: getSizeValue,
          defaultHeight: defaultHeight,
        );
      }
      return -distance - topOffset;
    }

    var distance = 0.0;
    for (var i = pivot; i < clampedTarget; i++) {
      distance += _estimateSlotHeight(
        slotIndex: i,
        contentWidth: contentWidth,
        getSizeValue: getSizeValue,
        defaultHeight: defaultHeight,
      );
    }
    final leadingPadding = pivot == 0 ? topPadding : 0.0;
    return distance + leadingPadding - topOffset;
  }
}

/// 纯函数槽位映射器：把已加载章节 + 过渡状态 + 排版设置转换为 [ReaderSlotLayout]。
abstract final class ReaderSlotMapper {
  static ReaderSlotLayout buildLayout({
    required ReaderChapterCatalog catalog,
    required int initialOrder,
    required List<SeamlessChapter> loadedChapters,
    required Set<int> visibleTransitionNextOrders,
    required SeamlessTransitionStatus Function(int nextOrder)
    resolveTransitionStatus,
    required String Function(int order) resolveChapterTitle,
    required ReadSettingState readSetting,
  }) {
    final enableDoublePage = readSetting.doublePageMode;
    final insertLeadingBlank =
        enableDoublePage && readSetting.doublePageLeadingBlank;
    final showTransitionCard = readSetting.showChapterTransitionCard;

    final entries = _buildEntries(
      catalog: catalog,
      initialOrder: initialOrder,
      loadedChapters: loadedChapters,
      visibleTransitionNextOrders: visibleTransitionNextOrders,
      resolveTransitionStatus: resolveTransitionStatus,
      resolveChapterTitle: resolveChapterTitle,
      showTransitionCard: showTransitionCard,
    );

    if (entries.isEmpty) {
      return ReaderSlotLayout(
        entries: const <ReadModeEntry>[],
        doublePageSlots: const <ReadModeDoublePageSlot>[],
        slots: const <DisplaySlotSpan>[],
        chapterRanges: const <int, ChapterSlotRange>{},
        enableDoublePage: enableDoublePage,
        insertLeadingBlank: insertLeadingBlank,
        showChapterTransitionCard: showTransitionCard,
        hasLeadingTransition: false,
      );
    }

    final hasLeadingTransition =
        catalog.isSeamlessEnabled &&
        loadedChapters.isNotEmpty &&
        showTransitionCard &&
        visibleTransitionNextOrders.contains(loadedChapters.first.order) &&
        catalog.previousOrderOf(loadedChapters.first.order) != null;

    final spans = <DisplaySlotSpan>[];
    final doublePageSlots = <ReadModeDoublePageSlot>[];
    final chapterStart = <int, int>{};
    final chapterCount = <int, int>{};

    void recordChapterSlot(int slotIndex, int chapterOrder) {
      chapterStart.putIfAbsent(chapterOrder, () => slotIndex);
      chapterCount[chapterOrder] = (chapterCount[chapterOrder] ?? 0) + 1;
    }

    if (!enableDoublePage) {
      for (var i = 0; i < entries.length; i++) {
        final entry = entries[i];
        final isTransition = entry.type == ReadModeEntryType.transition;
        spans.add(
          DisplaySlotSpan(
            slotIndex: i,
            primaryEntryIndex: i,
            isTransition: isTransition,
            chapterOrder: entry.chapterOrder,
          ),
        );
        if (!isTransition) {
          recordChapterSlot(i, entry.chapterOrder);
        }
      }
    } else {
      var i = 0;
      var slotIndex = 0;
      var needLeadingBlank = insertLeadingBlank;
      int? lastImageChapterOrder;

      while (i < entries.length) {
        final current = entries[i];
        if (current.type == ReadModeEntryType.transition) {
          doublePageSlots.add(
            ReadModeDoublePageSlot.transition(
              ReadModeSlotItem(entryIndex: i, entry: current),
            ),
          );
          spans.add(
            DisplaySlotSpan(
              slotIndex: slotIndex,
              primaryEntryIndex: i,
              isTransition: true,
              chapterOrder: current.chapterOrder,
            ),
          );
          slotIndex++;
          i++;
          needLeadingBlank = insertLeadingBlank;
          lastImageChapterOrder = null;
          continue;
        }

        if (lastImageChapterOrder != null &&
            current.chapterOrder != lastImageChapterOrder) {
          needLeadingBlank = insertLeadingBlank;
        }

        if (needLeadingBlank) {
          doublePageSlots.add(
            ReadModeDoublePageSlot.images(
              right: ReadModeSlotItem(entryIndex: i, entry: current),
            ),
          );
          spans.add(
            DisplaySlotSpan(
              slotIndex: slotIndex,
              primaryEntryIndex: i,
              isTransition: false,
              chapterOrder: current.chapterOrder,
            ),
          );
          recordChapterSlot(slotIndex, current.chapterOrder);
          lastImageChapterOrder = current.chapterOrder;
          slotIndex++;
          i++;
          needLeadingBlank = false;
          continue;
        }

        final primaryIndex = i;
        final left = ReadModeSlotItem(entryIndex: primaryIndex, entry: current);
        i++;
        int? secondaryIndex;
        ReadModeSlotItem? right;
        if (i < entries.length &&
            entries[i].type == ReadModeEntryType.image &&
            entries[i].chapterOrder == current.chapterOrder) {
          secondaryIndex = i;
          right = ReadModeSlotItem(entryIndex: i, entry: entries[i]);
          i++;
        }

        doublePageSlots.add(
          ReadModeDoublePageSlot.images(left: left, right: right),
        );
        spans.add(
          DisplaySlotSpan(
            slotIndex: slotIndex,
            primaryEntryIndex: primaryIndex,
            secondaryEntryIndex: secondaryIndex,
            isTransition: false,
            chapterOrder: current.chapterOrder,
          ),
        );
        recordChapterSlot(slotIndex, current.chapterOrder);
        lastImageChapterOrder = current.chapterOrder;
        slotIndex++;
      }
    }

    final chapterRanges = <int, ChapterSlotRange>{
      for (final order in chapterStart.keys)
        order: ChapterSlotRange(
          chapterOrder: order,
          startSlot: chapterStart[order]!,
          slotCount: chapterCount[order]!,
        ),
    };

    final columnCenterSlot = (chapterRanges[initialOrder]?.startSlot ?? 0)
        .clamp(0, spans.length);

    return ReaderSlotLayout(
      entries: List<ReadModeEntry>.unmodifiable(entries),
      doublePageSlots: List<ReadModeDoublePageSlot>.unmodifiable(
        doublePageSlots,
      ),
      slots: List<DisplaySlotSpan>.unmodifiable(spans),
      chapterRanges: Map<int, ChapterSlotRange>.unmodifiable(chapterRanges),
      enableDoublePage: enableDoublePage,
      insertLeadingBlank: insertLeadingBlank,
      showChapterTransitionCard: showTransitionCard,
      hasLeadingTransition: hasLeadingTransition,
      columnCenterSlot: columnCenterSlot,
    );
  }

  /// 在两个布局快照间按内容身份（图片 `(chapterOrder, pageIndex)` 或过渡卡片）
  /// 映射全局槽位，保证切换阅读模式 / 单双页 / 首页留白 / 衔接卡片后不跳飞。
  static int remapGlobalSlot({
    required int currentGlobalSlot,
    required ReaderSlotLayout fromLayout,
    required ReaderSlotLayout toLayout,
  }) {
    if (fromLayout.isEmpty || toLayout.isEmpty) return 0;

    final safeFromSlot = currentGlobalSlot.clamp(0, fromLayout.totalSlots - 1);
    if (fromLayout.enableDoublePage == toLayout.enableDoublePage &&
        fromLayout.insertLeadingBlank == toLayout.insertLeadingBlank &&
        fromLayout.showChapterTransitionCard ==
            toLayout.showChapterTransitionCard) {
      return safeFromSlot;
    }

    final fromSpan = fromLayout.spanAt(safeFromSlot);
    if (fromSpan == null) return 0;

    final anchor = fromLayout.entries[fromSpan.primaryEntryIndex];
    if (anchor.type == ReadModeEntryType.image) {
      final targetOrder = anchor.chapterOrder;
      final targetPage = anchor.chapterPageIndex;
      for (final span in toLayout.slots) {
        if (span.isTransition) continue;
        final primary = toLayout.entries[span.primaryEntryIndex];
        if (primary.type == ReadModeEntryType.image &&
            primary.chapterOrder == targetOrder &&
            primary.chapterPageIndex == targetPage) {
          return span.slotIndex;
        }
        final secondaryIndex = span.secondaryEntryIndex;
        if (secondaryIndex != null) {
          final secondary = toLayout.entries[secondaryIndex];
          if (secondary.type == ReadModeEntryType.image &&
              secondary.chapterOrder == targetOrder &&
              secondary.chapterPageIndex == targetPage) {
            return span.slotIndex;
          }
        }
      }
      return 0;
    }

    // 衔接卡片槽位映射：优先匹配同一衔接卡片，若已关闭则落到下一章首页或上一章末页。
    final targetNextOrder = anchor.chapterOrder;
    final previousOrder = anchor.previousChapterOrder;
    int? matchedTransitionSlot;
    int? matchedNextChapterFirstSlot;
    int? matchedPrevChapterLastSlot;

    for (final span in toLayout.slots) {
      final primary = toLayout.entries[span.primaryEntryIndex];
      if (span.isTransition && primary.chapterOrder == targetNextOrder) {
        matchedTransitionSlot ??= span.slotIndex;
        continue;
      }
      if (!span.isTransition) {
        if (primary.chapterOrder == targetNextOrder) {
          matchedNextChapterFirstSlot ??= span.slotIndex;
        }
        if (previousOrder != null && primary.chapterOrder == previousOrder) {
          matchedPrevChapterLastSlot = span.slotIndex;
        }
      }
    }

    return matchedTransitionSlot ??
        matchedNextChapterFirstSlot ??
        matchedPrevChapterLastSlot ??
        (toLayout.totalSlots - 1);
  }

  static List<ReadModeEntry> _buildEntries({
    required ReaderChapterCatalog catalog,
    required int initialOrder,
    required List<SeamlessChapter> loadedChapters,
    required Set<int> visibleTransitionNextOrders,
    required SeamlessTransitionStatus Function(int nextOrder)
    resolveTransitionStatus,
    required String Function(int order) resolveChapterTitle,
    required bool showTransitionCard,
  }) {
    if (!catalog.isSeamlessEnabled || loadedChapters.isEmpty) {
      final epInfo = loadedChapters.isNotEmpty
          ? loadedChapters.first.epInfo
          : NormalComicEpInfo();
      return List<ReadModeEntry>.generate(epInfo.docs.length, (index) {
        final doc = epInfo.docs[index];
        return ReadModeEntry.image(
          doc: doc,
          chapterId: epInfo.epId,
          chapterOrder: initialOrder,
          chapterTitle: epInfo.epName,
          chapterPageIndex: index,
        );
      }, growable: false);
    }

    bool shouldShowTransition(int nextOrder) {
      if (!showTransitionCard) return false;
      if (!visibleTransitionNextOrders.contains(nextOrder)) return false;
      return catalog.previousOrderOf(nextOrder) != null;
    }

    final entries = <ReadModeEntry>[];
    for (var i = 0; i < loadedChapters.length; i++) {
      final chapter = loadedChapters[i];
      final chapterOrder = chapter.order;

      if (shouldShowTransition(chapterOrder)) {
        final previousOrder = catalog.previousOrderOf(chapterOrder);
        if (previousOrder != null) {
          entries.add(
            ReadModeEntry.transition(
              chapterOrder: chapterOrder,
              chapterTitle: resolveChapterTitle(chapterOrder),
              previousChapterOrder: previousOrder,
              previousChapterTitle: resolveChapterTitle(previousOrder),
              transitionStatus: resolveTransitionStatus(chapterOrder),
            ),
          );
        }
      }

      for (
        var pageIndex = 0;
        pageIndex < chapter.epInfo.docs.length;
        pageIndex++
      ) {
        final doc = chapter.epInfo.docs[pageIndex];
        entries.add(
          ReadModeEntry.image(
            doc: doc,
            chapterId: chapter.epInfo.epId,
            chapterOrder: chapter.order,
            chapterTitle: chapter.epInfo.epName,
            chapterPageIndex: pageIndex,
          ),
        );
      }
    }

    final endBoundaryNextOrder = catalog.nextOrderOf(loadedChapters.last.order);
    if (endBoundaryNextOrder != null &&
        shouldShowTransition(endBoundaryNextOrder)) {
      final previousOrder = catalog.previousOrderOf(endBoundaryNextOrder);
      if (previousOrder != null) {
        entries.add(
          ReadModeEntry.transition(
            chapterOrder: endBoundaryNextOrder,
            chapterTitle: resolveChapterTitle(endBoundaryNextOrder),
            previousChapterOrder: previousOrder,
            previousChapterTitle: resolveChapterTitle(previousOrder),
            transitionStatus: resolveTransitionStatus(endBoundaryNextOrder),
          ),
        );
      }
    }

    return entries;
  }
}
