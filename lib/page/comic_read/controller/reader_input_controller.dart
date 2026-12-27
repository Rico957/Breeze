import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zephyr/page/comic_read/controller/reader_action_controller.dart';
import 'package:zephyr/page/comic_read/method/key.dart';
import 'package:zephyr/page/comic_read/method/reader_gesture_logic.dart';
import 'package:zephyr/page/comic_read/method/zoomed_scroll_handoff.dart';
import 'package:zephyr/page/comic_read/provider/reader_interaction_providers.dart';
import 'package:zephyr/page/comic_read/widgets/layout/read_layout.dart';
import 'package:zephyr/provider/comic_read_preference_provider.dart';
import 'package:zephyr/util/platform/platform_compat.dart';

/// 阅读器输入控制器。
///
/// 负责键盘、手势、滚轮、缩放交互的识别与分发，把具体翻页/滚动动作委托给
/// [ReaderActionController]，把放大、多指锁、Ctrl 状态写回 [readerUiProvider]，
/// 不再直接构造 Widget 或触发整页 `setState`。
class ReaderInputController {
  ReaderInputController({
    required this.ref,
    required this.context,
    required this.pageController,
    required this.scrollController,
    required this.transformationController,
    required this.onToggleMenu,
    required this.onToggleDesktopFullscreen,
  });

  final WidgetRef ref;
  final BuildContext context;
  late ReaderActionController actionController;
  final PageController pageController;
  final ScrollController scrollController;
  final ZoomedScrollHandoff _zoomedScrollHandoff = ZoomedScrollHandoff();
  final TransformationController transformationController;
  final VoidCallback onToggleMenu;
  final Future<void> Function() onToggleDesktopFullscreen;

  final FocusNode focusNode = FocusNode();
  final Set<int> _activeTouchPointers = <int>{};

  TapDownDetails? _tapDownDetails;
  TapDownDetails? _doubleTapDownDetails;
  Timer? _zoomDecodeDebounceTimer;

  bool get isDesktopPlatform =>
      !kIsWeb &&
      (BreezePlatform.isWindows ||
          BreezePlatform.isLinux ||
          BreezePlatform.isMacOS);

  bool get hasMultiTouchPointers => _activeTouchPointers.length >= 2;

  bool get isScaleAboveLockThreshold =>
      transformationController.value.getMaxScaleOnAxis() > kScaleLockThreshold;

  void setActionController(ReaderActionController controller) {
    actionController = controller;
  }

  void init() {
    transformationController.addListener(_onTransformationChanged);
  }

  void dispose() {
    _zoomDecodeDebounceTimer?.cancel();
    transformationController.removeListener(_onTransformationChanged);
    _zoomedScrollHandoff.cancel();
    focusNode.dispose();
  }

  /// 条漫放大后连续滚动是否生效：仅条漫模式且设置开启。
  bool get zoomedContinuousScrollActive {
    final setting = ref.readEffectiveReadSetting();
    return setting.zoomedContinuousScroll && isColumnReadMode(setting.readMode);
  }

  bool get isUserInteracting =>
      zoomedContinuousScrollActive &&
      (_activeTouchPointers.isNotEmpty || _zoomedScrollHandoff.isActive);

  KeyEventResult handleKeyEvent(FocusNode node, KeyEvent event) {
    if (event is KeyDownEvent && event.logicalKey == LogicalKeyboardKey.f11) {
      unawaited(onToggleDesktopFullscreen());
      return KeyEventResult.handled;
    }
    final handled = handleGlobalKeyEvent(
      event,
      actionController,
      reverseHorizontal: ref
          .readEffectiveReadSetting()
          .reverseHorizontalPageTurn,
    );
    return handled ? KeyEventResult.handled : KeyEventResult.ignored;
  }

  void handleTapDown(TapDownDetails details) {
    _tapDownDetails = details;
  }

  void handleDoubleTapDown(TapDownDetails details) {
    _doubleTapDownDetails = details;
  }

  Future<void> handleTap() async {
    // 延迟一帧处理，减少单击和双击的手势竞争。
    await Future.delayed(Duration.zero);
    if (_tapDownDetails == null || !context.mounted) return;

    final readSetting = ref.readEffectiveReadSetting();
    ReaderGestureLogic.handleTap(
      actionController: actionController,
      controller: pageController,
      context: context,
      readSetting: readSetting,
      details: _tapDownDetails!,
      onToggleMenu: readSetting.doubleTapOpenMenu
          ? () {
              if (ref.read(readerMenuVisibleProvider)) {
                onToggleMenu();
              }
            }
          : onToggleMenu,
      onBeforePageTurn: restoreScaleForPageTurnAction,
    );
    _tapDownDetails = null;
  }

  void handleDoubleTap() {
    if (!context.mounted) return;
    _tapDownDetails = null;
    final readSetting = ref.readEffectiveReadSetting();
    if (readSetting.doubleTapZoom) {
      _onDoubleTapZoom();
      return;
    }
    if (readSetting.doubleTapOpenMenu) {
      onToggleMenu();
      _doubleTapDownDetails = null;
    }
  }

  void handlePointerDown(PointerDownEvent event) {
    if (!_isTouchPointer(event.kind)) return;
    _activeTouchPointers.add(event.pointer);
    if (zoomedContinuousScrollActive) _zoomedScrollHandoff.cancel();
    _updateMultiTouchScrollLock();
  }

  void handlePointerUpOrCancel(PointerEvent event) {
    if (!_isTouchPointer(event.kind)) return;
    _activeTouchPointers.remove(event.pointer);
    if (event is PointerCancelEvent) _zoomedScrollHandoff.cancel();
    _updateMultiTouchScrollLock();
  }

  void handlePointerSignal(PointerSignalEvent event) {
    if (event is! PointerScrollEvent || !isDesktopPlatform) return;

    final newCtrlPressed =
        HardwareKeyboard.instance.logicalKeysPressed.contains(
          LogicalKeyboardKey.controlLeft,
        ) ||
        HardwareKeyboard.instance.logicalKeysPressed.contains(
          LogicalKeyboardKey.controlRight,
        );

    ref.read(readerZoomStateProvider.notifier).setCtrlPressed(newCtrlPressed);

    final readMode = ref.readEffectiveReadMode();
    if (!newCtrlPressed && readMode != 0) {
      if (event.scrollDelta.dy > 0) {
        actionController.onPageActionNext();
      } else if (event.scrollDelta.dy < 0) {
        actionController.onPageActionPrev();
      }
    }
  }

  void handleInteractionStart(ScaleStartDetails details) {
    if (zoomedContinuousScrollActive) {
      _zoomedScrollHandoff.start(transformationController);
    }
  }

  void handleInteractionUpdate(
    ScaleUpdateDetails details, {
    required bool continuousScroll,
  }) {
    _zoomedScrollHandoff.update(
      details: details,
      transformation: transformationController,
      scrollController: scrollController,
      enabled: continuousScroll,
    );
    _updateMultiTouchScrollLock();
  }

  void handleInteractionEnd(ScaleEndDetails details) {
    _zoomedScrollHandoff.end(details);
    _updateMultiTouchScrollLock();
    _syncZoomDecodeState(immediate: true);
  }

  void _onDoubleTapZoom() {
    final details = _doubleTapDownDetails;
    if (details == null) return;

    if (resetViewerTransformIfNeeded()) {
      _doubleTapDownDetails = null;
      return;
    }

    final renderObject = context.findRenderObject();
    if (renderObject is! RenderBox || !renderObject.hasSize) {
      _doubleTapDownDetails = null;
      return;
    }

    // 以双击点为锚点放大，手感更自然。
    final localPosition = renderObject.globalToLocal(details.globalPosition);
    const targetScale = kDoubleTapZoomScale;
    final matrix = Matrix4.identity()
      ..translateByDouble(
        renderObject.size.width / 2 - localPosition.dx * targetScale,
        renderObject.size.height / 2 - localPosition.dy * targetScale,
        0,
        1,
      )
      ..scaleByDouble(targetScale, targetScale, 1, 1);

    transformationController.value = matrix;
    _updateMultiTouchScrollLock();
    _syncZoomDecodeState(immediate: true);
    _doubleTapDownDetails = null;
  }

  bool _isTouchPointer(PointerDeviceKind kind) {
    return kind == PointerDeviceKind.touch ||
        kind == PointerDeviceKind.stylus ||
        kind == PointerDeviceKind.invertedStylus;
  }

  void _onTransformationChanged() {
    _updateMultiTouchScrollLock();
    _syncZoomDecodeState();
  }

  void _syncZoomDecodeState({bool immediate = false}) {
    if (!context.mounted) return;
    final zoomNotifier = ref.read(readerZoomStateProvider.notifier);
    final currentScale = transformationController.value.getMaxScaleOnAxis();
    if (currentScale <= kScaleLockThreshold) {
      _zoomDecodeDebounceTimer?.cancel();
      zoomNotifier.setZoomed(false);
      return;
    }
    if (currentScale <= kZoomDecodeThreshold) {
      return;
    }
    if (immediate) {
      _zoomDecodeDebounceTimer?.cancel();
      zoomNotifier.setZoomed(true);
      return;
    }
    // 捏合或滚轮缩放途中先防抖，停手或稳定后再触发原图解码，避免手势卡顿。
    _zoomDecodeDebounceTimer?.cancel();
    _zoomDecodeDebounceTimer = Timer(const Duration(milliseconds: 120), () {
      if (!context.mounted) return;
      final scale = transformationController.value.getMaxScaleOnAxis();
      if (scale > kZoomDecodeThreshold) {
        ref.read(readerZoomStateProvider.notifier).setZoomed(true);
      }
    });
  }

  // 多指触控或放大状态下锁定滚动，减少与翻页手势互相干扰。
  void _updateMultiTouchScrollLock() {
    if (!context.mounted) return;
    final currentScale = transformationController.value.getMaxScaleOnAxis();
    final shouldLock =
        _activeTouchPointers.length >= 2 || currentScale > kScaleLockThreshold;
    ref.read(readerZoomStateProvider.notifier).setScrollLocked(shouldLock);
  }

  /// 翻页前统一归位缩放与位移，避免跨页后仍停留在局部放大状态。
  bool resetViewerTransformIfNeeded() {
    _zoomedScrollHandoff.cancel();
    final matrix = transformationController.value;
    final scale = matrix.getMaxScaleOnAxis();
    final tx = matrix.storage[12].abs();
    final ty = matrix.storage[13].abs();
    final shouldReset = scale > kScaleLockThreshold || tx > 0.5 || ty > 0.5;
    if (!shouldReset) return false;

    transformationController.value = Matrix4.identity();
    _activeTouchPointers.clear();
    _updateMultiTouchScrollLock();
    return true;
  }

  /// 供 [ReaderActionController] 翻页前调用。
  bool restoreScaleBeforeTurnPage(bool _) {
    resetViewerTransformIfNeeded();
    return false;
  }

  /// 供点击翻页前调用。
  void restoreScaleForPageTurnAction() {
    resetViewerTransformIfNeeded();
  }

  /// 供拖拽翻页前调用。
  void restoreScaleForPageDrag() {
    resetViewerTransformIfNeeded();
  }
}
