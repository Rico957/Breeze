import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zephyr/main.dart';
import 'package:zephyr/object_box/model.dart';
import 'package:zephyr/page/bookshelf/models/shelf_page_mode.dart';
import 'package:zephyr/page/bookshelf/provider/folder_shelf_provider.dart';
import 'package:zephyr/page/bookshelf/service/comic_folder_service.dart';
import 'package:zephyr/page/bookshelf/service/comic_link_service.dart';

import '../test_helper.dart';

Future<void> _waitFor(bool Function() condition, String reason) async {
  for (var i = 0; i < 400; i++) {
    if (condition()) return;
    await Future<void>.delayed(const Duration(milliseconds: 20));
  }
  fail('timeout waiting for: $reason');
}

Future<void> _waitDb(Future<bool> Function() condition, String reason) async {
  for (var i = 0; i < 400; i++) {
    if (await condition()) return;
    await Future<void>.delayed(const Duration(milliseconds: 20));
  }
  fail('timeout waiting for: $reason');
}

Future<UnifiedComicFavorite> _seedFavorite(String comicId) async {
  final favorite = createTestFavorite('test:$comicId')..comicId = comicId;
  await database.favorites.put(favorite);
  return favorite;
}

ProviderContainer _createContainer() {
  final container = ProviderContainer();
  addTearDown(container.dispose);
  return container;
}

FolderShelf _listenShelf(
  ProviderContainer container,
  FolderShelfProvider provider,
) {
  final sub = container.listen(provider, (_, _) {});
  addTearDown(sub.close);
  return container.read(provider.notifier);
}

void main() {
  setUpAll(TestDatabaseHelper.setUpTestDatabase);
  tearDownAll(TestDatabaseHelper.tearDownTestDatabase);
  tearDown(TestDatabaseHelper.cleanComicFolderBoxes);

  test('删除文件夹：软删文件夹树、移除链接并刷新列表', () async {
    await _seedFavorite('c1');
    final folder = await ComicFolderService.createFolder(
      '',
      'A',
      ComicFolderType.favorite,
    );
    await ComicLinkService.addComic('test:c1', '/A', ComicFolderType.favorite);

    final container = _createContainer();
    final provider = folderShelfProvider(ShelfPageMode.favorite);
    final notifier = _listenShelf(container, provider);
    await notifier.loadRequested();
    expect(container.read(provider).folders.any((f) => f.name == 'A'), isTrue);
    expect(container.read(provider).folderComicCounts['/A'], 1);

    await notifier.enterFolder('/A');
    expect(container.read(provider).currentPath, '/A');
    expect(container.read(provider).comics.length, 1);

    await notifier.deleteFolder('/A');
    await _waitDb(
      () async =>
          (await database.folders.getById(folder.id))?.deletedAt != null,
      'folder soft deleted',
    );
    final state = container.read(provider);
    expect(state.isLoading, isFalse);
    expect(state.isLoadingMore, isFalse);
    expect(state.comics, isEmpty);
    expect(state.folders, isEmpty);
    expect(state.error, isNull);
    expect(
      await database.links.listActiveByType(ComicFolderType.favorite.name),
      isEmpty,
    );
    expect((await database.favorites.getByKey('test:c1'))!.deleted, isTrue);
  });

  test('删除选中漫画：移除根目录链接并软删收藏本体', () async {
    await _seedFavorite('c1');
    await ComicLinkService.addComic('test:c1', null, ComicFolderType.favorite);

    final container = _createContainer();
    final provider = folderShelfProvider(ShelfPageMode.favorite);
    final notifier = _listenShelf(container, provider);
    await notifier.loadRequested();
    expect(container.read(provider).comics.length, 1);

    notifier.toggleComicSelection('test:c1');
    expect(
      container.read(provider).selectedComicKeys.contains('test:c1'),
      isTrue,
    );

    await notifier.deleteSelected();
    await _waitDb(
      () async => (await database.favorites.getByKey('test:c1'))!.deleted,
      'favorite soft deleted',
    );
    final state = container.read(provider);
    expect(state.selectionMode, isFalse);
    expect(state.isLoading, isFalse);
    expect(state.comics, isEmpty);
    expect(state.error, isNull);
    expect(
      await database.links.listActiveByType(ComicFolderType.favorite.name),
      isEmpty,
    );
  });

  test('平铺模式删除选中漫画：移除所有文件夹里的链接', () async {
    await _seedFavorite('c1');
    final folder = await ComicFolderService.createFolder(
      '',
      'A',
      ComicFolderType.favorite,
    );
    await ComicLinkService.addComic(
      'test:c1',
      '/${folder.name}',
      ComicFolderType.favorite,
    );

    final container = _createContainer();
    final provider = folderShelfProvider(ShelfPageMode.favorite);
    final notifier = _listenShelf(container, provider);
    await notifier.loadRequested(hideFolders: true);
    var state = container.read(provider);
    expect(state.hideFolders, isTrue);
    expect(state.isLoading, isFalse);
    expect(state.comics.length, 1);
    expect(state.folders, isEmpty);
    expect(state.isRoot, isTrue);

    notifier.toggleComicSelection('test:c1');
    await notifier.deleteSelected();
    await _waitDb(
      () async => (await database.favorites.getByKey('test:c1'))!.deleted,
      'favorite soft deleted',
    );
    state = container.read(provider);
    expect(state.selectionMode, isFalse);
    expect(state.isLoading, isFalse);
    expect(state.comics, isEmpty);
    expect(state.error, isNull);
    expect(
      await database.links.listActiveByType(ComicFolderType.favorite.name),
      isEmpty,
    );
  });

  test('删除选中历史：软删历史本体并从列表消失', () async {
    final history = createTestHistory('test:h1')..comicId = 'h1';
    await database.histories.put(history);

    final container = _createContainer();
    final provider = folderShelfProvider(ShelfPageMode.history);
    final notifier = _listenShelf(container, provider);
    await notifier.loadRequested();
    expect(container.read(provider).comics.length, 1);

    notifier.toggleComicSelection('test:h1');
    await notifier.deleteSelected();
    await _waitDb(
      () async => (await database.histories.getByKey('test:h1'))!.deleted,
      'history soft deleted',
    );
    final state = container.read(provider);
    expect(state.selectionMode, isFalse);
    expect(state.isLoading, isFalse);
    expect(state.comics, isEmpty);
    expect(state.error, isNull);
  });

  for (final copy in [false, true]) {
    test('${copy ? '复制' : '移动'}后一次更新目标计数、根目录和分页位置', () async {
      const type = ComicFolderType.favorite;
      await _seedFavorite('c1');
      await ComicLinkService.addComic('test:c1', null, type);
      await ComicFolderService.createFolder('', 'A', type);
      final container = _createContainer();
      final provider = folderShelfProvider(ShelfPageMode.favorite);
      final notifier = _listenShelf(container, provider);
      await notifier.loadRequested();
      final initial = container.read(provider);
      expect(initial.comics.length, 1);
      notifier.toggleComicSelection('test:c1');
      expect(container.read(provider).selectionMode, isTrue);

      final emissions = <FolderShelfState>[];
      final sub = container.listen(provider, (_, next) => emissions.add(next));
      addTearDown(sub.close);
      if (copy) {
        await notifier.copySelected({'/A'});
      } else {
        await notifier.moveSelected({'/A'});
      }
      final state = emissions.first;
      expect(state.error, isNull);
      expect(state.isLoading, isFalse);
      expect(state.selectionMode, isFalse);
      expect(state.folderComicCounts['/A'], 1);
      expect(state.nextOffset, copy ? initial.nextOffset : 0);
      expect(state.comics, copy ? initial.comics : isEmpty);
      final root = await ComicLinkService.listLinks('', type);
      expect(root, hasLength(copy ? 1 : 0));
      expect(await ComicLinkService.listLinks('/A', type), hasLength(1));

      await notifier.enterFolder('/A');
      await _waitFor(
        () =>
            !container.read(provider).isLoading &&
            container.read(provider).currentPath == '/A',
        'entered /A',
      );
      expect(container.read(provider).comics.single.id, 'c1');
    });
  }
}
