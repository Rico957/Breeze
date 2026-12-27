import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scrollview_observer/scrollview_observer.dart';
import 'package:zephyr/config/global/global_setting.dart';
import 'package:zephyr/i18n/strings.g.dart';
import 'package:zephyr/page/comic_info/json/normal/normal_comic_all_info.dart';
import 'package:zephyr/page/comic_info/method/get_plugin_detail.dart';
import 'package:zephyr/page/comic_read/controller/reader_column_scroll_handle.dart';
import 'package:zephyr/page/comic_read/domain/reader_chapter_catalog.dart';
import 'package:zephyr/page/comic_read/domain/reader_slot_mapper.dart';
import 'package:zephyr/page/comic_read/json/common_ep_info_json/common_ep_info_json.dart';
import 'package:zephyr/page/comic_read/model/normal_comic_ep_info.dart';
import 'package:zephyr/page/comic_read/model/seamless_chapter.dart';
import 'package:zephyr/page/comic_read/model/seamless_transition_state.dart';
import 'package:zephyr/page/comic_read/widgets/layout/read_layout.dart';
import 'package:zephyr/page/comic_read/widgets/modes/read_mode_utils.dart';
import 'package:zephyr/page/comic_read/widgets/navigation/vertical_pull_navigator.dart';

import '../support/global_setting_test_helper.dart';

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
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await LocaleSettings.setLocale(AppLocale.zhCn);
  });

  setUp(() {
    resetGlobalSettingForTest();
  });

  group('ReaderSlotLayout 双向中心锚点与偏移估算', () {
    test('向上前置章节时 columnCenterSlot 始终锚定在初始章节首槽，正负偏移保持稳定', () {
      final catalog = ReaderChapterCatalog.fromComicInfo(
        _buildComicInfo(6),
        'test',
      );
      const setting = ReadSettingState(
        readMode: kReadModeColumn,
        showChapterTransitionCard: true,
      );

      // 初始仅加载第 5 话（4 页 + 首尾衔接卡）
      final initialLayout = ReaderSlotMapper.buildLayout(
        catalog: catalog,
        initialOrder: 5,
        loadedChapters: [SeamlessChapter(order: 5, epInfo: _epInfo('ep5', 4))],
        visibleTransitionNextOrders: const {5, 6},
        resolveTransitionStatus: (_) => SeamlessTransitionStatus.hidden,
        resolveChapterTitle: (order) => '第 $order 话',
        readSetting: setting,
      );

      // [0: T(4->5), 1: Ch5_0, 2: Ch5_1, 3: Ch5_2, 4: Ch5_3, 5: T(5->6)]
      expect(initialLayout.columnCenterSlot, 1);

      Size fixedSize(int _) => const Size(400, 500);
      expect(
        initialLayout.estimateColumnOffsetForSlot(
          targetGlobalSlot: 1,
          contentWidth: 400,
          getSizeValue: fixedSize,
          defaultHeight: 500,
          topOffset: 20,
        ),
        0.0,
      );
      expect(
        initialLayout.estimateColumnOffsetForSlot(
          targetGlobalSlot: 0,
          contentWidth: 400,
          getSizeValue: fixedSize,
          defaultHeight: 500,
          topOffset: 20,
        ),
        -240.0, // -(220 + 20)
      );
      expect(
        initialLayout.estimateColumnOffsetForSlot(
          targetGlobalSlot: 2,
          contentWidth: 400,
          getSizeValue: fixedSize,
          defaultHeight: 500,
          topOffset: 20,
        ),
        480.0, // 500 - 20
      );

      // 前置第 4 话（5 页 + 衔接卡 = 6 个新槽位）
      final prependedLayout = ReaderSlotMapper.buildLayout(
        catalog: catalog,
        initialOrder: 5,
        loadedChapters: [
          SeamlessChapter(order: 4, epInfo: _epInfo('ep4', 5)),
          SeamlessChapter(order: 5, epInfo: _epInfo('ep5', 4)),
        ],
        visibleTransitionNextOrders: const {4, 5, 6},
        resolveTransitionStatus: (_) => SeamlessTransitionStatus.ready,
        resolveChapterTitle: (order) => '第 $order 话',
        readSetting: setting,
      );

      // [0: T(3->4), 1..5: Ch4_0..4, 6: T(4->5), 7..10: Ch5_0..3, 11: T(5->6)]
      expect(prependedLayout.columnCenterSlot, 7);
      // 初始章首槽仍在 0.0
      expect(
        prependedLayout.estimateColumnOffsetForSlot(
          targetGlobalSlot: 7,
          contentWidth: 400,
          getSizeValue: fixedSize,
          defaultHeight: 500,
          topOffset: 20,
        ),
        0.0,
      );
      // T(4->5) 仍在 -240.0
      expect(
        prependedLayout.estimateColumnOffsetForSlot(
          targetGlobalSlot: 6,
          contentWidth: 400,
          getSizeValue: fixedSize,
          defaultHeight: 500,
          topOffset: 20,
        ),
        -240.0,
      );
      // Ch4 最后一页（槽位 5）在 -(500 + 220) - 20 = -740.0
      expect(
        prependedLayout.estimateColumnOffsetForSlot(
          targetGlobalSlot: 5,
          contentWidth: 400,
          getSizeValue: fixedSize,
          defaultHeight: 500,
          topOffset: 20,
        ),
        -740.0,
      );
    });
  });

  group('双向条漫向上前置上一话与高度变化无跳动', () {
    testWidgets('下拉加载上一话后视口不跳到上一话顶部，当前阅读内容屏幕坐标零位移', (tester) async {
      final scrollController = ScrollController();
      final columnScrollHandle = ReaderColumnScrollHandle(
        scrollController: scrollController,
      );
      final centerKey = GlobalKey();
      final reverseSliverKey = GlobalKey();
      final forwardSliverKey = GlobalKey();
      final binding = ReaderColumnSliverBinding(
        getReverseSliverContext: () => reverseSliverKey.currentContext,
        getForwardSliverContext: () => forwardSliverKey.currentContext,
      );
      columnScrollHandle.attach(binding);
      addTearDown(() {
        columnScrollHandle.detach(binding);
        scrollController.dispose();
      });

      final catalog = ReaderChapterCatalog.fromComicInfo(
        _buildComicInfo(6),
        'test',
      );
      const setting = ReadSettingState(
        readMode: kReadModeColumn,
        showChapterTransitionCard: true,
      );

      var chapters = <SeamlessChapter>[
        SeamlessChapter(order: 5, epInfo: _epInfo('ep5', 5)),
      ];
      var visibleTransitions = <int>{5, 6};
      final heights = <String, double>{};
      late StateSetter setOuterState;

      ReaderSlotLayout buildCurrentLayout() {
        return ReaderSlotMapper.buildLayout(
          catalog: catalog,
          initialOrder: 5,
          loadedChapters: chapters,
          visibleTransitionNextOrders: visibleTransitions,
          resolveTransitionStatus: (_) => SeamlessTransitionStatus.ready,
          resolveChapterTitle: (order) => '第 $order 话',
          readSetting: setting,
        );
      }

      String slotLabel(ReadModeEntry entry) {
        if (entry.type == ReadModeEntryType.transition) {
          return 'T_${entry.previousChapterOrder}_${entry.chapterOrder}';
        }
        return 'C${entry.chapterOrder}_P${entry.chapterPageIndex}';
      }

      double slotHeight(ReadModeEntry entry) {
        final label = slotLabel(entry);
        return heights[label] ??
            (entry.type == ReadModeEntryType.transition ? 220.0 : 400.0);
      }

      var observedGlobalSlot = 1;
      List<int> visibleReverse = const <int>[];
      List<int> visibleForward = const <int>[];

      Future<void> prependChapter4() async {
        setOuterState(() {
          chapters = [
            SeamlessChapter(order: 4, epInfo: _epInfo('ep4', 6)),
            ...chapters,
          ];
          visibleTransitions = {4, 5, 6};
        });
        // 等待本帧完成布局，使 minScrollExtent 在 onRefresh 返回前完成扩展。
        final completer = Completer<void>();
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!completer.isCompleted) completer.complete();
        });
        WidgetsBinding.instance.ensureVisualUpdate();
        await completer.future;
      }

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: StatefulBuilder(
                builder: (context, setState) {
                  setOuterState = setState;
                  final layout = buildCurrentLayout();
                  final pivot = layout.columnCenterSlot;
                  final leadingCount = pivot;
                  final trailingCount = layout.totalSlots - pivot;

                  return SizedBox(
                    width: 400,
                    height: 600,
                    child: VerticalPullNavigator(
                      havePrev: chapters.first.order > 1,
                      haveNext: true,
                      onPrev: prependChapter4,
                      onNext: () async {},
                      builder: (context, physics) {
                        return SliverViewObserver(
                          controller: columnScrollHandle.observerController,
                          sliverContexts: () => [
                            if (reverseSliverKey.currentContext != null)
                              reverseSliverKey.currentContext!,
                            if (forwardSliverKey.currentContext != null)
                              forwardSliverKey.currentContext!,
                          ],
                          onObserveAll: (resultMap) {
                            final rCtx = reverseSliverKey.currentContext;
                            if (rCtx != null && resultMap.containsKey(rCtx)) {
                              final model = resultMap[rCtx];
                              visibleReverse =
                                  model is ListViewObserveModel && model.visible
                                  ? model.displayingChildIndexList
                                  : const <int>[];
                            }
                            final fCtx = forwardSliverKey.currentContext;
                            if (fCtx != null && resultMap.containsKey(fCtx)) {
                              final model = resultMap[fCtx];
                              visibleForward =
                                  model is ListViewObserveModel && model.visible
                                  ? model.displayingChildIndexList
                                  : const <int>[];
                            }
                            final slots = <int>[
                              for (final ri in visibleReverse.reversed)
                                if (ri >= 0 && ri < leadingCount)
                                  pivot - 1 - ri,
                              for (final fi in visibleForward)
                                if (fi >= 0 && fi < trailingCount) pivot + fi,
                            ];
                            if (slots.isNotEmpty) {
                              observedGlobalSlot = slots[slots.length ~/ 2];
                            }
                          },
                          child: CustomScrollView(
                            controller: scrollController,
                            physics: physics.applyTo(
                              const AlwaysScrollableScrollPhysics(),
                            ),
                            center: centerKey,
                            slivers: [
                              SliverList.builder(
                                key: reverseSliverKey,
                                itemCount: leadingCount,
                                itemBuilder: (_, reverseIndex) {
                                  final globalSlot = pivot - 1 - reverseIndex;
                                  final entry = layout.entries[globalSlot];
                                  final label = slotLabel(entry);
                                  return SizedBox(
                                    key: ValueKey(label),
                                    height: slotHeight(entry),
                                    child: Text(label),
                                  );
                                },
                              ),
                              SliverPadding(
                                key: centerKey,
                                padding: EdgeInsets.zero,
                                sliver: SliverList.builder(
                                  key: forwardSliverKey,
                                  itemCount: trailingCount,
                                  itemBuilder: (_, forwardIndex) {
                                    final globalSlot = pivot + forwardIndex;
                                    final entry = layout.entries[globalSlot];
                                    final label = slotLabel(entry);
                                    return SizedBox(
                                      key: ValueKey(label),
                                      height: slotHeight(entry),
                                      child: Text(label),
                                    );
                                  },
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // 初始就在第 5 话第 1 页（offset == 0.0），不会先露衔接卡再跳
      expect(scrollController.offset, 0.0);
      expect(find.text('C5_P0'), findsOneWidget);
      expect(tester.getTopLeft(find.text('C5_P0')).dy, closeTo(0.0, 0.5));

      // 向上滚到衔接卡 T_4_5（-220）
      scrollController.jumpTo(-220.0);
      await tester.pumpAndSettle();
      final t45TopBefore = tester.getTopLeft(find.text('T_4_5')).dy;
      final c5p0TopBefore = tester.getTopLeft(find.text('C5_P0')).dy;
      expect(t45TopBefore, closeTo(0.0, 0.5));
      expect(c5p0TopBefore, closeTo(220.0, 0.5));

      // 前置加载第 4 话（6 页 + T_3_4）
      final prependFuture = prependChapter4();
      await tester.pump();
      await prependFuture;

      // 关键断言：
      // 1. 绝不会跳到上一话第 1 页 C4_P0
      expect(find.text('C4_P0'), findsNothing);
      // 2. 滚动偏移与当前视口内 T_4_5 / C5_P0 的屏幕坐标零位移
      expect(scrollController.offset, closeTo(-220.0, 0.5));
      expect(
        tester.getTopLeft(find.text('T_4_5')).dy,
        closeTo(t45TopBefore, 0.5),
      );
      expect(
        tester.getTopLeft(find.text('C5_P0')).dy,
        closeTo(c5p0TopBefore, 0.5),
      );

      // 3. 继续向上滚动平滑进入第 4 话最后一页 C4_P5
      scrollController.jumpTo(-520.0);
      await tester.pumpAndSettle();
      expect(find.text('C4_P5'), findsOneWidget);
      final c4p5TopBeforeResize = tester.getTopLeft(find.text('C4_P5')).dy;

      // 4. 模拟视口上方尚未看到的 C4_P4 解码后高度从 400 暴涨到 900：
      //    在反向 sliver 中它向上扩展，当前正在阅读的 C4_P5 屏幕坐标零位移！
      setOuterState(() {
        heights['C4_P4'] = 900.0;
      });
      await tester.pumpAndSettle();
      expect(
        tester.getTopLeft(find.text('C4_P5')).dy,
        closeTo(c4p5TopBeforeResize, 0.5),
      );

      // 5. 观察器正确汇报当前全局槽位在上一话区间内（小于 pivot=8）
      expect(observedGlobalSlot, lessThan(8));

      // 6. 通过 ReaderColumnScrollHandle 跳转到反向 sliver 中的 C4_P1（全局槽位 2）
      final latestLayout = buildCurrentLayout();
      columnScrollHandle.clearScrollIndexCache();
      columnScrollHandle.jumpRoughToGlobalSlot(
        layout: latestLayout,
        targetGlobalSlot: 2,
        contentWidth: 400,
        getSizeValue: (_) => const Size(400, 400),
        defaultHeight: 400,
        topPadding: 0,
        topOffset: 20,
      );
      await tester.pump();
      final jumpFuture = columnScrollHandle.jumpPreciseToGlobalSlot(
        layout: latestLayout,
        targetGlobalSlot: 2,
        topOffset: 20,
      );
      await tester.pumpAndSettle();
      await jumpFuture;
      expect(find.text('C4_P1'), findsOneWidget);
      expect(tester.getTopLeft(find.text('C4_P1')).dy, closeTo(20.0, 2.0));
    });

    testWidgets('通过 VerticalPullNavigator 真实下拉触发加载上一话后不会回弹或跳到上一话顶部', (
      tester,
    ) async {
      final scrollController = ScrollController();
      final centerKey = GlobalKey();
      addTearDown(scrollController.dispose);

      var prepended = false;
      var onPrevCallCount = 0;
      late StateSetter setOuterState;

      Future<void> handlePrev() async {
        onPrevCallCount++;
        setOuterState(() {
          prepended = true;
        });
        final completer = Completer<void>();
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!completer.isCompleted) completer.complete();
        });
        WidgetsBinding.instance.ensureVisualUpdate();
        await completer.future;
      }

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: StatefulBuilder(
                builder: (context, setState) {
                  setOuterState = setState;
                  // 初始：反向 1 项（T_4_5），正向 5 项（C5_P0..4）
                  // 前置后：反向 7 项（T_4_5, C4_P5..C4_P0），正向 5 项不变
                  final reverseItems = prepended
                      ? <String>[
                          'T_4_5',
                          'C4_P5',
                          'C4_P4',
                          'C4_P3',
                          'C4_P2',
                          'C4_P1',
                          'C4_P0',
                        ]
                      : <String>['T_4_5'];
                  const forwardItems = <String>[
                    'C5_P0',
                    'C5_P1',
                    'C5_P2',
                    'C5_P3',
                    'C5_P4',
                  ];

                  return SizedBox(
                    width: 400,
                    height: 600,
                    child: VerticalPullNavigator(
                      havePrev: !prepended,
                      haveNext: true,
                      onPrev: handlePrev,
                      onNext: () async {},
                      builder: (context, physics) {
                        return CustomScrollView(
                          controller: scrollController,
                          physics: physics.applyTo(
                            const AlwaysScrollableScrollPhysics(),
                          ),
                          center: centerKey,
                          slivers: [
                            SliverList.builder(
                              itemCount: reverseItems.length,
                              itemBuilder: (_, i) => SizedBox(
                                height: i == 0 ? 220.0 : 400.0,
                                child: Text(reverseItems[i]),
                              ),
                            ),
                            SliverList.builder(
                              key: centerKey,
                              itemCount: forwardItems.length,
                              itemBuilder: (_, i) => SizedBox(
                                height: 400.0,
                                child: Text(forwardItems[i]),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // 先滚到顶部衔接卡 T_4_5（-220），再执行真实下拉手势触发 EasyRefresh.onRefresh
      scrollController.jumpTo(-220.0);
      await tester.pumpAndSettle();

      await tester.drag(find.byType(CustomScrollView), const Offset(0, 320));
      await tester.pumpAndSettle();

      expect(onPrevCallCount, 1);
      expect(prepended, isTrue);
      // 绝不跳到上一话最顶部 C4_P0（-2620），仍停留在 T_4_5 / C4_P5 衔接处附近
      expect(find.text('C4_P0'), findsNothing);
      expect(scrollController.offset, greaterThan(-900.0));
      expect(scrollController.offset, lessThanOrEqualTo(0.0));
    });
  });

  group('横向分页模式前置上一话无闪烁', () {
    testWidgets('jumpTo + hold 在首帧布局前平移偏移，首帧直接渲染原页面而不闪现上一话首页', (tester) async {
      final pageController = PageController(initialPage: 0);
      addTearDown(pageController.dispose);

      var items = <String>['T_4_5', 'C5_P0', 'C5_P1'];
      late StateSetter setOuterState;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) {
                setOuterState = setState;
                return SizedBox(
                  width: 400,
                  height: 600,
                  child: PageView.custom(
                    controller: pageController,
                    childrenDelegate: SliverChildBuilderDelegate(
                      (context, index) => Center(child: Text(items[index])),
                      childCount: items.length,
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('T_4_5'), findsOneWidget);

      // 前置 5 个槽位，并在下一帧布局前修正 pixels
      const prependedCount = 5;
      final position = pageController.position;
      position.jumpTo(
        position.pixels + prependedCount * position.viewportDimension,
      );
      final hold = position.hold(() {});
      setOuterState(() {
        items = ['T_3_4', 'C4_P0', 'C4_P1', 'C4_P2', 'C4_P3', ...items];
      });

      // 仅 pump 一帧：首帧就必须直接渲染原页 T_4_5，而不是闪现 T_3_4 / C4_P0
      await tester.pump();
      hold.cancel();

      expect(find.text('T_4_5'), findsOneWidget);
      expect(find.text('T_3_4'), findsNothing);
      expect(find.text('C4_P0'), findsNothing);
      expect(pageController.page, closeTo(5.0, 0.01));
    });
  });
}
