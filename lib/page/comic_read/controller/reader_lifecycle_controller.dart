import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zephyr/page/comic_read/controller/reader_auto_read_controller.dart';
import 'package:zephyr/page/comic_read/controller/reader_history_controller.dart';
import 'package:zephyr/page/comic_read/controller/reader_system_ui_controller.dart';
import 'package:zephyr/page/comic_read/controller/reader_volume_controller.dart';
import 'package:zephyr/page/comic_read/provider/reader_image_size_provider.dart';
import 'package:zephyr/page/comic_read/provider/reader_interaction_providers.dart';
import 'package:zephyr/provider/comic_read_preference_provider.dart';
import 'package:zephyr/service/reader/reader_desktop_fullscreen_service.dart';
import 'package:zephyr/util/platform/platform_compat.dart';

/// 阅读器生命周期控制器。
///
/// 负责页面首帧同步、dispose 清理、生命周期回调转发与桌面全屏切换。
/// 全屏状态写回 [readerUiProvider]，不再触发整页 `setState`。
class ReaderLifecycleController {
  ReaderLifecycleController({
    required this.context,
    required this.ref,
    required this.systemUiController,
    required this.volumeController,
    required this.autoReadController,
    required this.historyController,
    required this.onSyncSystemUi,
    required this.isDesktopPlatform,
  });

  final BuildContext context;
  final WidgetRef ref;
  final ReaderSystemUiController systemUiController;
  final ReaderVolumeController volumeController;
  final ReaderAutoReadController autoReadController;
  final ReaderHistoryController historyController;
  final void Function({bool force}) onSyncSystemUi;
  final bool Function() isDesktopPlatform;

  final _desktopFullscreenService = ReaderDesktopFullscreenService.instance;

  bool _hasBootstrappedReadState = false;
  bool _isDesktopFullscreen = false;

  bool get hasBootstrappedReadState => _hasBootstrappedReadState;
  bool get isDesktopFullscreen => _isDesktopFullscreen;

  bool get _isAndroid => !kIsWeb && BreezePlatform.isAndroid;
  bool get _mounted => context.mounted;

  /// 在 `State.initState` 中调用，安排首帧系统栏与桌面全屏同步。
  void init() {
    _postFrameBootstrap();
  }

  /// 在 `State.dispose` 中调用，释放本控制器及协调相关资源。
  Future<void> dispose() async {
    autoReadController.dispose();
    systemUiController.dispose();
    await systemUiController.restoreSystemBars();
    if (isDesktopPlatform()) {
      await _restoreDesktopFullscreen();
    }
    historyController.stop();
  }

  /// 标记页面已成功 bootstrap 初始阅读状态。
  void markReadStateBootstrapped() => _hasBootstrappedReadState = true;

  /// 桌面端切换全屏。
  Future<void> toggleDesktopFullscreen() async {
    if (!isDesktopPlatform()) return;
    final target = !_isDesktopFullscreen;
    await _desktopFullscreenService.setFullscreen(target);
    if (!_mounted) return;
    _isDesktopFullscreen = target;
    ref.read(readerDesktopFullscreenProvider.notifier).setFullscreen(target);
    _scheduleSystemUiSync();
  }

  /// 转发 `WidgetsBindingObserver.didChangeMetrics`。
  void didChangeMetrics() {
    if (!_isAndroid || !_mounted) return;
    if (!ref.read(readerMenuVisibleProvider)) {
      _scheduleSystemUiSync();
    }
  }

  /// 转发 `WidgetsBindingObserver.didChangeAppLifecycleState`。
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _scheduleSystemUiSync(delay: const Duration(milliseconds: 80));
      return;
    }

    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      if (_mounted) {
        unawaited(ref.read(readerImageSizeProvider.notifier).flushNow());
      }
    }
  }

  void _postFrameBootstrap() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!_mounted) return;
      if (isDesktopPlatform()) {
        final isFullscreen = await _desktopFullscreenService.isFullscreen();
        if (!_mounted) return;
        _isDesktopFullscreen = isFullscreen;
        ref
            .read(readerDesktopFullscreenProvider.notifier)
            .setFullscreen(isFullscreen);
        _desktopFullscreenService.syncFullscreen(isFullscreen);
      }
      onSyncSystemUi(force: true);
      await Future.delayed(const Duration(milliseconds: 200));
      if (!_mounted) return;
      ref.read(readerMenuVisibleProvider.notifier).setVisible(false);
      onSyncSystemUi(force: true);
      if (!_mounted) return;
      final readSetting = ref.readEffectiveReadSetting();
      volumeController.sync(readSetting, ref.read(readerMenuVisibleProvider));
    });
  }

  void _scheduleSystemUiSync({
    Duration delay = const Duration(milliseconds: 24),
  }) {
    systemUiController.scheduleSync(() {
      if (!_mounted) return;
      onSyncSystemUi(force: true);
    }, delay: delay);
  }

  Future<void> _restoreDesktopFullscreen() async {
    _desktopFullscreenService.syncFullscreen(false);
    if (!isDesktopPlatform()) return;
    if (_isDesktopFullscreen) {
      await _desktopFullscreenService.setFullscreen(false);
    }
  }
}
