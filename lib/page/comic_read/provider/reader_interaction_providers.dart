import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:zephyr/page/comic_read/provider/reader_seamless_provider.dart';

part 'reader_interaction_providers.freezed.dart';
part 'reader_interaction_providers.g.dart';

/// 阅读进度与滚动联动状态（强内聚：当前槽位 + 滑块值 + 滚动中标志）。
///
/// 不再冗余存放 `totalSlots`（直接读取派生 `readerTotalSlotsProvider`），
/// 也不再把菜单、全屏、自动阅读暂停、缩放锁等无关状态混在同一个大对象里。
@freezed
abstract class ReaderProgressState with _$ReaderProgressState {
  const factory ReaderProgressState({
    @Default(0) int currentSlot,
    @Default(0.0) double sliderValue,
    @Default(false) bool isSliderRolling,
    @Default(false) bool isComicRolling,
  }) = _ReaderProgressState;
}

@Riverpod(keepAlive: true, dependencies: [readerTotalSlots])
class ReaderProgress extends _$ReaderProgress {
  ReaderProgress([this.initialState = const ReaderProgressState()]);

  final ReaderProgressState initialState;

  @override
  ReaderProgressState build() => initialState;

  /// 当前状态快照，供周期性落盘等无 `WidgetRef` 回调读取。
  ReaderProgressState get currentState => state;

  /// 更新当前全局槽位；非拖动滑块时自动同步滑块进度。
  void updateCurrentSlot(int index) {
    if (state.currentSlot == index) return;

    double newSliderValue = state.sliderValue;
    final totalSlots = ref.read(readerTotalSlotsProvider);
    if (!state.isSliderRolling && totalSlots > 0) {
      final maxIndex = (totalSlots - 1).clamp(0, 999999);
      newSliderValue = index.clamp(0, maxIndex).toDouble();
    }

    state = state.copyWith(currentSlot: index, sliderValue: newSliderValue);
  }

  /// 原子更新跳转后的槽位与滑块进度，避免连续两次通知。
  void jumpToSlot(int slot) {
    final slider = slot.toDouble();
    if (state.currentSlot == slot && state.sliderValue == slider) return;
    state = state.copyWith(currentSlot: slot, sliderValue: slider);
  }

  void updateSliderChanged(double value) {
    if (state.sliderValue == value) return;
    state = state.copyWith(sliderValue: value);
  }

  void updateSliderRolling(bool rolling) {
    if (state.isSliderRolling == rolling) return;
    state = state.copyWith(isSliderRolling: rolling);
  }

  void updateIsComicRolling(bool rolling) {
    if (state.isComicRolling == rolling) return;
    state = state.copyWith(isComicRolling: rolling);
  }
}

/// 顶/底菜单栏显隐（原子 Provider，组件直接 `ref.watch(readerMenuVisibleProvider)`）。
@Riverpod(keepAlive: true)
class ReaderMenuVisible extends _$ReaderMenuVisible {
  ReaderMenuVisible([this.initialVisible = true]);

  final bool initialVisible;

  @override
  bool build() => initialVisible;

  void toggle() => state = !state;

  void setVisible(bool visible) {
    if (state == visible) return;
    state = visible;
  }
}

/// 桌面端全屏态（原子 Provider，仅 AppBar 全屏图标监听）。
@Riverpod(keepAlive: true)
class ReaderDesktopFullscreen extends _$ReaderDesktopFullscreen {
  @override
  bool build() => false;

  void setFullscreen(bool isFullscreen) {
    if (state == isFullscreen) return;
    state = isFullscreen;
  }
}

/// 自动阅读手动暂停态（原子 Provider，仅自动阅读悬浮按钮监听）。
@Riverpod(keepAlive: true)
class ReaderAutoReadPaused extends _$ReaderAutoReadPaused {
  @override
  bool build() => false;

  void setPaused(bool paused) {
    if (state == paused) return;
    state = paused;
  }
}

/// 缩放、多指锁滚动、桌面 Ctrl 缩放态（手势交互子域）。
typedef ReaderZoomSnapshot = ({
  bool isZoomed,
  bool isScrollLocked,
  bool isCtrlPressed,
});

@Riverpod(keepAlive: true)
class ReaderZoomState extends _$ReaderZoomState {
  ReaderZoomState([
    this.initialState = (
      isZoomed: false,
      isScrollLocked: false,
      isCtrlPressed: false,
    ),
  ]);

  final ReaderZoomSnapshot initialState;

  @override
  ReaderZoomSnapshot build() => initialState;

  void setZoomed(bool isZoomed) {
    if (state.isZoomed == isZoomed) return;
    state = (
      isZoomed: isZoomed,
      isScrollLocked: state.isScrollLocked,
      isCtrlPressed: state.isCtrlPressed,
    );
  }

  void setScrollLocked(bool locked) {
    if (state.isScrollLocked == locked) return;
    state = (
      isZoomed: state.isZoomed,
      isScrollLocked: locked,
      isCtrlPressed: state.isCtrlPressed,
    );
  }

  void setCtrlPressed(bool pressed) {
    if (state.isCtrlPressed == pressed) return;
    state = (
      isZoomed: state.isZoomed,
      isScrollLocked: state.isScrollLocked,
      isCtrlPressed: pressed,
    );
  }
}

/// 智能高清模式下的单图按需派生 Provider（autoDispose family）。
///
/// 未放大时直接短路返回 `false`，绝不订阅 `currentSlot`；
/// 正常滚动翻页时所有已挂载图片 0 次重建。
@Riverpod(dependencies: [ReaderZoomState, ReaderProgress])
bool readerShouldUpgradeImage(
  Ref ref, {
  required int slotIndex,
  required bool isColumn,
}) {
  final isZoomed = ref.watch(
    readerZoomStateProvider.select((state) => state.isZoomed),
  );
  if (!isZoomed) return false;
  return ref.watch(
    readerProgressProvider.select(
      (state) => isColumn
          ? (state.currentSlot - slotIndex).abs() <= 1
          : state.currentSlot == slotIndex,
    ),
  );
}

/// 横向墨水屏遮罩用的“当前页是否为本槽位”按需 family Provider（autoDispose）。
@Riverpod(dependencies: [ReaderProgress])
bool readerIsActiveRowSlot(Ref ref, int slotIndex) {
  return ref.watch(
    readerProgressProvider.select((state) => state.currentSlot == slotIndex),
  );
}
