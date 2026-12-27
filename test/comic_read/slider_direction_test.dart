import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zephyr/page/comic_read/controller/reader_column_scroll_handle.dart';
import 'package:zephyr/page/comic_read/provider/reader_interaction_providers.dart';
import 'package:zephyr/page/comic_read/provider/reader_seamless_provider.dart';
import 'package:zephyr/page/comic_read/widgets/controls/slider.dart';
import 'package:zephyr/page/comic_read/widgets/layout/read_layout.dart';

import '../support/global_setting_test_helper.dart';

Widget _harness({
  required ReaderProgressState initialProgress,
  required PageController pageController,
}) {
  return ProviderScope(
    overrides: [
      readerTotalSlotsProvider.overrideWithValue(10),
      readerProgressProvider.overrideWith(
        () => ReaderProgress(initialProgress),
      ),
    ],
    child: MaterialApp(
      home: Scaffold(
        body: Row(
          children: [
            SliderWidget(
              columnScrollHandle: ReaderColumnScrollHandle(),
              pageController: pageController,
            ),
          ],
        ),
      ),
    ),
  );
}

/// 最靠近 Slider 的 Directionality：LTR 时是 MaterialApp 自带的，
/// RTL 时是我们包的那层。
TextDirection _sliderDirection(WidgetTester tester) {
  Directionality? nearest;
  tester.element(find.byType(Slider)).visitAncestorElements((element) {
    final widget = element.widget;
    if (widget is Directionality) {
      nearest = widget;
      return false;
    }
    return true;
  });
  return nearest!.textDirection;
}

Future<void> _pumpWithReadMode(WidgetTester tester, int readMode) async {
  final globalStore = resetGlobalSettingForTest();
  globalStore.updateState(
    (current) => current.copyWith(
      readSetting: current.readSetting.copyWith(readMode: readMode),
    ),
  );
  final pageController = PageController();
  addTearDown(pageController.dispose);

  await tester.pumpWidget(
    _harness(
      initialProgress: const ReaderProgressState(
        currentSlot: 2,
        sliderValue: 2,
      ),
      pageController: pageController,
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('单页从左到右：滑杆方向为 ltr', (tester) async {
    await _pumpWithReadMode(tester, kReadModeRowLtr);
    expect(_sliderDirection(tester), TextDirection.ltr);
  });

  testWidgets('单页从右到左：滑杆方向为 rtl', (tester) async {
    await _pumpWithReadMode(tester, kReadModeRowRtl);
    expect(_sliderDirection(tester), TextDirection.rtl);
  });
}
