import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zephyr/i18n/strings.g.dart';
import 'package:zephyr/page/comic_read/provider/reader_interaction_providers.dart';
import 'package:zephyr/provider/global_setting_provider.dart';
import 'package:zephyr/util/context/context_extensions.dart';

/// 墨水屏手动整屏刷新按钮，放在自动阅读按钮的斜对角。
///
/// 仅订阅墨水屏刷新开关、左右手模式与菜单显隐。
class EinkRefreshControlWidget extends ConsumerWidget {
  const EinkRefreshControlWidget({super.key, required this.onRefreshTap});

  final VoidCallback onRefreshTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (canFullRefresh, showRefreshButton, leftHandMode) = ref.watch(
      globalSettingNotifierProvider.select(
        (state) => (
          state.eInkSetting.canFullRefresh,
          state.eInkSetting.showRefreshButton,
          state.leftHandModeEnabled,
        ),
      ),
    );
    if (!canFullRefresh || !showRefreshButton) {
      return const Positioned.fill(
        child: IgnorePointer(child: SizedBox.shrink()),
      );
    }

    final isMenuVisible = ref.watch(readerMenuVisibleProvider);
    final bottomSafe = context.bottomSafeHeight;
    return Positioned(
      left: leftHandMode ? null : 14,
      right: leftHandMode ? 14 : null,
      bottom: (isMenuVisible ? 122.0 : 14.0) + bottomSafe,
      child: FloatingActionButton.small(
        heroTag: 'comic_eink_refresh',
        tooltip: t.settings.einkRefreshNow,
        onPressed: onRefreshTap,
        child: const Icon(Icons.refresh),
      ),
    );
  }
}
