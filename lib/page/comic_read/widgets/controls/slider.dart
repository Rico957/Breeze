import 'dart:async';
import 'dart:ui';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zephyr/config/global/global_setting.dart';
import 'package:zephyr/i18n/strings.g.dart';
import 'package:zephyr/main.dart';
import 'package:zephyr/page/comic_read/controller/reader_column_scroll_handle.dart';
import 'package:zephyr/page/comic_read/provider/reader_image_size_provider.dart';
import 'package:zephyr/page/comic_read/provider/reader_interaction_providers.dart';
import 'package:zephyr/page/comic_read/provider/reader_seamless_provider.dart';
import 'package:zephyr/page/comic_read/widgets/layout/read_layout.dart';
import 'package:zephyr/provider/comic_read_preference_provider.dart';
import 'package:zephyr/ui/ui.dart';
import 'package:zephyr/util/context/context_extensions.dart';

class SliderWidget extends ConsumerStatefulWidget {
  final ReaderColumnScrollHandle columnScrollHandle;
  final PageController pageController;
  final int Function()? getCurrentChapterSlotCount;
  final int Function(int globalSlot)? mapGlobalToLocalSlot;
  final int Function(int localSlot)? mapLocalToGlobalSlot;
  final bool Function(int globalSlot)? isTransitionSlot;
  final String transitionLabel;
  final double Function(BuildContext context, int globalSlot)?
  estimateColumnOffset;

  const SliderWidget({
    super.key,
    required this.columnScrollHandle,
    required this.pageController,
    this.getCurrentChapterSlotCount,
    this.mapGlobalToLocalSlot,
    this.mapLocalToGlobalSlot,
    this.isTransitionSlot,
    this.transitionLabel = '',
    this.estimateColumnOffset,
  });

  @override
  ConsumerState<SliderWidget> createState() => _SliderWidgetState();
}

class _SliderWidgetState extends ConsumerState<SliderWidget> {
  Timer? _sliderIsRollingTimer; // 用来控制滚动隐藏组件的操作
  Timer? _comicRollingTimer; // 漫画本身是否在滚动
  Timer? _secondCorrectionTimer; // 滑块跳转后延迟二次校正
  OverlayEntry? _overlayEntry; // 用于存储 OverlayEntry
  int? _lastHapticStep;

  @override
  void dispose() {
    _sliderIsRollingTimer?.cancel();
    _comicRollingTimer?.cancel();
    _secondCorrectionTimer?.cancel();
    _overlayEntry?.remove();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.calm;
    return Expanded(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            height: 52,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              color: c.surface.withValues(alpha: 0.94),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: c.border),
              boxShadow: c.shadowMd,
            ),
            child: _SliderContents(configuration: widget, owner: this),
          ),
        ),
      ),
    );
  }

  void _showOverlayToast(String message) {
    final isNumeric = int.tryParse(message) != null;
    final fontSize = isNumeric ? 60.0 : 34.0;
    final c = context.calm;
    final baseStyle =
        Theme.of(context).textTheme.bodyMedium ?? const TextStyle();
    final textScaler = MediaQuery.textScalerOf(context);
    // 移除之前的 Overlay
    _overlayEntry?.remove();

    // 创建新的 OverlayEntry
    _overlayEntry = OverlayEntry(
      builder: (context) {
        return Stack(
          children: [
            Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 40.0,
                  vertical: 20.0,
                ),
                decoration: BoxDecoration(
                  color: c.surface.withValues(alpha: 0.92),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: c.border),
                  boxShadow: c.shadowMd,
                ),
                // OverlayEntry 挂在 Navigator 的 Overlay 上，没有 Material 祖先，
                // Text 会继承 MaterialApp 的兜底样式（monospace + 黄色双下划线）。
                // RichText 不读取 DefaultTextStyle，这里显式沿用主题字体。
                child: RichText(
                  text: TextSpan(
                    text: message,
                    style: TextStyle(
                      fontFamily: baseStyle.fontFamily,
                      fontFamilyFallback: baseStyle.fontFamilyFallback,
                      fontSize: fontSize,
                      fontWeight: FontWeight.w600,
                      color: c.text,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  textScaler: textScaler,
                  strutStyle: calmStrut(fontSize),
                  textHeightBehavior: kCalmTextHeightBehavior,
                ),
              ),
            ),
          ],
        );
      },
    );

    // 插入 Overlay
    Overlay.of(context).insert(_overlayEntry!);
  }

  double _resolveTopPadding(ReadSettingState readSetting) {
    if (!readSetting.comicReadTopContainer) return 0.0;
    final padding = MediaQuery.paddingOf(context);
    final viewPadding = MediaQuery.viewPaddingOf(context);
    return padding.top > 0 ? padding.top : viewPadding.top;
  }

  void _jumpColumnWithOffsetThenCorrection(
    int targetGlobalSlot,
    ReadSettingState readSetting,
  ) {
    widget.columnScrollHandle.clearScrollIndexCache();
    var jumpedByOffset = false;
    final scrollController = widget.columnScrollHandle.scrollController;
    if (scrollController.hasClients) {
      try {
        final estimate = widget.estimateColumnOffset;
        if (estimate != null) {
          final roughOffset = estimate(context, targetGlobalSlot);
          final position = scrollController.position;
          scrollController.jumpTo(
            roughOffset.clamp(
              position.minScrollExtent,
              position.maxScrollExtent,
            ),
          );
          jumpedByOffset = true;
        } else {
          final viewportWidth = MediaQuery.sizeOf(context).width;
          final contentWidth = getConstrainedImageWidth(
            containerWidth: viewportWidth,
            enableSidePadding: readSetting.sidePaddingEnabled,
            sidePaddingPercent: readSetting.sidePaddingPercent,
          );
          final layout = ref.read(readerSlotLayoutProvider);
          final imageSizeNotifier = ref.read(readerImageSizeProvider.notifier);
          if (!layout.isEmpty) {
            jumpedByOffset = widget.columnScrollHandle.jumpRoughToGlobalSlot(
              layout: layout,
              targetGlobalSlot: targetGlobalSlot,
              contentWidth: contentWidth,
              getSizeValue: imageSizeNotifier.getSizeValue,
              defaultHeight: imageSizeNotifier.defaultHeight,
              topPadding: _resolveTopPadding(readSetting),
              topOffset: getReaderTopOffset(context),
            );
          } else {
            final roughOffset = getOffset(
              context,
              ref,
              targetGlobalSlot,
              imageWidth: contentWidth,
            );
            final position = scrollController.position;
            scrollController.jumpTo(
              roughOffset.clamp(
                position.minScrollExtent,
                position.maxScrollExtent,
              ),
            );
            jumpedByOffset = true;
          }
        }
      } catch (e) {
        logger.e(e);
      }
    }

    if (!jumpedByOffset) {
      _jumpColumnWithSecondCorrection(targetGlobalSlot);
      return;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _jumpColumnWithSecondCorrection(targetGlobalSlot);
    });
  }

  void _jumpColumnWithSecondCorrection(int targetGlobalSlot) {
    void jumpNow() {
      final layout = ref.read(readerSlotLayoutProvider);
      unawaited(
        widget.columnScrollHandle.jumpPreciseToGlobalSlot(
          layout: layout,
          targetGlobalSlot: targetGlobalSlot,
          topOffset: getReaderTopOffset(context),
        ),
      );
    }

    jumpNow();
    _secondCorrectionTimer?.cancel();
    _secondCorrectionTimer = Timer(const Duration(milliseconds: 260), () {
      if (!mounted) return;
      final readMode = ref.readEffectiveReadMode();
      if (readMode != 0) return;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        try {
          jumpNow();
        } catch (e) {
          logger.e(e);
        }
      });
    });
  }
}

class _SliderContents extends ConsumerWidget {
  const _SliderContents({required this.configuration, required this.owner});

  final SliderWidget configuration;
  final _SliderWidgetState owner;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.calm;
    final progressNotifier = ref.read(readerProgressProvider.notifier);
    // 仅监听滑杆自身渲染真正依赖的派生/原子状态。
    final totalSlots = ref.watch(readerTotalSlotsProvider);
    final sliderValue = ref.watch(
      readerProgressProvider.select((state) => state.sliderValue),
    );
    final (readMode, doublePageMode, doublePageLeadingBlank) = ref.watch(
      effectiveReadSettingProvider.select(
        (s) => (s.readMode, s.doublePageMode, s.doublePageLeadingBlank),
      ),
    );
    final chapterRange = ref.watch(readerChapterSlotRangeProvider);
    final seamless = ref.read(readerSeamlessProvider.notifier);
    final seamlessEnabled = seamless.isSeamlessEnabled;

    final isRtl = isReverseRowReadMode(readMode);
    final globalMaxValue = totalSlots > 0 ? totalSlots.toDouble() - 1 : 0;
    final safeGlobalSliderValue = sliderValue
        .clamp(0.0, globalMaxValue)
        .toDouble();

    final currentChapterSlotCount =
        configuration.getCurrentChapterSlotCount?.call() ??
        (seamlessEnabled && chapterRange.slotCount > 0
            ? chapterRange.slotCount
            : totalSlots);
    final localMaxValue = currentChapterSlotCount > 0
        ? currentChapterSlotCount.toDouble() - 1
        : 0.0;

    int mapGlobalToLocal(int globalSlot) {
      if (configuration.mapGlobalToLocalSlot != null) {
        return configuration.mapGlobalToLocalSlot!(globalSlot);
      }
      if (!seamlessEnabled || chapterRange.slotCount <= 0) return globalSlot;
      final maxLocal = (chapterRange.slotCount - 1).clamp(0, 999999);
      return (globalSlot - chapterRange.startSlot).clamp(0, maxLocal);
    }

    int mapLocalToGlobal(int localSlot) {
      if (configuration.mapLocalToGlobalSlot != null) {
        return configuration.mapLocalToGlobalSlot!(localSlot);
      }
      if (!seamlessEnabled || chapterRange.slotCount <= 0) return localSlot;
      final maxLocal = (chapterRange.slotCount - 1).clamp(0, 999999);
      return chapterRange.startSlot + localSlot.clamp(0, maxLocal);
    }

    bool checkTransitionSlot(int globalSlot) {
      if (configuration.isTransitionSlot != null) {
        return configuration.isTransitionSlot!(globalSlot);
      }
      if (!seamlessEnabled) return false;
      return ref.read(readerSlotLayoutProvider).isTransitionSlot(globalSlot);
    }

    final mappedLocalSliderValue = mapGlobalToLocal(
      safeGlobalSliderValue.round(),
    );
    final safeSliderValue = mappedLocalSliderValue.toDouble().clamp(
      0.0,
      localMaxValue,
    );

    final insertLeadingBlank = doublePageMode && doublePageLeadingBlank;
    final sliderDisplayPage = getDisplayPageNumber(
      slotIndex: safeSliderValue.round(),
      enableDoublePage: doublePageMode,
      insertLeadingBlank: insertLeadingBlank,
    );
    final currentGlobalSlot = safeGlobalSliderValue.round();
    final isCurrentTransitionSlot = checkTransitionSlot(currentGlobalSlot);
    final effectiveTransitionLabel = configuration.transitionLabel.isEmpty
        ? t.reader.chapterTransition
        : configuration.transitionLabel;
    final sliderLabelText = isCurrentTransitionSlot
        ? effectiveTransitionLabel
        : sliderDisplayPage.toString();

    if (safeGlobalSliderValue != sliderValue) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!owner.mounted) return;
        progressNotifier.updateSliderChanged(safeGlobalSliderValue);
      });
    }

    // 从右到左阅读时反转滑杆：起始页落在右侧，拖动方向与翻页方向一致。
    final slider = Slider(
      value: safeSliderValue,
      min: 0,
      max: localMaxValue,
      divisions: localMaxValue > 0 ? localMaxValue.toInt() : null,
      label: sliderLabelText,
      onChangeStart: (value) {
        owner._lastHapticStep = value.round();
      },
      onChanged: (double newValue) {
        final clampedLocalValue = newValue.clamp(0.0, localMaxValue);
        final currentStep = clampedLocalValue.round();
        final targetGlobalSlot = mapLocalToGlobal(currentStep);
        final targetGlobalValue = targetGlobalSlot.toDouble();
        if (owner._lastHapticStep != currentStep) {
          HapticFeedback.selectionClick();
          owner._lastHapticStep = currentStep;
        }
        if (sliderValue != targetGlobalValue) {
          progressNotifier.updateSliderChanged(targetGlobalValue);
        }
        progressNotifier.updateIsComicRolling(true);
        owner._sliderIsRollingTimer?.cancel();
        final displayPage = getDisplayPageNumber(
          slotIndex: currentStep,
          enableDoublePage: doublePageMode,
          insertLeadingBlank: insertLeadingBlank,
        );
        final toastMessage = checkTransitionSlot(targetGlobalSlot)
            ? effectiveTransitionLabel
            : displayPage.toString();
        owner._showOverlayToast(toastMessage);
        owner._sliderIsRollingTimer = Timer(
          const Duration(milliseconds: 300),
          () {
            if (!owner.mounted) return;
            progressNotifier.updateSliderRolling(true);
            progressNotifier.updateIsComicRolling(true);
            owner._comicRollingTimer = Timer(
              const Duration(milliseconds: 350),
              () {
                if (!owner.mounted) return;
                progressNotifier.updateSliderRolling(false);
                progressNotifier.updateIsComicRolling(false);
                owner._overlayEntry?.remove();
                owner._overlayEntry = null;
              },
            );
            final effectiveReadSetting = ref.readEffectiveReadSetting();
            try {
              if (effectiveReadSetting.readMode == 0) {
                owner._jumpColumnWithOffsetThenCorrection(
                  targetGlobalSlot,
                  effectiveReadSetting,
                );
              } else {
                configuration.pageController.jumpToPage(targetGlobalSlot);
              }
            } catch (e) {
              logger.e(e);
            }
          },
        );
      },
      onChangeEnd: (_) {
        owner._lastHapticStep = null;
      },
    );
    return SliderTheme(
      data: SliderTheme.of(context).copyWith(
        trackHeight: 6,
        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
        overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
        activeTrackColor: c.accent,
        inactiveTrackColor: c.surface2,
        thumbColor: c.accent,
        overlayColor: c.accentSoft,
        valueIndicatorColor: c.surface,
        valueIndicatorTextStyle: TextStyle(
          color: c.text,
          fontWeight: FontWeight.w600,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
        showValueIndicator: ShowValueIndicator.never,
      ),
      child: isRtl
          ? Directionality(textDirection: TextDirection.rtl, child: slider)
          : slider,
    );
  }
}

double getOffset(
  BuildContext context,
  WidgetRef ref,
  int index, {
  double? imageWidth,
}) {
  final imageSizeState = ref.read(readerImageSizeProvider);
  final targetListIndex = index;

  double targetItemStartY = 0;
  for (int i = 0; i < targetListIndex; i++) {
    final cachedSize = imageSizeState.getSizeValue(i);
    if (imageWidth != null &&
        cachedSize.width > 0 &&
        cachedSize.height > 0 &&
        (cachedSize.width - imageWidth).abs() >= 0.1) {
      final aspectRatio = cachedSize.height / cachedSize.width;
      targetItemStartY += imageWidth * aspectRatio;
    } else {
      targetItemStartY += cachedSize.height;
    }
  }

  double finalOffset = targetItemStartY - context.statusBarHeight;
  if (finalOffset < 0) {
    finalOffset = 0;
  }

  return finalOffset;
}
