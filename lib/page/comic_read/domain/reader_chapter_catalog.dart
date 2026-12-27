import 'package:zephyr/page/comic_info/method/get_plugin_detail.dart';

/// 漫画章节目录的只读索引（纯领域层，无 UI / Riverpod 依赖）。
///
/// 负责把上游的 `comicInfo` 规范化为稳定的章节顺序表，并提供 O(1) 的
/// `order <-> catalogIndex`、相邻章查询、排序比较等基础能力。
class ReaderChapterCatalog {
  ReaderChapterCatalog._(this.chapters, this._orderToIndex);

  factory ReaderChapterCatalog.fromComicInfo(dynamic comicInfo, String from) {
    final refs = List<UnifiedComicChapterRef>.unmodifiable(
      resolveUnifiedComicChapters(comicInfo, from),
    );
    final orderToIndex = <int, int>{};
    for (var i = 0; i < refs.length; i++) {
      orderToIndex[refs[i].order] = i;
    }
    return ReaderChapterCatalog._(refs, orderToIndex);
  }

  factory ReaderChapterCatalog.fromRefs(List<UnifiedComicChapterRef> refs) {
    final unmodifiable = List<UnifiedComicChapterRef>.unmodifiable(refs);
    final orderToIndex = <int, int>{};
    for (var i = 0; i < unmodifiable.length; i++) {
      orderToIndex[unmodifiable[i].order] = i;
    }
    return ReaderChapterCatalog._(unmodifiable, orderToIndex);
  }

  final List<UnifiedComicChapterRef> chapters;
  final Map<int, int> _orderToIndex;

  int get length => chapters.length;

  bool get isEmpty => chapters.isEmpty;

  /// 超过 1 章才启用半无缝拼接。
  bool get isSeamlessEnabled => chapters.length > 1;

  int indexByOrder(int order) {
    final mapped = _orderToIndex[order];
    if (mapped != null && mapped >= 0) return mapped;
    return chapters.indexWhere((chapter) => chapter.order == order);
  }

  UnifiedComicChapterRef? refByOrder(int order) {
    final index = indexByOrder(order);
    if (index < 0 || index >= chapters.length) return null;
    return chapters[index];
  }

  int? previousOrderOf(int order) {
    final index = indexByOrder(order);
    if (index <= 0) return null;
    return chapters[index - 1].order;
  }

  int? nextOrderOf(int order) {
    final index = indexByOrder(order);
    if (index < 0 || index >= chapters.length - 1) return null;
    return chapters[index + 1].order;
  }

  bool canLoadPreviousFrom(int firstLoadedOrder) =>
      indexByOrder(firstLoadedOrder) > 0;

  bool canLoadNextFrom(int lastLoadedOrder) {
    final index = indexByOrder(lastLoadedOrder);
    return index >= 0 && index < chapters.length - 1;
  }

  bool shouldPrependOrder({
    required int targetOrder,
    required int firstLoadedOrder,
  }) {
    final firstIndex = indexByOrder(firstLoadedOrder);
    final targetIndex = indexByOrder(targetOrder);
    if (firstIndex < 0 || targetIndex < 0) return false;
    return targetIndex < firstIndex;
  }

  int compareOrders(int leftOrder, int rightOrder) {
    final left = indexByOrder(leftOrder);
    final right = indexByOrder(rightOrder);
    if (left == right) return leftOrder.compareTo(rightOrder);
    if (left < 0) return 1;
    if (right < 0) return -1;
    return left.compareTo(right);
  }

  String? rawTitleByOrder(int order) {
    final ref = refByOrder(order);
    if (ref == null) return null;
    final trimmed = ref.name.trim();
    return trimmed.isEmpty ? null : trimmed;
  }
}
