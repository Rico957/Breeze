import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:zephyr/i18n/strings.g.dart';
import 'package:zephyr/main.dart';
import 'package:zephyr/object_box/model.dart';
import 'package:zephyr/page/bookshelf/method/shelf_load_isolate.dart';
import 'package:zephyr/page/bookshelf/provider/bookshelf_search_provider.dart';
import 'package:zephyr/page/bookshelf/service/comic_folder_service.dart';
import 'package:zephyr/page/bookshelf/service/comic_link_service.dart';
import 'package:zephyr/widgets/comic_simplify_entry/comic_simplify_entry_info.dart';

part 'folder_shelf_provider.freezed.dart';
part 'folder_shelf_provider.g.dart';

const String kFolderShelfRootPath = '';

@freezed
abstract class FolderShelfState with _$FolderShelfState {
  const factory FolderShelfState({
    required ShelfPageMode mode,
    @Default(kFolderShelfRootPath) String currentPath,

    /// 隐藏文件夹（平铺模式）：不展示文件夹层级，漫画跨文件夹混排。
    @Default(false) bool hideFolders,

    /// 隐藏文件夹及其内部漫画：仅展示根目录漫画。
    @Default(false) bool hideFolderComics,
    @Default(<ComicFolder>[]) List<ComicFolder> folders,
    @Default(<String, int>{}) Map<String, int> folderComicCounts,
    @Default(<String, ComicSimplifyEntryInfo>{})
    Map<String, ComicSimplifyEntryInfo> folderCovers,
    @Default(<ComicSimplifyEntryInfo>[]) List<ComicSimplifyEntryInfo> comics,
    @Default(<String, String>{}) Map<String, String> comicSearchTexts,
    SearchStatusState? search,
    @Default(false) bool isLoading,
    @Default(false) bool isLoadingMore,

    /// 下一页的原始行偏移（链接/历史）。
    @Default(0) int nextOffset,

    /// 是否还有更多页。
    @Default(false) bool hasMore,
    String? error,
    @Default(false) bool sortAscending,
    @Default(false) bool selectionMode,
    @Default(<String>{}) Set<String> selectedFolderPaths,
    @Default(<String>{}) Set<String> selectedComicKeys,
  }) = _FolderShelfState;

  const FolderShelfState._();

  bool get isRoot => currentPath == kFolderShelfRootPath;

  bool get hasSelection =>
      selectedFolderPaths.isNotEmpty || selectedComicKeys.isNotEmpty;

  int get selectedCount =>
      selectedFolderPaths.length + selectedComicKeys.length;

  List<String> get breadcrumbSegments => [
    _modeLabel(mode),
    ...currentPath.split('/').where((part) => part.isNotEmpty),
  ];

  static String _modeLabel(ShelfPageMode mode) {
    return switch (mode) {
      ShelfPageMode.favorite => t.bookshelf.favorite,
      ShelfPageMode.history => t.bookshelf.history,
      ShelfPageMode.download => t.bookshelf.download,
    };
  }
}

/// 书架目录与批量操作 Notifier（按 [ShelfPageMode] 分槽隔离）。
@riverpod
class FolderShelf extends _$FolderShelf {
  int _loadGeneration = 0;
  bool _isLoadingMore = false;
  bool _isDissolving = false;

  @override
  FolderShelfState build(ShelfPageMode mode) {
    ref.onDispose(() {
      _loadGeneration++;
    });
    return FolderShelfState(mode: mode);
  }

  ComicFolderType get _folderType => _toFolderType(state.mode);

  bool get _isHistoryMode => state.mode == ShelfPageMode.history;

  static ComicFolderType _toFolderType(ShelfPageMode mode) {
    return switch (mode) {
      ShelfPageMode.favorite => ComicFolderType.favorite,
      ShelfPageMode.history => ComicFolderType.history,
      ShelfPageMode.download => ComicFolderType.download,
    };
  }

  Future<void> loadRequested({
    SearchStatusState? search,
    bool? hideFolders,
    bool? hideFolderComics,
  }) async {
    if (!ref.mounted) return;
    final gen = ++_loadGeneration;
    final resolvedHideFolderComics = hideFolderComics ?? state.hideFolderComics;
    final resolvedHideFolders =
        (hideFolders ?? state.hideFolders) || resolvedHideFolderComics;
    final currentPath = resolvedHideFolders
        ? kFolderShelfRootPath
        : state.currentPath;
    state = state.copyWith(
      isLoading: true,
      error: null,
      hideFolders: resolvedHideFolders,
      hideFolderComics: resolvedHideFolderComics,
      currentPath: currentPath,
    );
    try {
      final effectiveSearch = search ?? state.search;
      final task = ShelfLoadTask(
        mode: state.mode.name,
        currentPath: currentPath,
        hideFolders: resolvedHideFolders,
        hideFolderComics: resolvedHideFolderComics,
        keyword: effectiveSearch?.keyword ?? '',
        sort: effectiveSearch?.sort ?? 'dd',
        sources: effectiveSearch?.sources ?? const <String>[],
        limit: shelfPageSize(state.mode),
      );
      final result = await database.runInIsolateWithDb(
        (db) => loadShelfInIsolate(db, task),
      );
      if (!ref.mounted || gen != _loadGeneration) return;
      state = state.copyWith(
        folders: result.folders,
        folderComicCounts: result.folderComicCounts,
        folderCovers: result.folderCovers,
        comics: result.comics,
        comicSearchTexts: result.searchTexts,
        search: effectiveSearch,
        sortAscending: effectiveSearch?.sort == 'da',
        isLoading: false,
        isLoadingMore: false,
        nextOffset: result.nextOffset,
        hasMore: result.hasMore,
        error: null,
      );
    } catch (e) {
      logger.e(e);
      if (!ref.mounted || gen != _loadGeneration) return;
      state = state.copyWith(
        isLoading: false,
        isLoadingMore: false,
        error: e.toString(),
      );
    }
  }

  Future<void> loadMoreRequested() async {
    if (!ref.mounted ||
        _isLoadingMore ||
        state.isLoading ||
        state.isLoadingMore ||
        !state.hasMore) {
      return;
    }
    _isLoadingMore = true;
    final offset = state.nextOffset;
    final mode = state.mode;
    final currentPath = state.currentPath;
    final hideFolders = state.hideFolders;
    final hideFolderComics = state.hideFolderComics;
    final search = state.search;
    state = state.copyWith(isLoadingMore: true, error: null);
    try {
      final task = ShelfLoadTask(
        mode: mode.name,
        currentPath: currentPath,
        hideFolders: hideFolders,
        hideFolderComics: hideFolderComics,
        keyword: search?.keyword ?? '',
        sort: search?.sort ?? 'dd',
        sources: search?.sources ?? const <String>[],
        offset: offset,
        limit: shelfPageSize(mode),
      );
      final result = await database.runInIsolateWithDb(
        (db) => loadShelfInIsolate(db, task),
      );
      if (!ref.mounted) return;
      if (state.nextOffset != offset ||
          state.mode != mode ||
          state.currentPath != currentPath ||
          state.hideFolders != hideFolders ||
          state.hideFolderComics != hideFolderComics ||
          state.search != search) {
        return;
      }
      final existing = <String>{
        for (final comic in state.comics) '${comic.from.trim()}:${comic.id}',
      };
      final added = <ComicSimplifyEntryInfo>[
        for (final comic in result.comics)
          if (existing.add('${comic.from.trim()}:${comic.id}')) comic,
      ];
      state = state.copyWith(
        comics: <ComicSimplifyEntryInfo>[...state.comics, ...added],
        comicSearchTexts: <String, String>{
          ...state.comicSearchTexts,
          ...result.searchTexts,
        },
        nextOffset: result.nextOffset,
        hasMore: result.hasMore,
        isLoadingMore: false,
        error: null,
      );
    } catch (e) {
      logger.e(e);
      if (!ref.mounted) return;
      state = state.copyWith(isLoadingMore: false, error: e.toString());
    } finally {
      _isLoadingMore = false;
    }
  }

  /// 同步切换路径并置 `isLoading = true`，随后触发异步加载（保留滑入动画所需的两步状态变化）。
  Future<void> enterFolder(String path) async {
    if (!ref.mounted || _isHistoryMode || state.hideFolders) return;
    state = state.copyWith(currentPath: path, isLoading: true, error: null);
    await loadRequested();
  }

  Future<void> goBack() async {
    if (!ref.mounted || state.isRoot) return;
    final lastIndex = state.currentPath.lastIndexOf('/');
    final parentPath = lastIndex <= 0
        ? kFolderShelfRootPath
        : state.currentPath.substring(0, lastIndex);
    state = state.copyWith(
      currentPath: parentPath,
      isLoading: true,
      error: null,
    );
    await loadRequested();
  }

  Future<void> goHome() async {
    if (!ref.mounted || state.isRoot) return;
    state = state.copyWith(
      currentPath: kFolderShelfRootPath,
      isLoading: true,
      error: null,
    );
    await loadRequested();
  }

  Future<void> toggleSort() async {
    if (!ref.mounted) return;
    state = state.copyWith(sortAscending: !state.sortAscending, error: null);
    await loadRequested();
  }

  Future<void> createFolder(String name) async {
    if (!ref.mounted || _isHistoryMode) return;
    if (state.error != null) state = state.copyWith(error: null);
    try {
      final path = state.currentPath;
      final folder = await ComicFolderService.createFolder(
        path,
        name,
        _folderType,
      );
      if (!ref.mounted || state.currentPath != path) return;
      if (!state.hideFolders &&
          (state.search?.keyword.trim().isEmpty ?? true)) {
        state = state.copyWith(folders: _withFolder(state.folders, folder));
      }
    } catch (e) {
      logger.e(e);
      if (!ref.mounted) return;
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> deleteFolder(String path) async {
    if (!ref.mounted || _isHistoryMode) return;
    try {
      await ComicFolderService.deleteFolder(path, _folderType);
      await ComicLinkService.removeLinksInFolderTree(path, _folderType);
      if (!ref.mounted) return;
      await loadRequested();
    } catch (e) {
      logger.e(e);
      if (!ref.mounted) return;
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> renameFolder(String path, String newName) async {
    if (!ref.mounted || _isHistoryMode) return;
    try {
      await ComicFolderService.renameFolder(path, newName, _folderType);
      if (!ref.mounted) return;
      await loadRequested();
    } catch (e) {
      logger.e(e);
      if (!ref.mounted) return;
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> reorderFolders(List<String> orderedSyncIds) async {
    if (!ref.mounted || _isHistoryMode) return;
    if (state.error != null) state = state.copyWith(error: null);
    try {
      final path = state.currentPath;
      final reordered = await ComicFolderService.reorderChildFolders(
        path,
        orderedSyncIds,
        _folderType,
        sortAscending: state.sortAscending,
      );
      if (!ref.mounted || state.currentPath != path) return;
      if (!state.hideFolders &&
          (state.search?.keyword.trim().isEmpty ?? true)) {
        state = state.copyWith(folders: reordered, error: null);
      }
    } catch (e) {
      logger.e(e);
      if (!ref.mounted) return;
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> resetFolderOrder() async {
    if (!ref.mounted || _isHistoryMode) return;
    if (state.error != null) state = state.copyWith(error: null);
    try {
      final path = state.currentPath;
      final reordered = await ComicFolderService.resetChildFolderOrder(
        path,
        _folderType,
        sortAscending: state.sortAscending,
      );
      if (!ref.mounted || state.currentPath != path) return;
      if (!state.hideFolders &&
          (state.search?.keyword.trim().isEmpty ?? true)) {
        state = state.copyWith(folders: reordered, error: null);
      }
    } catch (e) {
      logger.e(e);
      if (!ref.mounted) return;
      state = state.copyWith(error: e.toString());
    }
  }

  void enterSelectionMode() {
    if (!ref.mounted) return;
    state = state.copyWith(selectionMode: true, error: null);
  }

  void exitSelectionMode() {
    if (!ref.mounted) return;
    state = state.copyWith(
      selectionMode: false,
      selectedFolderPaths: const <String>{},
      selectedComicKeys: const <String>{},
      error: null,
    );
  }

  void toggleFolderSelection(String path) {
    if (!ref.mounted || _isHistoryMode) return;
    final selected = Set<String>.from(state.selectedFolderPaths);
    if (!selected.add(path)) {
      selected.remove(path);
    }
    state = state.copyWith(
      selectionMode: true,
      selectedFolderPaths: selected,
      error: null,
    );
  }

  void toggleComicSelection(String comicUniqueKey) {
    if (!ref.mounted) return;
    final selected = Set<String>.from(state.selectedComicKeys);
    if (!selected.add(comicUniqueKey)) {
      selected.remove(comicUniqueKey);
    }
    state = state.copyWith(
      selectionMode: true,
      selectedComicKeys: selected,
      error: null,
    );
  }

  void selectRange(Set<String> folders, Set<String> comics) {
    if (!ref.mounted) return;
    state = state.copyWith(
      selectionMode: true,
      selectedFolderPaths: folders,
      selectedComicKeys: comics,
      error: null,
    );
  }

  Future<void> selectAll() async {
    if (!ref.mounted) return;
    final allComics = state.comics
        .map((c) => '${c.from.trim()}:${c.id}')
        .toSet();
    final allFolders = _isHistoryMode || state.hideFolders
        ? <String>{}
        : await _folderPathsOfType(_folderType);
    if (!ref.mounted) return;
    state = state.copyWith(
      selectionMode: true,
      selectedFolderPaths: allFolders,
      selectedComicKeys: allComics,
      error: null,
    );
  }

  Future<Set<String>> _folderPathsOfType(ComicFolderType type) async {
    final all = await ComicFolderService.listAllFolders(type);
    final syncIdMap = {for (final folder in all) folder.syncId: folder};
    return state.folders
        .map((f) => ComicFolderService.folderPath(f, syncIdMap: syncIdMap))
        .toSet();
  }

  Future<void> dissolveFolders(Set<String> paths) async {
    if (!ref.mounted || _isHistoryMode || _isDissolving) return;
    _isDissolving = true;
    if (state.error != null) state = state.copyWith(error: null);
    try {
      await ComicLinkService.dissolveFolders(paths, _folderType);
      if (!ref.mounted) return;
      await _exitSelectionAndRefresh();
    } catch (e) {
      logger.e(e);
      if (!ref.mounted) return;
      state = state.copyWith(error: e.toString());
    } finally {
      _isDissolving = false;
    }
  }

  Future<void> moveSelected(
    Set<String> targetPaths, {
    Set<String>? sourceFolderPaths,
    Set<String>? sourceComicKeys,
    String? createFolderName,
  }) async {
    if (!ref.mounted || _isHistoryMode) return;
    if (state.error != null) state = state.copyWith(error: null);
    try {
      final source = state;
      final comics = sourceComicKeys ?? source.selectedComicKeys;
      final name = createFolderName;
      ComicFolder? folder;
      var effectiveTargets = targetPaths;
      if (name != null) {
        folder = await ComicFolderService.createFolder(
          source.currentPath,
          name,
          _folderType,
        );
        effectiveTargets = {'${source.currentPath}/${folder.name}'};
      }
      final effectiveFolders = sourceFolderPaths ?? source.selectedFolderPaths;
      if (effectiveFolders.isNotEmpty && effectiveTargets.length > 1) {
        throw StateError(t.bookshelf.moveFoldersOnlyOneTarget);
      }
      final flat =
          !source.hideFolderComics &&
          (source.hideFolders ||
              (source.search?.keyword.trim().isNotEmpty ?? false));
      for (final targetPath in effectiveTargets) {
        if (effectiveFolders.isNotEmpty) {
          await ComicFolderService.batchMoveFolders(
            effectiveFolders,
            targetPath,
            _folderType,
          );
        }
        if (flat) {
          await ComicLinkService.batchMoveComicsFromAll(
            comics,
            targetPath,
            _folderType,
          );
        } else {
          await ComicLinkService.batchMoveComics(
            comics,
            source.currentPath.isEmpty ? null : source.currentPath,
            targetPath,
            _folderType,
          );
        }
      }
      if (!ref.mounted || state.currentPath != source.currentPath) return;
      if (flat) {
        await _exitSelectionAndRefresh();
        return;
      }
      final cards = folder == null
          ? await _readFolderCards(effectiveTargets)
          : null;
      if (!ref.mounted || state.currentPath != source.currentPath) return;
      _projectMove(effectiveFolders, comics, folder, cards: cards);
      if (state.comics.isEmpty && state.hasMore) {
        unawaited(loadMoreRequested());
      }
    } catch (e) {
      logger.e(e);
      if (!ref.mounted) return;
      state = state.copyWith(error: e.toString());
      await _exitSelectionAndRefresh();
    }
  }

  List<ComicFolder> _withFolder(
    Iterable<ComicFolder> folders,
    ComicFolder folder,
  ) {
    final next = <ComicFolder>[...folders, folder]
      ..sort(
        (a, b) => ComicFolderService.compareFolders(
          a,
          b,
          ascending: state.sortAscending,
        ),
      );
    return next;
  }

  void _projectMove(
    Set<String> paths,
    Set<String> keys,
    ComicFolder? created, {
    ShelfLoadResult? cards,
  }) {
    final counts = {...(cards?.folderComicCounts ?? state.folderComicCounts)};
    final covers = {...(cards?.folderCovers ?? state.folderCovers)};
    var count = keys.length;
    for (final path in paths) {
      count += counts.remove(path) ?? 0;
      covers.remove(path);
    }
    final folders = state.folders.where(
      (f) => !paths.contains('${state.currentPath}/${f.name}'),
    );
    final comics = <ComicSimplifyEntryInfo>[];
    ComicSimplifyEntryInfo? preview;
    for (final comic in state.comics) {
      if (keys.contains(comicFavoriteKey(comic.from, comic.id))) {
        preview ??= comic;
      } else {
        comics.add(comic);
      }
    }
    if (created != null) {
      final path = '${state.currentPath}/${created.name}';
      if (count > 0) counts[path] = count;
      if (preview != null) covers[path] = preview;
    }
    final removed = state.comics.length - comics.length;
    state = state.copyWith(
      selectionMode: false,
      selectedFolderPaths: const {},
      selectedComicKeys: const {},
      folders: created == null
          ? folders.toList()
          : _withFolder(folders, created),
      folderComicCounts: counts,
      folderCovers: covers,
      comics: comics,
      comicSearchTexts: {...state.comicSearchTexts}
        ..removeWhere((key, _) => keys.contains(key)),
      nextOffset: state.nextOffset >= removed ? state.nextOffset - removed : 0,
    );
  }

  Future<ShelfLoadResult?> _readFolderCards(Set<String> targets) async {
    final path = state.currentPath;
    if (!targets.any((target) => target.startsWith('$path/'))) return null;
    final task = ShelfLoadTask(
      mode: state.mode.name,
      currentPath: path,
      keyword: '',
      sort: state.search?.sort ?? 'dd',
      sources: state.search?.sources ?? const [],
      foldersOnly: true,
    );
    return database.runInIsolateWithDb((db) => loadShelfInIsolate(db, task));
  }

  Future<void> copySelected(Set<String> targetPaths) async {
    if (!ref.mounted || _isHistoryMode) return;
    if (state.error != null) state = state.copyWith(error: null);
    try {
      final source = state;
      for (final targetPath in targetPaths) {
        await ComicFolderService.batchCopyFolders(
          source.selectedFolderPaths,
          targetPath,
          _folderType,
        );
        await ComicLinkService.batchCopyComics(
          source.selectedComicKeys,
          targetPath,
          _folderType,
        );
      }
      if (!ref.mounted) return;
      if (!state.hideFolderComics &&
          (state.hideFolders || (state.search?.keyword.isNotEmpty ?? false))) {
        await _exitSelectionAndRefresh();
      } else {
        final cards = await _readFolderCards(targetPaths);
        if (!ref.mounted || state.currentPath != source.currentPath) return;
        state = state.copyWith(
          selectionMode: false,
          selectedFolderPaths: const {},
          selectedComicKeys: const {},
          folderCovers: cards?.folderCovers ?? state.folderCovers,
          folderComicCounts:
              cards?.folderComicCounts ?? state.folderComicCounts,
        );
      }
    } catch (e) {
      logger.e(e);
      if (!ref.mounted) return;
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> deleteSelected() async {
    if (!ref.mounted) return;
    try {
      if (_isHistoryMode) {
        await database.histories.markDeletedByKeys(state.selectedComicKeys);
        if (!ref.mounted) return;
        await _exitSelectionAndRefresh();
        return;
      }
      await ComicFolderService.batchDeleteFolders(
        state.selectedFolderPaths,
        _folderType,
      );
      for (final folderPath in state.selectedFolderPaths) {
        await ComicLinkService.removeLinksInFolderTree(folderPath, _folderType);
      }
      if (state.hideFolders && !state.hideFolderComics) {
        for (final comicUniqueKey in state.selectedComicKeys) {
          await ComicLinkService.removeComicFromAll(
            comicUniqueKey,
            _folderType,
          );
        }
      } else {
        await ComicLinkService.batchRemoveComics(
          state.selectedComicKeys,
          state.currentPath.isEmpty ? null : state.currentPath,
          _folderType,
        );
      }
      if (!ref.mounted) return;
      await _exitSelectionAndRefresh();
    } catch (e) {
      logger.e(e);
      if (!ref.mounted) return;
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> _exitSelectionAndRefresh() async {
    exitSelectionMode();
    await loadRequested();
  }
}

/// 单个文件夹条目的选择状态（细粒度订阅，避免勾选时整网格重建）。
@riverpod
({bool selectionMode, bool selected}) folderShelfFolderSelection(
  Ref ref,
  ShelfPageMode mode,
  String folderPath,
) {
  return ref.watch(
    folderShelfProvider(mode).select(
      (s) => (
        selectionMode: s.selectionMode,
        selected: s.selectedFolderPaths.contains(folderPath),
      ),
    ),
  );
}

/// 单个漫画条目的选择状态（细粒度订阅，避免勾选时整网格重建）。
@riverpod
({bool selectionMode, bool selected}) folderShelfComicSelection(
  Ref ref,
  ShelfPageMode mode,
  String comicKey,
) {
  return ref.watch(
    folderShelfProvider(mode).select(
      (s) => (
        selectionMode: s.selectionMode,
        selected: s.selectedComicKeys.contains(comicKey),
      ),
    ),
  );
}
