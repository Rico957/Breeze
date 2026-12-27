import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zephyr/config/global/global_setting.dart';
import 'package:zephyr/page/comic_info/json/normal/normal_comic_all_info.dart';
import 'package:zephyr/page/comic_info/method/get_plugin_detail.dart';
import 'package:zephyr/page/comic_read/domain/reader_chapter_catalog.dart';
import 'package:zephyr/page/comic_read/domain/reader_slot_mapper.dart';
import 'package:zephyr/page/comic_read/json/common_ep_info_json/common_ep_info_json.dart';
import 'package:zephyr/page/comic_read/model/normal_comic_ep_info.dart';
import 'package:zephyr/page/comic_read/model/seamless_transition_state.dart';
import 'package:zephyr/page/comic_read/provider/reader_providers.dart';
import 'package:zephyr/page/comic_read/widgets/image/image_display.dart';
import 'package:zephyr/page/comic_read/widgets/layout/read_layout.dart';
import 'package:zephyr/provider/comic_read_preference_provider.dart';
import 'package:zephyr/provider/global_setting_provider.dart';
import 'package:zephyr/type/enum.dart';

import '../support/global_setting_test_helper.dart';

final Uint8List _onePixelPng = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk'
  'YPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==',
);

Doc _doc(int index) => Doc(
  originalName: 'p$index.jpg',
  path: '/p$index.jpg',
  fileServer: 'https://example.com',
  id: 'id_$index',
);

NormalComicEpInfo _epInfo(String id, int pageCount) => NormalComicEpInfo(
  length: pageCount,
  epId: id,
  epName: id,
  epPages: pageCount.toString(),
  docs: List<Doc>.generate(pageCount, _doc),
);

PluginComicDetailSource _buildComicInfo(int chapterCount) {
  return PluginComicDetailSource(
    from: 'test',
    normalInfo: NormalComicAllInfo(
      comicInfo: const ComicInfo(
        id: 'c1',
        title: '测试漫画',
        titleMeta: [],
        description: '',
        cover: ComicImage(id: 'cover', url: 'url', name: 'cover'),
        metadata: [],
      ),
      eps: List.generate(
        chapterCount,
        (i) => Ep(id: 'ep${i + 1}', name: '第 ${i + 1} 话', order: i + 1),
      ),
      recommend: const [],
    ),
    raw: const <String, dynamic>{},
  );
}

void main() {
  group('ReaderChapterCatalog', () {
    test('提供 O(1) 章节查询、相邻章与排序能力', () {
      final catalog = ReaderChapterCatalog.fromComicInfo(
        _buildComicInfo(3),
        'test',
      );
      expect(catalog.isSeamlessEnabled, isTrue);
      expect(catalog.length, 3);
      expect(catalog.indexByOrder(2), 1);
      expect(catalog.previousOrderOf(1), isNull);
      expect(catalog.previousOrderOf(2), 1);
      expect(catalog.nextOrderOf(2), 3);
      expect(catalog.nextOrderOf(3), isNull);
      expect(
        catalog.shouldPrependOrder(targetOrder: 1, firstLoadedOrder: 2),
        isTrue,
      );
      expect(
        catalog.shouldPrependOrder(targetOrder: 3, firstLoadedOrder: 2),
        isFalse,
      );
      expect(catalog.compareOrders(1, 3), lessThan(0));
    });
  });

  group('Riverpod 3 代码生成依赖图与细粒度隔离', () {
    test('修改无关全局设置不会触发 effectiveReadSettingProvider 重算', () async {
      final globalStore = resetGlobalSettingForTest();
      final container = ProviderContainer();
      addTearDown(container.dispose);

      var readSettingNotifyCount = 0;
      container.listen<ReadSettingState>(effectiveReadSettingProvider, (_, _) {
        readSettingNotifyCount++;
      });

      // 修改书架/同步/主题等非阅读设置
      globalStore.updateState(
        (current) => current.copyWith(
          leftHandModeEnabled: !current.leftHandModeEnabled,
          bookshelfSetting: current.bookshelfSetting.copyWith(
            reverseChapters: !current.bookshelfSetting.reverseChapters,
          ),
        ),
      );
      await Future<void>.delayed(Duration.zero);
      expect(readSettingNotifyCount, 0);

      // 仅修改 readMode 时，readMode 监听器触发一次；改自动阅读间隔不触发 readMode 监听
      var readModeNotifyCount = 0;
      container.listen<int>(
        effectiveReadSettingProvider.select((s) => s.readMode),
        (_, _) => readModeNotifyCount++,
      );
      globalStore.updateReadSetting(
        (s) => s.copyWith(autoScrollColumnIntervalMs: 1234),
      );
      await Future<void>.delayed(Duration.zero);
      expect(readSettingNotifyCount, 1);
      expect(readModeNotifyCount, 0);

      globalStore.updateReadSetting((s) => s.copyWith(readMode: 1));
      await Future<void>.delayed(Duration.zero);
      expect(readModeNotifyCount, 1);
    });

    test('readerSlotImageSizeProvider family 只通知发生变化的单个 cacheIndex', () async {
      final container = ProviderContainer(
        overrides: [
          readerImageSizeProvider.overrideWith(
            () => ReaderImageSize.withInitial(
              defaultWidth: 400,
              count: 10,
              sourceTag: 'test',
              pageKeys: List.generate(10, (i) => 'p_$i'),
              chapterOrder: 1,
              persistedCache: const {},
            ),
          ),
        ],
      );
      addTearDown(container.dispose);

      var slot0Notify = 0;
      var slot5Notify = 0;
      container.listen<Size>(
        readerSlotImageSizeProvider(0),
        (_, _) => slot0Notify++,
      );
      container.listen<Size>(
        readerSlotImageSizeProvider(5),
        (_, _) => slot5Notify++,
      );

      container
          .read(readerImageSizeProvider.notifier)
          .updateSize(5, const Size(400, 900));
      await Future<void>.delayed(Duration.zero);

      expect(slot5Notify, 1);
      expect(slot0Notify, 0);
    });

    test(
      'readerSlotLayoutProvider 与 readerTotalSlotsProvider 派生缓存隔离',
      () async {
        resetGlobalSettingForTest();
        final config = ReaderSessionConfig(
          comicId: 'c1',
          initialOrder: 2,
          epsNumber: 3,
          from: 'test',
          type: ComicEntryType.normal,
          comicInfo: _buildComicInfo(3),
        );
        final container = ProviderContainer(
          overrides: [
            ...buildReaderScopeOverrides(config),
            readerInitialChapterProvider.overrideWithValue(
              AsyncData(
                LoadedInitialChapter(
                  epInfo: _epInfo('ep2', 4),
                  chapterOrder: 2,
                  pageKeys: const ['p0', 'p1', 'p2', 'p3'],
                  persistedSizes: const {},
                ),
              ),
            ),
          ],
        );
        addTearDown(container.dispose);

        // 无需手动 bootstrap：Provider 依赖图已自动初始化 seamless 与 totalSlots
        // 第 2 话 4 页 + 首尾 2 张衔接卡 = 6 槽
        expect(container.read(readerTotalSlotsProvider), 6);

        var layoutRebuilds = 0;
        container.listen<ReaderSlotLayout>(
          readerSlotLayoutProvider,
          (_, _) => layoutRebuilds++,
        );

        // 仅更新当前槽位所属章节，不改章节列表/过渡卡/双页设置 -> 布局快照不重算
        container
            .read(readerSeamlessProvider.notifier)
            .applyCurrentChapterByGlobalSlot(2, const ReadSettingState());
        await Future<void>.delayed(Duration.zero);
        expect(layoutRebuilds, 0);

        // 切换双页模式 -> 布局快照重算一次，总槽位数自动派生为 4（prevCard + 2双页 + nextCard）
        GlobalSettingStore.instance.updateReadSetting(
          (s) => s.copyWith(doublePageMode: true),
        );
        await Future<void>.delayed(Duration.zero);
        expect(layoutRebuilds, 1);
        expect(container.read(readerTotalSlotsProvider), 4);
      },
    );

    testWidgets('正常滚动翻页与开关菜单时，未放大的 ImageDisplay 不发生额外重建', (tester) async {
      final tempDir = Directory.systemTemp.createTempSync('reader_perf_');
      addTearDown(() {
        try {
          tempDir.deleteSync(recursive: true);
        } on FileSystemException {
          // 忽略文件句柄尚未释放
        }
      });
      final imageFile = File('${tempDir.path}/p.png')
        ..writeAsBytesSync(_onePixelPng);

      final globalStore = resetGlobalSettingForTest();
      final container = ProviderContainer(
        overrides: [
          readerTotalSlotsProvider.overrideWithValue(10),
          readerProgressProvider.overrideWith(
            () => ReaderProgress(const ReaderProgressState(currentSlot: 0)),
          ),
          readerImageSizeProvider.overrideWith(
            () => ReaderImageSize.withInitial(
              defaultWidth: 360,
              count: 10,
              sourceTag: 'test',
              pageKeys: List.generate(10, (i) => 'p_$i'),
              chapterOrder: 0,
              persistedCache: const {},
            ),
          ),
        ],
      );
      addTearDown(container.dispose);

      var outerBuilds = 0;
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            home: Scaffold(
              body: Builder(
                builder: (context) {
                  outerBuilds++;
                  return SizedBox(
                    width: 360,
                    child: ImageDisplay(
                      imagePath: imageFile.path,
                      isColumn: true,
                      pageSlotIndex: 2,
                      sizeCacheIndex: 2,
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(outerBuilds, 1);

      final imageElement = tester.element(find.byType(ImageDisplay));
      var imageBuildCount = 0;
      final originalOnBuild = debugOnRebuildDirtyWidget;
      debugOnRebuildDirtyWidget = (element, builtOnce) {
        if (identical(element, imageElement)) {
          imageBuildCount++;
        }
        originalOnBuild?.call(element, builtOnce);
      };
      addTearDown(() => debugOnRebuildDirtyWidget = originalOnBuild);

      // 连续滚动经过多个槽位 + 开关菜单 + 切全屏 + 修改无关阅读设置：ImageDisplay 重建次数必须为 0
      final progress = container.read(readerProgressProvider.notifier);
      progress.updateCurrentSlot(1);
      await tester.pump();
      progress.updateCurrentSlot(2);
      await tester.pump();
      progress.updateCurrentSlot(5);
      await tester.pump();
      container.read(readerMenuVisibleProvider.notifier).setVisible(false);
      container
          .read(readerDesktopFullscreenProvider.notifier)
          .setFullscreen(true);
      container.read(readerAutoReadPausedProvider.notifier).setPaused(true);
      await tester.pump();
      globalStore.updateReadSetting(
        (s) => s.copyWith(
          autoScroll: true,
          pageInfoOpacityPercent: 60,
          volumeKeyPageTurn: true,
        ),
      );
      await tester.pump();

      expect(imageBuildCount, 0);

      // 真正改了背景色模式时，才触发一次重建
      globalStore.updateReadSetting(
        (s) => s.copyWith(readerBackgroundMode: ReaderBackgroundMode.grey),
      );
      await tester.pump();
      expect(imageBuildCount, 1);
    });
  });

  group('ReaderSlotMapper.resolveImageEntriesForPrefetch', () {
    test('双页模式跳过过渡卡片并按实际显示顺序取后 N 张图', () {
      final catalog = ReaderChapterCatalog.fromComicInfo(
        _buildComicInfo(2),
        'test',
      );
      final layout = ReaderSlotMapper.buildLayout(
        catalog: catalog,
        initialOrder: 1,
        loadedChapters: [
          SeamlessChapter(order: 1, epInfo: _epInfo('ep1', 3)),
          SeamlessChapter(order: 2, epInfo: _epInfo('ep2', 3)),
        ],
        visibleTransitionNextOrders: const {2},
        resolveTransitionStatus: (_) => SeamlessTransitionStatus.ready,
        resolveChapterTitle: (order) => '第 $order 话',
        readSetting: const ReadSettingState(
          readMode: kReadModeColumn,
          doublePageMode: true,
          showChapterTransitionCard: true,
        ),
      );

      // 槽位：0=[ep1:0, ep1:1], 1=[ep1:2], 2=transition(2), 3=[ep2:0, ep2:1], 4=[ep2:2]
      expect(layout.totalSlots, 5);
      expect(layout.isTransitionSlot(2), isTrue);
      final prefetch = layout.resolveImageEntriesForPrefetch(
        globalSlot: 0,
        count: 3,
      );
      expect(prefetch.length, 3);
      expect(prefetch[0].chapterOrder, 1);
      expect(prefetch[0].chapterPageIndex, 2);
      expect(prefetch[1].chapterOrder, 2);
      expect(prefetch[1].chapterPageIndex, 0);
      expect(prefetch[2].chapterOrder, 2);
      expect(prefetch[2].chapterPageIndex, 1);
    });
  });
}
