import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zephyr/config/global/global_setting.dart';
import 'package:zephyr/provider/comic_read_preference_provider.dart';

/// 阅读器主视图骨架：把背景色、护眼滤镜与各悬浮浮层拆成独立消费节点。
///
/// 相比旧版移除 `FutureBuilder`、`BlocProvider<ImageSizeCubit>`、
/// `BlocListener` 及 `build` 内的 `onReady` 副作用；背景与滤镜各自独立
/// `select`，改背景或调暗滤镜透明度不会触发图片、工具栏或页码重建。
class ComicReadSuccessWidget extends StatelessWidget {
  const ComicReadSuccessWidget({
    super.key,
    required this.interactiveCanvas,
    required this.pageCount,
    required this.appBar,
    required this.bottom,
    required this.autoReadControl,
    required this.einkControl,
  });

  final Widget interactiveCanvas;
  final Widget pageCount;
  final Widget appBar;
  final Widget bottom;
  final Widget autoReadControl;
  final Widget einkControl;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const Positioned.fill(child: _ReaderBackgroundLayer()),
        Positioned.fill(child: interactiveCanvas),
        const Positioned.fill(child: _ReaderFilterOverlay()),
        pageCount,
        appBar,
        bottom,
        autoReadControl,
        einkControl,
      ],
    );
  }
}

class _ReaderBackgroundLayer extends ConsumerWidget {
  const _ReaderBackgroundLayer();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bgMode = ref.watch(
      effectiveReadSettingProvider.select((s) => s.readerBackgroundMode),
    );
    final backgroundColor = ReadSettingState(readerBackgroundMode: bgMode)
        .resolveReaderBackgroundColor(Theme.of(context).brightness);
    return ColoredBox(color: backgroundColor);
  }
}

class _ReaderFilterOverlay extends ConsumerWidget {
  const _ReaderFilterOverlay();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    if (!isDarkMode) {
      return const SizedBox.shrink();
    }
    final (enabled, opacityPercent) = ref.watch(
      effectiveReadSettingProvider.select(
        (s) => (s.readFilterEnabled, s.readFilterOpacityPercent),
      ),
    );
    final clampedOpacity = opacityPercent.clamp(0, 100).toDouble();
    if (!enabled || clampedOpacity <= 0) {
      return const SizedBox.shrink();
    }
    return IgnorePointer(
      child: ColoredBox(
        color: Colors.black.withValues(alpha: clampedOpacity / 100),
      ),
    );
  }
}
