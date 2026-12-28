import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zephyr/config/global/global_setting.dart';
import 'package:zephyr/page/comic_read/controller/reader_auto_read_controller.dart';
import 'package:zephyr/page/comic_read/controller/reader_history_controller.dart';
import 'package:zephyr/page/comic_read/controller/reader_lifecycle_controller.dart';
import 'package:zephyr/page/comic_read/controller/reader_system_ui_controller.dart';
import 'package:zephyr/page/comic_read/controller/reader_volume_controller.dart';
import 'package:zephyr/page/comic_read/model/normal_comic_ep_info.dart';
import 'package:zephyr/page/comic_read/provider/reader_providers.dart';
import 'package:zephyr/type/enum.dart';

import '../support/global_setting_test_helper.dart';

ReaderSessionConfig _buildConfig() => const ReaderSessionConfig(
  comicId: 'c1',
  initialOrder: 1,
  epsNumber: 1,
  from: 'test',
  type: ComicEntryType.normal,
  comicInfo: null,
  initialViewportWidth: 400,
);

class _LifecycleHost extends ConsumerStatefulWidget {
  const _LifecycleHost({required this.onReady});

  final void Function(ReaderLifecycleController controller, WidgetRef ref)
  onReady;

  @override
  ConsumerState<_LifecycleHost> createState() => _LifecycleHostState();
}

class _LifecycleHostState extends ConsumerState<_LifecycleHost> {
  late final ReaderLifecycleController _controller;

  @override
  void initState() {
    super.initState();
    _controller = ReaderLifecycleController(
      context: context,
      ref: ref,
      systemUiController: ReaderSystemUiController(),
      volumeController: ReaderVolumeController(),
      autoReadController: ReaderAutoReadController(onPausedChanged: (_) {}),
      historyController: ReaderHistoryController(
        comicId: 'c1',
        order: 1,
        from: 'test',
        comicInfo: null,
        onHistorySummaryChanged: null,
        readEffectiveSetting: () => const ReadSettingState(),
        getStoredPageIndex: () => 1,
        getCurrentChapterOrder: () => 1,
        getEpInfo: NormalComicEpInfo.new,
        isHistoryEntry: () => false,
        jumpToGlobalSlot: (_) async {},
      ),
      onSyncSystemUi: ({bool force = false}) {},
      isDesktopPlatform: () => false,
    );
    _controller.init();
    widget.onReady(_controller, ref);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isMenuVisible = ref.watch(readerMenuVisibleProvider);
    return Scaffold(body: Text(isMenuVisible ? 'visible' : 'hidden'));
  }
}

void main() {
  testWidgets('未加载完成前不提前隐藏操作栏；内容就绪且路由动画结束后再平滑收起', (tester) async {
    resetGlobalSettingForTest();
    late ReaderLifecycleController controller;
    late WidgetRef capturedRef;

    await tester.pumpWidget(
      ProviderScope(
        overrides: buildReaderScopeOverrides(_buildConfig()),
        child: MaterialApp(
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => _LifecycleHost(
                      onReady: (c, ref) {
                        controller = c;
                        capturedRef = ref;
                      },
                    ),
                  ),
                );
              },
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pump();
    // 路由入场动画（300ms）期间与结束后，未调用 scheduleInitialMenuAutoHide 前不应自动隐藏
    await tester.pump(const Duration(milliseconds: 500));
    expect(capturedRef.read(readerMenuVisibleProvider), isTrue);
    expect(find.text('visible'), findsOneWidget);

    // 模拟章节加载完成并触发自动收起
    controller.scheduleInitialMenuAutoHide();
    await tester.pump();
    // 300ms 延迟未到前仍保持可见，确保 AnimatedSlide 有起始帧
    await tester.pump(const Duration(milliseconds: 200));
    expect(capturedRef.read(readerMenuVisibleProvider), isTrue);

    // 超过 300ms 后触发收起
    await tester.pump(const Duration(milliseconds: 150));
    expect(capturedRef.read(readerMenuVisibleProvider), isFalse);
    expect(find.text('hidden'), findsOneWidget);
  });

  testWidgets('用户在自动收起前手动取消，不会再次强制收起操作栏', (tester) async {
    resetGlobalSettingForTest();
    late ReaderLifecycleController controller;
    late WidgetRef capturedRef;

    await tester.pumpWidget(
      ProviderScope(
        overrides: buildReaderScopeOverrides(_buildConfig()),
        child: MaterialApp(
          home: _LifecycleHost(
            onReady: (c, ref) {
              controller = c;
              capturedRef = ref;
            },
          ),
        ),
      ),
    );

    await tester.pump();
    controller.scheduleInitialMenuAutoHide();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    controller.cancelInitialMenuAutoHide();
    await tester.pump(const Duration(milliseconds: 500));

    expect(capturedRef.read(readerMenuVisibleProvider), isTrue);
    expect(find.text('visible'), findsOneWidget);
  });
}
