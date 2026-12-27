import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:zephyr/page/bookshelf/models/shelf_page_mode.dart';
import 'package:zephyr/provider/global_setting_provider.dart';

export 'package:zephyr/page/bookshelf/models/shelf_page_mode.dart';

part 'bookshelf_search_provider.freezed.dart';
part 'bookshelf_search_provider.g.dart';

@freezed
abstract class SearchStatusState with _$SearchStatusState {
  const factory SearchStatusState({
    @Default('') String keyword,
    @Default('dd') String sort,
    @Default(<String>[]) List<String> sources,
  }) = _SearchStatusState;
}

@freezed
abstract class BookshelfSearchState with _$BookshelfSearchState {
  const factory BookshelfSearchState({
    @Default(SearchStatusState()) SearchStatusState favorite,
    @Default(SearchStatusState()) SearchStatusState history,
    @Default(SearchStatusState()) SearchStatusState download,
  }) = _BookshelfSearchState;

  const BookshelfSearchState._();

  SearchStatusState stateOf(ShelfPageMode mode) {
    return switch (mode) {
      ShelfPageMode.favorite => favorite,
      ShelfPageMode.history => history,
      ShelfPageMode.download => download,
    };
  }

  BookshelfSearchState copyMode(ShelfPageMode mode, SearchStatusState next) {
    return switch (mode) {
      ShelfPageMode.favorite => copyWith(favorite: next),
      ShelfPageMode.history => copyWith(history: next),
      ShelfPageMode.download => copyWith(download: next),
    };
  }
}

/// 书架三个标签页（收藏 / 历史 / 下载）的搜索、排序与源筛选状态。
@riverpod
class BookshelfSearch extends _$BookshelfSearch {
  @override
  BookshelfSearchState build() {
    try {
      final setting = ref.read(
        globalSettingNotifierProvider.select((s) => s.bookshelfSetting),
      );
      return BookshelfSearchState(
        favorite: SearchStatusState(
          sort: setting.rememberFavoriteSort ? setting.favoriteSort : 'dd',
        ),
        history: SearchStatusState(
          sort: setting.rememberHistorySort ? setting.historySort : 'dd',
        ),
        download: SearchStatusState(
          sort: setting.rememberDownloadSort ? setting.downloadSort : 'dd',
        ),
      );
    } catch (_) {
      // 独立组件测试未注入全局设置时回落到默认值。
      return const BookshelfSearchState();
    }
  }

  void setKeyword(ShelfPageMode mode, String keyword) {
    if (!ref.mounted) return;
    final current = state.stateOf(mode);
    if (current.keyword == keyword) return;
    state = state.copyMode(mode, current.copyWith(keyword: keyword));
  }

  void setSort(ShelfPageMode mode, String sort) {
    if (!ref.mounted) return;
    final current = state.stateOf(mode);
    if (current.sort == sort) return;
    state = state.copyMode(mode, current.copyWith(sort: sort));
  }

  void setSources(ShelfPageMode mode, List<String> sources) {
    if (!ref.mounted) return;
    final current = state.stateOf(mode);
    if (_listEquals(current.sources, sources)) return;
    state = state.copyMode(mode, current.copyWith(sources: sources));
  }

  void syncSources(
    List<String> available, {
    List<String> autoSelect = const [],
  }) {
    if (!ref.mounted) return;
    if (available.isEmpty) {
      var nextState = state;
      for (final mode in ShelfPageMode.values) {
        if (nextState.stateOf(mode).sources.isNotEmpty) {
          nextState = nextState.copyMode(
            mode,
            nextState.stateOf(mode).copyWith(sources: const <String>[]),
          );
        }
      }
      if (nextState != state) {
        state = nextState;
      }
      return;
    }
    final autoSelectSet = autoSelect
        .map((item) => item.trim())
        .where((item) => item.isNotEmpty)
        .toSet();

    var nextState = state;
    for (final mode in ShelfPageMode.values) {
      final current = nextState
          .stateOf(mode)
          .sources
          .map((item) => item.trim())
          .where((item) => item.isNotEmpty)
          .toSet();
      final filtered = current.where(available.contains).toSet();
      filtered.addAll(autoSelectSet.where(available.contains));
      final nextSources = filtered.isEmpty
          ? available
          : available.where(filtered.contains).toList();
      if (!_listEquals(nextState.stateOf(mode).sources, nextSources)) {
        nextState = nextState.copyMode(
          mode,
          nextState.stateOf(mode).copyWith(sources: nextSources),
        );
      }
    }
    if (nextState != state) {
      state = nextState;
    }
  }

  bool _listEquals(List<String> left, List<String> right) {
    if (left.length != right.length) return false;
    for (var i = 0; i < left.length; i++) {
      if (left[i] != right[i]) return false;
    }
    return true;
  }
}

/// 单个书架标签页的搜索/排序/源筛选派生 Provider（细粒度监听）。
@riverpod
SearchStatusState bookshelfModeSearch(Ref ref, ShelfPageMode mode) {
  return ref.watch(bookshelfSearchProvider.select((s) => s.stateOf(mode)));
}
