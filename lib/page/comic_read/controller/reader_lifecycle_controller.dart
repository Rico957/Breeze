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
  bool _isDisposed = false;
  bool _initialMenuHideCancelled = false;
  Timer? _initialMenuHideTimer;

  bool get hasBootstrappedReadState => _hasBootstrappedReadState;
  bool get isDesktopFullscreen => _isDesktopFullscreen;

  bool get _isAndroid => !kIsWeb && BreezePlatform.isAndroid;
  bool get _mounted => !_isDisposed && context.mounted;

  /// 在 `State.initState` 中调用，安排首帧系统栏与桌面全屏同步。
  void init() {
    _postFrameBootstrap();
  }

  /// 在 `State.dispose` 中调用，释放本控制器及协调相关资源。
  Future<void> dispose() async {
    _isDisposed = true;
    cancelInitialMenuAutoHide();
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

  /// 取消进入阅读器后的自动收起菜单定时器（例如用户已手动切换菜单）。
  void cancelInitialMenuAutoHide() {
    _initialMenuHideCancelled = true;
    _initialMenuHideTimer?.cancel();
    _initialMenuHideTimer = null;
  }

  /// 在首章内容就绪且操作栏已完成首帧渲染后，安排延迟收起操作栏。
  ///
  /// 避免章节加载耗时超过固定延迟或与路由入场/首帧图片解码重叠时，
  /// 操作栏尚未挂载或动画帧被丢弃导致「无动画直接消失」。
  void scheduleInitialMenuAutoHide({
    Duration delay = const Duration(milliseconds: 300),
  }) {
    if (_initialMenuHideCancelled || !_mounted) return;
    _initialMenuHideTimer?.cancel();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_initialMenuHideCancelled || !_mounted) return;
      final routeAnimation = ModalRoute.of(context)?.animation;
      if (routeAnimation != null && routeAnimation.isAnimating) {
        void onRouteStatusChanged(AnimationStatus status) {
          if (status.isCompleted || status.isDismissed) {
            routeAnimation.removeStatusListener(onRouteStatusChanged);
            _startInitialMenuHideTimer(delay);
          }
        }

        routeAnimation.addStatusListener(onRouteStatusChanged);
        return;
      }
      _startInitialMenuHideTimer(delay);
    });
  }

  void _startInitialMenuHideTimer(Duration delay) {
    if (_initialMenuHideCancelled || !_mounted) return;
    _initialMenuHideTimer?.cancel();
    _initialMenuHideTimer = Timer(delay, () {
      _initialMenuHideTimer = null;
      if (_initialMenuHideCancelled || !_mounted) return;
      if (ref.read(readerMenuVisibleProvider)) {
        ref.read(readerMenuVisibleProvider.notifier).setVisible(false);
        onSyncSystemUi(force: true);
      }
      if (!_mounted) return;
      final readSetting = ref.readEffectiveReadSetting();
      volumeController.sync(readSetting, ref.read(readerMenuVisibleProvider));
    });
  }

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
