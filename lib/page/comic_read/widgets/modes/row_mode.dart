import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zephyr/config/global/global_setting.dart';
import 'package:zephyr/i18n/strings.g.dart';
import 'package:zephyr/main.dart';
import 'package:zephyr/page/comic_read/controller/reader_volume_controller.dart';
import 'package:zephyr/page/comic_read/method/jump_chapter.dart';
import 'package:zephyr/page/comic_read/provider/reader_interaction_providers.dart';
import 'package:zephyr/page/comic_read/provider/reader_seamless_provider.dart';
import 'package:zephyr/page/comic_read/widgets/dialogs/button_dialog.dart';
import 'package:zephyr/page/comic_read/widgets/layout/read_layout.dart';
import 'package:zephyr/page/comic_read/widgets/modes/read_mode_slot_builder.dart';
import 'package:zephyr/page/comic_read/widgets/modes/read_mode_transition_style.dart';
import 'package:zephyr/page/comic_read/widgets/modes/read_mode_utils.dart';
import 'package:zephyr/provider/comic_read_preference_provider.dart';
import 'package:zephyr/provider/global_setting_provider.dart';
import 'package:zephyr/service/download/reader_activity_gate.dart';
import 'package:zephyr/util/context/context_extensions.dart';

class RowModeWidget extends ConsumerStatefulWidget {
  final String comicId;
  final PageController pageController;
  final VoidCallback? onPageDragStart;
  final String from;
  final JumpChapter jumpChapter;
  final ReaderVolumeController volumeController;
  final ValueChanged<int> onGlobalSlotChanged;
  final ValueChanged<bool>? onUserScrollActiveChanged;
  final Future<void> Function()? onEdgePrevious;
  final Future<void> Function()? onEdgeNext;
  final ValueChanged<int> onTransitionAction;
  final bool Function()? shouldIgnoreSlotSync;

  const RowModeWidget({
    super.key,
    required this.comicId,
    required this.pageController,
    this.onPageDragStart,
    required this.from,
    required this.jumpChapter,
    required this.volumeController,
    required this.onGlobalSlotChanged,
    this.onUserScrollActiveChanged,
    this.onEdgePrevious,
    this.onEdgeNext,
    required this.onTransitionAction,
    this.shouldIgnoreSlotSync,
  });

  @override
  ConsumerState<RowModeWidget> createState() => _RowModeWidgetState();
}

class _RowModeWidgetState extends ConsumerState<RowModeWidget> {
  Timer? _pageChangedTimer;
  bool isJumping = false;

  @override
  void dispose() {
    _pageChangedTimer?.cancel();
    widget.onUserScrollActiveChanged?.call(false);
    ReaderActivityGate.instance.setScrolling(false);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // 仅监听横向分页排版相关的阅读设置字段。
    final rowConfig = ref.watch(
      effectiveReadSettingProvider.select(
        (s) => (
          readMode: s.readMode,
          doublePageSeamless: s.doublePageSeamless,
          sidePaddingEnabled: s.sidePaddingEnabled,
          sidePaddingPercent: s.sidePaddingPercent,
          bgMode: s.readerBackgroundMode,
        ),
      ),
    );
    final isScrollLocked = ref.watch(
      readerZoomStateProvider.select((s) => s.isScrollLocked),
    );
    final removeScrollBounce = ref.watch(
      globalSettingNotifierProvider.select(
        (state) => state.eInkSetting.shouldRemoveScrollBounce,
      ),
    );
    final layout = ref.watch(readerSlotLayoutProvider);
    final seamless = ref.read(readerSeamlessProvider.notifier);
    final boundary = ref.watch(readerBoundaryCapabilityProvider);
    final havePrev = seamless.isSeamlessEnabled
        ? boundary.canLoadPrev
        : widget.jumpChapter.havePrev;
    final haveNext = seamless.isSeamlessEnabled
        ? boundary.canLoadNext
        : widget.jumpChapter.haveNext;

    final scrollPhysics = isScrollLocked
        ? const NeverScrollableScrollPhysics()
        : removeScrollBounce
        ? const ClampingScrollPhysics()
        : const BouncingScrollPhysics();

    final isDoublePage = layout.enableDoublePage;
    final entries = layout.entries;
    final doublePageSlots = layout.doublePageSlots;
    final slotCount = layout.totalSlots;
    final backgroundColor = ReadSettingState(
      readerBackgroundMode: rowConfig.bgMode,
    ).resolveReaderBackgroundColor(Theme.of(context).brightness);
    final jumpChapter = widget.jumpChapter;
    const offset = 4;
    const transitionStyle = ReadModeTransitionStyle.row;

    return NotificationListener<ScrollNotification>(
      onNotification: (ScrollNotification notification) {
        if (notification is ScrollStartNotification &&
            notification.dragDetails != null) {
          widget.onUserScrollActiveChanged?.call(true);
          ReaderActivityGate.instance.setScrolling(true);
          widget.onPageDragStart?.call();
        } else if (notification is ScrollEndNotification) {
          widget.onUserScrollActiveChanged?.call(false);
          ReaderActivityGate.instance.setScrolling(false);
        }

        void jumpToPrev() {
          isJumping = true;
          if (widget.onEdgePrevious != null) {
            widget.onEdgePrevious!().whenComplete(() {
              isJumping = false;
            });
            return;
          }
          logger.d('👋 检测到在第一页尝试获取【上一话】 (Overscroll Start)');
          buttonDialog(
            context,
            t.reader.jumpToChapterTitle,
            t.reader.jumpToChapterMessage(chapter: t.reader.previousChapter),
          ).then((value) {
            if (value && context.mounted) {
              jumpChapter.jumpToChapter(context, true);
            }
            isJumping = false;
          });
        }

        void jumpToNext() {
          isJumping = true;
          if (widget.onEdgeNext != null) {
            widget.onEdgeNext!().whenComplete(() {
              isJumping = false;
            });
            return;
          }
          logger.d('🛑 检测到在最后一页尝试获取【下一话】 (Overscroll End)');
          buttonDialog(
            context,
            t.reader.jumpToChapterTitle,
            t.reader.jumpToChapterMessage(chapter: t.reader.nextChapter),
          ).then((value) {
            if (value && context.mounted) {
              jumpChapter.jumpToChapter(context, false);
            }
            isJumping = false;
          });
        }

        if (notification is ScrollUpdateNotification && !isJumping) {
          final metrics = notification.metrics;
          final currentPixels = metrics.pixels;
          final maxPixels = metrics.maxScrollExtent;

          if (currentPixels < 0) {
            if (currentPixels < -context.screenWidth / offset && havePrev) {
              jumpToPrev();
            }
          }

          if (currentPixels > maxPixels) {
            if (currentPixels > maxPixels + context.screenWidth / offset &&
                haveNext) {
              jumpToNext();
            }
          }
        }

        return false;
      },
      child: PageView.custom(
        physics: scrollPhysics,
        reverse: isReverseRowReadMode(rowConfig.readMode),
        controller: widget.pageController,
        onPageChanged: (page) {
          if (ref.read(readerProgressProvider).isSliderRolling) {
            _pageChangedTimer?.cancel();
            _pageChangedTimer = Timer(const Duration(milliseconds: 100), () {
              if (mounted) _onPageChanged(page);
            });
          } else {
            _onPageChanged(page);
          }
        },
        childrenDelegate: SliverChildBuilderDelegate(
          (context, index) {
            return LayoutBuilder(
              builder: (context, constraints) {
                final pageWidth = constraints.maxWidth;
                final contentWidth = getConstrainedImageWidth(
                  containerWidth: pageWidth,
                  enableSidePadding: rowConfig.sidePaddingEnabled,
                  sidePaddingPercent: rowConfig.sidePaddingPercent,
                );

                return buildReadModeSlot(
                  context: context,
                  slotIndex: index,
                  singleItem: isDoublePage
                      ? null
                      : ReadModeSlotItem(
                          entryIndex: index,
                          entry: entries[index],
                        ),
                  doublePageSlot: isDoublePage ? doublePageSlots[index] : null,
                  axis: ReadModeAxis.row,
                  containerWidth: pageWidth,
                  contentWidth: contentWidth,
                  backgroundColor: backgroundColor,
                  isRtl: isReverseRowReadMode(rowConfig.readMode),
                  comicId: widget.comicId,
                  from: widget.from,
                  onTransitionAction: widget.onTransitionAction,
                  transitionStyle: transitionStyle,
                  seamlessDoublePage:
                      isDoublePage && rowConfig.doublePageSeamless,
                );
              },
            );
          },
          childCount: slotCount,
          addAutomaticKeepAlives: true,
          addRepaintBoundaries: true,
        ),
        scrollDirection: Axis.horizontal,
        pageSnapping: true,
        allowImplicitScrolling: true,
        restorationId: null,
        clipBehavior: Clip.none,
        hitTestBehavior: HitTestBehavior.opaque,
        scrollBehavior: const MaterialScrollBehavior(),
        padEnds: true,
      ),
    );
  }

  void _onPageChanged(int page) {
    if (widget.shouldIgnoreSlotSync?.call() ?? false) return;
    final progressNotifier = ref.read(readerProgressProvider.notifier);
    progressNotifier.updateCurrentSlot(page);
    widget.onGlobalSlotChanged(page);
    final progress = ref.read(readerProgressProvider);
    if (!progress.isComicRolling) {
      final totalSlots = ref.read(readerTotalSlotsProvider);
      final maxIndex = (totalSlots - 1).clamp(0, double.maxFinite.toInt());
      progressNotifier.updateSliderChanged(
        progress.currentSlot.clamp(0, maxIndex).toDouble(),
      );
      ref.read(readerMenuVisibleProvider.notifier).setVisible(false);
      widget.volumeController.enableInterception();
    }
  }
}
