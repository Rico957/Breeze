import 'dart:async';

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:zephyr/main.dart';
import 'package:zephyr/model/comic_info_meta.dart';
import 'package:zephyr/object_box/model.dart';

part 'search_bookmark_provider.freezed.dart';
part 'search_bookmark_provider.g.dart';

/// 单槽揭示总线：管理页跳转时把整条书签传给结果页，
/// 落地后按“页内序号”精确定位并高亮。
class SearchBookmarkReveal {
  SearchBookmarkReveal._();

  static SearchBookmark? _pending;

  static void request(SearchBookmark bookmark) => _pending = bookmark;

  static SearchBookmark? consume() {
    final value = _pending;
    _pending = null;
    return value;
  }
}

enum SearchBookmarkStatus { initial, loading, success, failure }

@freezed
abstract class SearchBookmarkState with _$SearchBookmarkState {
  const factory SearchBookmarkState({
    @Default(SearchBookmarkStatus.initial) SearchBookmarkStatus status,
    @Default(<SearchBookmark>[]) List<SearchBookmark> items,
    @Default('') String result,
    @Default(<String>{}) Set<String> selectedSources,
    @Default(false) bool sortAscending,
  }) = _SearchBookmarkState;

  const SearchBookmarkState._();

  List<SearchBookmark> visibleItems(String query) {
    final filtered = items
        .where(
          (item) =>
              (selectedSources.isEmpty ||
                  selectedSources.contains(item.source)) &&
              (query.isEmpty ||
                  item.keyword.toLowerCase().contains(query) ||
                  item.anchorTitle.toLowerCase().contains(query)),
        )
        .toList();
    filtered.sort(
      (a, b) => sortAscending
          ? a.updatedAt.compareTo(b.updatedAt)
          : b.updatedAt.compareTo(a.updatedAt),
    );
    return filtered;
  }

  List<String> get availableSources {
    final set = <String>{};
    for (final item in items) {
      if (item.source.trim().isNotEmpty) set.add(item.source.trim());
    }
    return set.toList();
  }
}

/// 搜索书签 Notifier：SQLite 直读写，无同步、无墓碑。
@riverpod
class SearchBookmarkNotifier extends _$SearchBookmarkNotifier {
  @override
  SearchBookmarkState build() {
    unawaited(Future.microtask(loadAll));
    return const SearchBookmarkState();
  }

  Future<void> loadAll() async {
    if (!ref.mounted) return;
    state = state.copyWith(status: SearchBookmarkStatus.loading);
    try {
      final items = await database.bookmarks.getAll();
      if (!ref.mounted) return;
      state = state.copyWith(
        status: SearchBookmarkStatus.success,
        items: items,
      );
    } catch (e) {
      if (!ref.mounted) return;
      state = state.copyWith(
        status: SearchBookmarkStatus.failure,
        result: e.toString(),
      );
    }
  }

  void applyFilter({required Set<String> sources, required bool ascending}) {
    if (!ref.mounted) return;
    state = state.copyWith(
      selectedSources: Set<String>.from(sources),
      sortAscending: ascending,
    );
  }

  Future<SearchBookmark> add({
    required String source,
    required String keyword,
    required Map<String, dynamic> extern,
    required String anchorComicId,
    required String anchorTitle,
    required ComicImage? anchorCover,
    required int anchorPage,
    int anchorIndex = 0,
  }) async {
    final now = DateTime.now();
    final uniqueKey = searchBookmarkUniqueKey(source, keyword, anchorComicId);
    final existing = await database.bookmarks.getByKey(uniqueKey);
    final entity = SearchBookmark(
      id: existing?.id ?? 0,
      uniqueKey: uniqueKey,
      source: source.trim(),
      keyword: keyword.trim(),
      extern: extern,
      anchorComicId: anchorComicId.trim(),
      anchorTitle: anchorTitle,
      anchorCover: anchorCover,
      anchorPage: anchorPage,
      anchorIndex: anchorIndex < 0 ? 0 : anchorIndex,
      createdAt: existing?.createdAt ?? now,
      updatedAt: now,
    );
    await database.bookmarks.put(entity);
    if (ref.mounted) await loadAll();
    return entity;
  }

  Future<void> remove(SearchBookmark bookmark) async {
    await database.bookmarks.removeById(bookmark.id);
    if (ref.mounted) await loadAll();
  }
}
