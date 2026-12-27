import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zephyr/i18n/strings.g.dart';
import 'package:zephyr/page/comic_read/provider/reader_interaction_providers.dart';
import 'package:zephyr/provider/comic_read_preference_provider.dart';
import 'package:zephyr/provider/global_setting_provider.dart';
import 'package:zephyr/util/context/context_extensions.dart';

/// 自动阅读悬浮控制按钮。
///
/// 仅订阅自动阅读显隐开关、左右手模式、墨水屏动画开关、菜单显隐与暂停态，
/// 暂停/继续只重建本按钮本身。
class AutoReadControlWidget extends ConsumerWidget {
  const AutoReadControlWidget({super.key, required this.onTogglePaused});

  final VoidCallback onTogglePaused;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (autoScroll, hidePauseButton) = ref.watch(
      effectiveReadSettingProvider.select(
        (s) => (s.autoScroll, s.autoScrollHidePauseButton),
      ),
    );
    if (!autoScroll || hidePauseButton) {
      return const Positioned.fill(
        child: IgnorePointer(child: SizedBox.shrink()),
      );
    }

    final (leftHandMode, eInkInstant) = ref.watch(
      globalSettingNotifierProvider.select(
        (state) => (state.leftHandModeEnabled, state.eInkSetting.enabled),
      ),
    );
    final isMenuVisible = ref.watch(readerMenuVisibleProvider);
    final isPaused = ref.watch(readerAutoReadPausedProvider);

    final bottomSafe = context.bottomSafeHeight;
    return AnimatedPositioned(
      duration: eInkInstant ? Duration.zero : const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
      left: leftHandMode ? 14 : null,
      right: leftHandMode ? null : 14,
      bottom: (isMenuVisible ? 122.0 : 14.0) + bottomSafe,
      child: FloatingActionButton.small(
        heroTag: 'comic_auto_read_toggle',
        tooltip: isPaused ? t.reader.resumeAutoRead : t.reader.pauseAutoRead,
        onPressed: onTogglePaused,
        child: AnimatedSwitcher(
          duration: eInkInstant
              ? Duration.zero
              : const Duration(milliseconds: 220),
          transitionBuilder: (child, animation) =>
              ScaleTransition(scale: animation, child: child),
          child: Icon(
            isPaused ? Icons.play_arrow_rounded : Icons.pause_rounded,
            key: ValueKey(isPaused),
          ),
        ),
      ),
    );
  }
}
