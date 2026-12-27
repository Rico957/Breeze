import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zephyr/main.dart';
import 'package:zephyr/object_box/model.dart';
import 'package:zephyr/page/bookshelf/models/shelf_page_mode.dart';
import 'package:zephyr/page/bookshelf/provider/folder_shelf_provider.dart';
import 'package:zephyr/page/bookshelf/view/bookshelf_page.dart';
import 'package:zephyr/page/bookshelf/widgets/folder_shelf_page.dart';
import 'package:zephyr/ui/ui.dart';
import 'package:zephyr/util/event/event.dart';

import '../support/global_setting_test_helper.dart';
import '../test_helper.dart';

void main() {
  setUpAll(TestDatabaseHelper.setUpTestDatabase);
  tearDownAll(TestDatabaseHelper.tearDownTestDatabase);

  setUp(() async {
    await TestDatabaseHelper.cleanComicFolderBoxes();
  });

  testWidgets('云同步写入数据后，空书架补加载一次', (tester) async {
    resetGlobalSettingForTest();
    final container = await _pumpFavoriteShelf(tester);
    FolderShelfState readState() =>
        container.read(folderShelfProvider(ShelfPageMode.favorite));
    await _waitForShelf(tester, readState, (state) => state.comics.isEmpty);
    expect(readState().comics, isEmpty);

    final favorite = createTestFavorite('test:sync');
    await _putFavorite(tester, favorite);

    await tester.pump(const Duration(milliseconds: 300));
    expect(readState().comics, isEmpty);

    eventBus.fire(const NoticeComicDataChanged());
    await _waitForShelf(tester, readState, (state) => state.comics.isNotEmpty);
    expect(readState().comics.single.id, favorite.comicId);
    expect(find.text(favorite.title), findsWidgets);
  });

  testWidgets('云同步不会重载已有内容的书架，保留滚动与分页进度', (tester) async {
    resetGlobalSettingForTest();
    await _putFavorite(tester, createTestFavorite('test:existing'));

    final container = await _pumpFavoriteShelf(tester);
    FolderShelfState readState() =>
        container.read(folderShelfProvider(ShelfPageMode.favorite));
    await _waitForShelf(tester, readState, (state) => state.comics.length == 1);
    expect(readState().comics.single.id, 'test:existing');

    await _putFavorite(tester, createTestFavorite('test:new'));
    eventBus.fire(const NoticeComicDataChanged());
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 300)),
    );
    await tester.pump();

    expect(readState().comics, hasLength(1));
    expect(readState().comics.single.id, 'test:existing');
    expect(find.text('Test Comic test:new'), findsNothing);
  });
}

Future<ProviderContainer> _pumpFavoriteShelf(WidgetTester tester) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(390, 844);
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    ProviderScope(
      child: MaterialApp(
        theme: CalmTheme.build(brightness: Brightness.light),
        home: const BookshelfPage(),
      ),
    ),
  );

  final page = find.byWidgetPredicate(
    (widget) =>
        widget is FolderShelfPage && widget.mode == ShelfPageMode.favorite,
  );
  return ProviderScope.containerOf(tester.element(page), listen: false);
}

Future<void> _waitForShelf(
  WidgetTester tester,
  FolderShelfState Function() readState,
  bool Function(FolderShelfState state) predicate,
) async {
  for (var attempt = 0; attempt < 150; attempt++) {
    final state = readState();
    if (!state.isLoading && predicate(state)) return;
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump();
  }
  fail('书架未在预期时间内加载：${readState().error}');
}

Future<void> _putFavorite(WidgetTester tester, UnifiedComicFavorite favorite) {
  return tester.runAsync(() async {
    await database.favorites.put(favorite);
    await database.links.put(
      ComicLink(
        uniqueKey: '${favorite.uniqueKey}||favorite',
        comicUniqueKey: favorite.uniqueKey,
        folderSyncId: null,
        typeData: 'favorite',
        versionVector: const <String, int>{'device_local': 1},
        createdAt: favorite.createdAt.millisecondsSinceEpoch,
        updatedAt: favorite.updatedAt.millisecondsSinceEpoch,
      ),
    );
  });
}
