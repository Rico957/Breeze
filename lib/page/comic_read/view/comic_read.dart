import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zephyr/config/global/global_setting.dart';
import 'package:zephyr/page/comic_read/controller/controller.dart';
import 'package:zephyr/page/comic_read/controller/reader_image_prefetch_controller.dart';
import 'package:zephyr/page/comic_read/controller/reader_orientation_controller.dart';
import 'package:zephyr/page/comic_read/method/jump_chapter.dart';
import 'package:zephyr/page/comic_read/method/prefetch_image_sizes.dart';
import 'package:zephyr/page/comic_read/model/normal_comic_ep_info.dart';
import 'package:zephyr/page/comic_read/provider/reader_providers.dart';
import 'package:zephyr/page/comic_read/type/chapter_extern.dart';
import 'package:zephyr/page/comic_read/widgets/chrome/app_bar.dart';
import 'package:zephyr/page/comic_read/widgets/chrome/bottom.dart';
import 'package:zephyr/page/comic_read/widgets/controls/auto_read_control.dart';
import 'package:zephyr/page/comic_read/widgets/controls/eink_refresh_control.dart';
import 'package:zephyr/page/comic_read/widgets/controls/slider.dart';
import 'package:zephyr/page/comic_read/widgets/feedback/error.dart';
import 'package:zephyr/page/comic_read/widgets/layout/read_layout.dart';
import 'package:zephyr/page/comic_read/widgets/modes/reader_interactive_canvas.dart';
import 'package:zephyr/page/comic_read/widgets/overlay/page_count.dart';
import 'package:zephyr/page/comic_read/widgets/success/comic_read_success_widget.dart';
import 'package:zephyr/platform/eink/eink_refresh.dart';
import 'package:zephyr/provider/comic_read_preference_provider.dart';
import 'package:zephyr/provider/global_setting_provider.dart';
import 'package:zephyr/service/download/reader_activity_gate.dart';
import 'package:zephyr/type/enum.dart';
import 'package:zephyr/ui/components/calm_scroll.dart';
import 'package:zephyr/util/context/context_extensions.dart';
import 'package:zephyr/util/device/responsive.dart';
import 'package:zephyr/util/ohos/platform.dart';
import 'package:zephyr/util/platform/platform_compat.dart';

@RoutePage()
class ComicReadPage extends StatefulWidget {
  final String comicId;
  final int order;
  final String chapterId;
  final String requestId;
  final String storageChapterId;
  final String logicalKey;
  final ChapterExtern chapterExtern;
  final int epsNumber;
  final String from;
  final ComicEntryType type;
  final dynamic comicInfo;
  final void Function(String)? onHistorySummaryChanged;

  const ComicReadPage({
    super.key,
    required this.comicId,
    required this.order,
    this.chapterId = '',
    this.requestId = '',
    this.storageChapterId = '',
    this.logicalKey = '',
    this.chapterExtern = const <String, dynamic>{},
    required this.epsNumber,
    required this.from,
    this.onHistorySummaryChanged,
    required this.type,
    required this.comicInfo,
  });

  @override
  State<ComicReadPage> createState() => _ComicReadPageState();
}

class _ComicReadPageState extends State<ComicReadPage> {
  late final ReaderSessionConfig _config;

  static double _resolveInitialViewportWidth() {
    final views = WidgetsBinding.instance.platformDispatcher.views;
    if (views.isEmpty) return 400.0;
    final view = views.first;
    final dpr = view.devicePixelRatio;
    if (dpr <= 0 || view.physicalSize.width <= 0) return 400.0;
    return view.physicalSize.width / dpr;
  }

  @override
  void initState() {
    super.initState();
    _config = ReaderSessionConfig(
      comicId: widget.comicId,
      initialOrder: widget.order,
      chapterId: widget.chapterId,
      requestId: widget.requestId,
      storageChapterId: widget.storageChapterId,
      logicalKey: widget.logicalKey,
      chapterExtern: widget.chapterExtern,
      epsNumber: widget.epsNumber,
      from: widget.from,
      type: widget.type,
      comicInfo: widget.comicInfo,
      onHistorySummaryChanged: widget.onHistorySummaryChanged,
      initialViewportWidth: _resolveInitialViewportWidth(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ProviderScope(
      overrides: buildReaderScopeOverrides(_config),
      child: _ComicReadView(config: _config),
    );
  }
}

class _ComicReadView extends ConsumerStatefulWidget {
  const _ComicReadView({required this.config});

  final ReaderSessionConfig config;

  @override
  ConsumerState<_ComicReadView> createState() => _ComicReadViewState();
}

class _ComicReadViewState extends ConsumerState<_ComicReadView>
    with WidgetsBindingObserver {
  ReaderSessionConfig get _config => widget.config;

  final _pageController = PageController(initialPage: 0);
  final _scrollController = CalmScrollController();
  late final ReaderColumnScrollHandle _columnScrollHandle;
  final _transformationController = TransformationController();
  final _imagePrefetchController = ReaderImagePrefetchController();

  late JumpChapter _jumpChapter;
  late final ReaderActionController _actionController;
  late final ReaderVolumeController _volumeController;
  late final ReaderHistoryController _historyController;
  late final ReaderAutoReadController _autoReadController;
  late final ReaderSystemUiController _systemUiController;
  late final ReaderLifecycleController _lifecycleController;
  late final ReaderOrientationController _orientationController;
  late final ReaderInputController _inputController;

  NormalComicEpInfo _lastKnownEpInfo = NormalComicEpInfo();
  ReadSettingState? _lastEffectiveReadSetting;
  final Set<int> _prefetchedSizeChapterOrders = <int>{};

  bool _suppressViewportSlotSync = false;
  int _slotSyncGeneration = 0;
  bool _lastLandscape = false;
  int _einkLastSlot = -1;
  int _einkTurnCount = 0;
  bool _isUserScrollActive = false;
  bool _isDisposed = false;
  bool _isHistoryReady = false;
  int _lastKnownStoredPageIndex = 1;

  bool get _isDesktopPlatform =>
      !kIsWeb &&
      (BreezePlatform.isWindows ||
          BreezePlatform.isLinux ||
          BreezePlatform.isMacOS);

  bool get _isMobilePlatform =>
      !kIsWeb && (BreezePlatform.isAndroid || BreezePlatform.isIOS);

  bool get _supportsVolumeInterception =>
      !kIsWeb && (BreezePlatform.isAndroid || isOhos);

  @override
  void initState() {
    super.initState();
    ReaderActivityGate.instance.enterReader();
    _columnScrollHandle = ReaderColumnScrollHandle(
      scrollController: _scrollController,
    );

    // 绑定本漫独立阅读设置，供有效值计算使用。
    ref
        .read(comicReadPreferenceNotifierProvider.notifier)
        .bind(_config.from, _config.comicId);

    _lastLandscape = isLandscapeWithOutContext();
    _syncAutoDoublePageOnEntry();

    _autoReadController = ReaderAutoReadController(
      onPausedChanged: (paused) {
        if (!mounted || _isDisposed) return;
        ref.read(readerAutoReadPausedProvider.notifier).setPaused(paused);
      },
    );
    _systemUiController = ReaderSystemUiController();
    _volumeController = ReaderVolumeController()..listen();
    _orientationController = ReaderOrientationController();

    _initHistoryController();
    _initLifecycleController();
    _initInputAndActionControllers();
    _initJumpChapter();

    WidgetsBinding.instance.addObserver(this);
    _lifecycleController.init();
    unawaited(
      _orientationController.setLandscape(
        ref.read(globalSettingNotifierProvider).readSetting.landscapeReader,
      ),
    );
  }

  @override
  void didUpdateWidget(covariant _ComicReadView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.config.from != _config.from ||
        oldWidget.config.comicId != _config.comicId) {
      ref
          .read(comicReadPreferenceNotifierProvider.notifier)
          .bind(_config.from, _config.comicId);
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    ReaderActivityGate.instance.exitReader();
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_lifecycleController.dispose());
    _inputController.dispose();
    _imagePrefetchController.dispose();
    _volumeController.dispose();
    _pageController.dispose();
    _scrollController.dispose();
    _transformationController.dispose();
    unawaited(_orientationController.restorePortrait());
    try {
      ref.read(comicReadPreferenceNotifierProvider.notifier).unbind();
    } catch (_) {}
    super.dispose();
  }

  // ==================== 控制器接线 ====================

  void _initHistoryController() {
    // 周期性保存的回调可能在 widget 卸载后仍被触发一次。
    // 这里只捕获 keepAlive 的设置 notifier 与安全快照，不碰 BuildContext / WidgetRef。
    final comicReadNotifier = ref.read(
      comicReadPreferenceNotifierProvider.notifier,
    );
    final progressNotifier = ref.read(readerProgressProvider.notifier);
    final seamlessNotifier = ref.read(readerSeamlessProvider.notifier);

    ReadSettingState readEffectiveSetting() =>
        ComicReadPreferenceService.resolveEffective(
          GlobalSettingStore.instance.state.readSetting,
          comicReadNotifier.currentState.override,
        );

    _historyController = ReaderHistoryController(
      comicId: _config.comicId,
      order: _config.initialOrder,
      from: _config.from,
      comicInfo: _config.comicInfo,
      onHistorySummaryChanged: _config.onHistorySummaryChanged,
      readEffectiveSetting: readEffectiveSetting,
      getStoredPageIndex: () {
        if (_isDisposed || !mounted) return _lastKnownStoredPageIndex;
        final setting = readEffectiveSetting();
        final globalSlotIndex = progressNotifier.currentState.currentSlot;
        final slotIndex = seamlessNotifier.isSeamlessEnabled
            ? seamlessNotifier.mapGlobalToLocalSlot(globalSlotIndex)
            : globalSlotIndex;
        final enableDoublePage = setting.doublePageMode;
        final stored = getStoredHistoryPageIndex(
          slotIndex: slotIndex,
          enableDoublePage: enableDoublePage,
          insertLeadingBlank:
              enableDoublePage && setting.doublePageLeadingBlank,
        );
        _lastKnownStoredPageIndex = stored;
        return stored;
      },
      getCurrentChapterOrder: () => _jumpChapter.order,
      getEpInfo: () => _lastKnownEpInfo,
      isHistoryEntry: () => _config.isHistoryEntry,
      jumpToGlobalSlot: (target) => _jumpToGlobalSlot(target),
    );
    unawaited(_initHistory());
  }

  Future<void> _initHistory() async {
    try {
      await _historyController.init();
    } catch (_) {}
    if (!mounted || _isDisposed) return;
    final loaded = ref.read(readerInitialChapterProvider).asData?.value;
    if (loaded != null && !_lifecycleController.hasBootstrappedReadState) {
      _onInitialChapterReady(loaded);
    }
    setState(() {
      _isHistoryReady = true;
    });
  }

  void _initLifecycleController() {
    _lifecycleController = ReaderLifecycleController(
      context: context,
      ref: ref,
      systemUiController: _systemUiController,
      volumeController: _volumeController,
      autoReadController: _autoReadController,
      historyController: _historyController,
      onSyncSystemUi: ({force = false}) => _syncSystemUi(force: force),
      isDesktopPlatform: () => _isDesktopPlatform,
    );
  }

  void _initInputAndActionControllers() {
    _inputController = ReaderInputController(
      ref: ref,
      context: context,
      pageController: _pageController,
      scrollController: _scrollController,
      transformationController: _transformationController,
      onToggleMenu: _toggleVisibility,
      onToggleDesktopFullscreen: _lifecycleController.toggleDesktopFullscreen,
    );
    _actionController = ReaderActionController(
      context: context,
      ref: ref,
      scrollController: _scrollController,
      pageController: _pageController,
      onBeforeTurnPage: _inputController.restoreScaleBeforeTurnPage,
      isUserScrolling: () =>
          _isUserScrollActive || _inputController.isUserInteracting,
    );
    _volumeController.setActionController(_actionController);
    _inputController.setActionController(_actionController);
    _inputController.init();
  }

  void _initJumpChapter() {
    _jumpChapter = JumpChapter.create(
      _config.type,
      ref.read(readerMenuVisibleProvider),
      _config.comicInfo,
      _config.initialOrder,
      _config.chapterId,
      _config.requestId,
      _config.storageChapterId,
      _config.logicalKey,
      Map<String, dynamic>.from(_config.chapterExtern),
      _config.epsNumber,
      _config.comicId,
      _config.from,
      onHistorySummaryChanged: _config.onHistorySummaryChanged,
    );
  }

  // ==================== 副作用监听（只处理平台/视图级副作用） ====================

  void _registerListeners() {
    // 1. 首章加载完成：Provider 依赖图已自动完成图片尺寸水合与半无缝初始化，
    //    这里只触发一次性的视图/历史/预取副作用。
    ref.listen<AsyncValue<LoadedInitialChapter?>>(
      readerInitialChapterProvider,
      (previous, next) {
        final loaded = next.asData?.value;
        if (loaded != null &&
            _isHistoryReady &&
            !_lifecycleController.hasBootstrappedReadState) {
          _onInitialChapterReady(loaded);
        }
      },
    );

    // 2. 无缝切章 / 新章加载：同步 JumpChapter 上下文并预解析新章本地图片尺寸。
    ref.listen<SeamlessChapter?>(readerCurrentChapterProvider, (
      previous,
      chapter,
    ) {
      if (chapter == null) return;
      _lastKnownEpInfo = chapter.epInfo;
      if (chapter.order != _jumpChapter.order) {
        _syncJumpChapterState(order: chapter.order);
      }
    });
    ref.listen<int>(
      readerSeamlessProvider.select((s) => s.loadedChapters.length),
      (previous, nextLength) {
        if (nextLength <= 0 || !mounted) return;
        for (final chapter in ref.read(readerSeamlessProvider).loadedChapters) {
          _prefetchChapterSizesOnce(chapter.epInfo, chapter.order);
        }
      },
    );

    // 3. 菜单显隐 & 音量键/状态栏设置：联动系统栏与按键拦截。
    ref.listen<bool>(readerMenuVisibleProvider, (_, isMenuVisible) {
      _syncVolumeInterception();
      unawaited(_applySystemUiVisibility(isMenuVisible));
    });
    ref.listen<bool>(
      effectiveReadSettingProvider.select((s) => s.volumeKeyPageTurn),
      (_, _) => _syncVolumeInterception(),
    );
    ref.listen<bool>(
      effectiveReadSettingProvider.select((s) => s.showStatusBar),
      (_, _) => _syncSystemUi(force: true),
    );

    // 4. 自动阅读配置变化：驱动定时器/帧回调。
    ref.listen(
      effectiveReadSettingProvider.select(
        (s) => (
          s.autoScroll,
          s.readMode,
          s.autoScrollSmooth,
          s.autoScrollColumnIntervalMs,
          s.autoScrollPageIntervalMs,
        ),
      ),
      (_, _) => _syncAutoRead(ref.readEffectiveReadSetting()),
    );

    // 5. 影响排版与槽位映射的设置变化：按内容身份重映射槽位并锁定视口观察。
    ref.listen(
      effectiveReadSettingProvider.select(
        (s) => (
          s.readMode,
          s.doublePageMode,
          s.doublePageLeadingBlank,
          s.showChapterTransitionCard,
        ),
      ),
      (_, _) => _handleLayoutSettingChanged(),
    );

    // 6. 横屏自动双页开关打开时按当前方向生效。
    ref.listen<bool>(
      globalSettingNotifierProvider.select(
        (s) => s.readSetting.autoDoublePageInLandscape,
      ),
      (_, enabled) {
        if (!mounted || !enabled || !_isMobilePlatform) return;
        unawaited(_applyAutoDoublePage(_lastLandscape));
      },
    );

    // 7. 墨水屏按翻页次数自动整屏刷新。
    ref.listen<(int, bool, bool)>(
      readerProgressProvider.select(
        (s) => (s.currentSlot, s.isComicRolling, s.isSliderRolling),
      ),
      (_, next) => _handleEinkAutoRefresh(
        slot: next.$1,
        isComicRolling: next.$2,
        isSliderRolling: next.$3,
      ),
    );
  }

  void _onInitialChapterReady(LoadedInitialChapter loaded) {
    if (!mounted) return;
    _lifecycleController.markReadStateBootstrapped();
    _lastKnownEpInfo = loaded.epInfo;

    final readSetting = ref.readEffectiveReadSetting();
    _lastEffectiveReadSetting = readSetting;

    // 触发派生图就位（readerImageSizeProvider / readerSeamlessProvider 已 watch 首章自动初始化）。
    ref.read(readerImageSizeProvider);
    ref.read(readerSeamlessProvider);

    // 在视图首帧前同步预设初始进度槽位，避免操作栏先显示第 1 页再跳到历史页。
    final initialTargetSlot = _historyController.resolveInitialTargetGlobalSlot(
      ref,
    );
    if (initialTargetSlot != null && initialTargetSlot > 0) {
      _suppressViewportSlotSync = true;
      ref.read(readerProgressProvider.notifier).jumpToSlot(initialTargetSlot);
      ref
          .read(readerSeamlessProvider.notifier)
          .applyCurrentChapterByGlobalSlot(initialTargetSlot, readSetting);
    }

    _syncAutoRead(readSetting);
    _prefetchImagesAroundSlot(
      ref.read(readerProgressProvider).currentSlot,
      readSetting,
    );
    _prefetchChapterSizesOnce(loaded.epInfo, loaded.chapterOrder);

    _historyController.markLoaded();
    unawaited(
      _historyController.handleHistoryScroll(
        ref: ref,
        isMounted: () => mounted,
        precomputedTargetSlot: initialTargetSlot,
      ),
    );
    _lifecycleController.scheduleInitialMenuAutoHide();
  }

  // ==================== 视图构建 ====================

  @override
  Widget build(BuildContext context) {
    _registerListeners();

    // 根视图仅依赖首章 AsyncValue；阅读期间翻页、缩放、调设置、开关菜单均不重建本页。
    final initialChapterAsync = ref.watch(readerInitialChapterProvider);

    return Scaffold(
      body: initialChapterAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => ComicErrorWidget(error: error),
        data: (loaded) {
          if (loaded == null || !_isHistoryReady) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!_lifecycleController.hasBootstrappedReadState) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (!mounted || _lifecycleController.hasBootstrappedReadState) {
                return;
              }
              _onInitialChapterReady(loaded);
            });
          }
          return ComicReadSuccessWidget(
            interactiveCanvas: ReaderInteractiveCanvas(
              comicId: _config.comicId,
              from: _config.from,
              inputController: _inputController,
              columnScrollHandle: _columnScrollHandle,
              scrollController: _scrollController,
              pageController: _pageController,
              volumeController: _volumeController,
              jumpChapter: _jumpChapter,
              shouldIgnoreSlotSync: () => _suppressViewportSlotSync,
              onUserScrollActiveChanged: (active) =>
                  _isUserScrollActive = active,
              onPrefetchAroundSlot: (slot) => _prefetchImagesAroundSlot(
                slot,
                ref.readEffectiveReadSetting(),
              ),
              onJumpToGlobalSlot: _jumpToGlobalSlot,
            ),
            pageCount: PageCountWidget(epPages: loaded.epInfo.epPages),
            appBar: ComicReadAppBar(
              fallbackTitle: loaded.epInfo.epName,
              onToggleFullscreen: _isDesktopPlatform
                  ? () => unawaited(
                      _lifecycleController.toggleDesktopFullscreen(),
                    )
                  : null,
            ),
            bottom: BottomWidget(
              type: _config.type,
              comicInfo: _config.comicInfo,
              sliderWidget: SliderWidget(
                columnScrollHandle: _columnScrollHandle,
                pageController: _pageController,
              ),
              order: _config.initialOrder,
              epsNumber: _config.epsNumber,
              comicId: _config.comicId,
              from: _config.from,
              jumpChapter: _jumpChapter,
              onLandscapeChanged: _setReaderLandscape,
            ),
            autoReadControl: AutoReadControlWidget(
              onTogglePaused: _toggleAutoReadPaused,
            ),
            einkControl: EinkRefreshControlWidget(
              onRefreshTap: _onEinkRefreshButtonTap,
            ),
          );
        },
      ),
    );
  }

  // ==================== 生命周期回调 ====================

  @override
  void didChangeMetrics() {
    _handleOrientationMetrics();
    _lifecycleController.didChangeMetrics();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _lifecycleController.didChangeAppLifecycleState(state);
  }

  // ==================== 业务动作与槽位跳转 ====================

  void _setReaderLandscape(bool enabled) {
    unawaited(_orientationController.setLandscape(enabled));
  }

  void _toggleVisibility() {
    _lifecycleController.cancelInitialMenuAutoHide();
    ref.read(readerMenuVisibleProvider.notifier).toggle();
    _syncVolumeInterception();
    unawaited(
      _applySystemUiVisibility(
        ref.read(readerMenuVisibleProvider),
        force: true,
      ),
    );
  }

  void _syncVolumeInterception() {
    if (!_supportsVolumeInterception || !mounted) return;
    _volumeController.sync(
      ref.readEffectiveReadSetting(),
      ref.read(readerMenuVisibleProvider),
    );
  }

  void _syncSystemUi({bool force = false}) {
    if (!mounted) return;
    unawaited(
      _applySystemUiVisibility(
        ref.read(readerMenuVisibleProvider),
        force: force,
      ),
    );
  }

  Future<void> _applySystemUiVisibility(
    bool isMenuVisible, {
    bool force = false,
  }) async {
    final keepStatusBar =
        ref.readEffectiveReadSetting().showStatusBar && !_isDesktopPlatform;
    await _systemUiController.applyVisibility(
      isMenuVisible,
      force: force,
      keepStatusBar: keepStatusBar,
    );
  }

  void _syncAutoRead(ReadSettingState readSetting) {
    if (!_lifecycleController.hasBootstrappedReadState) return;
    _autoReadController.sync(
      readSetting: readSetting,
      readMode: readSetting.readMode,
      canTick: _canAutoReadTick,
      onTick: _actionController.onAutoReadTick,
    );
  }

  void _toggleAutoReadPaused() {
    final effective = ref.readEffectiveReadSetting();
    _autoReadController.togglePaused(
      readSetting: effective,
      readMode: effective.readMode,
      canTick: _canAutoReadTick,
      onTick: _actionController.onAutoReadTick,
    );
  }

  bool _canAutoReadTick() {
    if (!mounted) return false;
    if (ref.read(readerMenuVisibleProvider)) return false;
    final progress = ref.read(readerProgressProvider);
    return !progress.isSliderRolling && !progress.isComicRolling;
  }

  void _handleEinkAutoRefresh({
    required int slot,
    required bool isComicRolling,
    required bool isSliderRolling,
  }) {
    final previous = _einkLastSlot;
    _einkLastSlot = slot;
    if (previous < 0 || slot == previous) return;
    if (isComicRolling || isSliderRolling) return;

    final globalState = GlobalSettingStore.instance.state;
    final eink = globalState.eInkSetting;
    if (!eink.canFullRefresh || eink.autoRefreshTurns == 0) return;
    _einkTurnCount++;
    if (_einkTurnCount < eink.autoRefreshTurns) return;
    _runEinkRefresh(globalState);
  }

  void _runEinkRefresh(GlobalSettingState globalState) {
    _einkTurnCount = 0;
    unawaited(
      EinkRefresh.run(
        globalState.eInkSetting.refreshMode,
        holdMs: globalState.readSetting.einkDelayMs.clamp(50, 500),
      ),
    );
  }

  void _onEinkRefreshButtonTap() {
    final globalState = ref.read(globalSettingNotifierProvider);
    if (!globalState.eInkSetting.canFullRefresh) return;
    _runEinkRefresh(globalState);
  }

  void _syncAutoDoublePageOnEntry() {
    if (!_isMobilePlatform || !mounted) return;
    final setting = ref.readEffectiveReadSetting();
    if (!setting.autoDoublePageInLandscape) return;
    if (setting.doublePageMode == _lastLandscape) return;
    _setAutoDoublePageMode(_lastLandscape);
  }

  void _handleOrientationMetrics() {
    if (!_isMobilePlatform) return;
    final landscape = isLandscapeWithOutContext();
    if (landscape == _lastLandscape) return;
    _lastLandscape = landscape;
    if (!mounted) return;
    if (!ref.readEffectiveReadSetting().autoDoublePageInLandscape) return;
    unawaited(_applyAutoDoublePage(landscape));
  }

  Future<void> _applyAutoDoublePage(bool enable) async {
    if (!_isMobilePlatform || !mounted) return;
    final setting = ref.readEffectiveReadSetting();
    if (!setting.autoDoublePageInLandscape) return;
    if (setting.doublePageMode == enable) return;
    _setAutoDoublePageMode(enable);
  }

  void _setAutoDoublePageMode(bool enable) {
    if (!mounted) return;
    ref
        .read(globalSettingNotifierProvider.notifier)
        .updateReadSetting(
          (current) => current.copyWith(doublePageMode: enable),
        );
  }

  void _prefetchImagesAroundSlot(int globalSlot, ReadSettingState readSetting) {
    if (!mounted) return;
    final layout = ref.read(readerSlotLayoutProvider);
    final entries = layout.resolveImageEntriesForPrefetch(
      globalSlot: globalSlot,
      count: readSetting.preloadImageCount.clamp(2, 10).toInt(),
    );
    unawaited(
      _imagePrefetchController.prefetch(
        entries: entries,
        comicId: _config.comicId,
        from: _config.from,
        count: entries.length,
      ),
    );
  }

  void _prefetchChapterSizesOnce(NormalComicEpInfo epInfo, int chapterOrder) {
    if (!_prefetchedSizeChapterOrders.add(chapterOrder)) return;
    final readSetting = ref.readEffectiveReadSetting();
    final contentWidth = getConstrainedImageWidth(
      containerWidth: context.screenWidth,
      enableSidePadding: readSetting.sidePaddingEnabled,
      sidePaddingPercent: readSetting.sidePaddingPercent,
    );
    unawaited(
      prefetchChapterImageSizes(
        imageSizeNotifier: ref.read(readerImageSizeProvider.notifier),
        docs: epInfo.docs,
        comicId: _config.comicId,
        from: _config.from,
        chapterId: epInfo.epId,
        chapterOrder: chapterOrder,
        contentWidth: contentWidth,
      ),
    );
  }

  void _syncJumpChapterState({required int order}) {
    final seamless = ref.read(readerSeamlessProvider.notifier);
    final chapterRef = seamless.chapterRefByOrder(order);
    if (chapterRef != null) {
      _jumpChapter.order = order;
      _jumpChapter.chapterId = chapterRef.id;
      _jumpChapter.requestId = chapterRef.requestId;
      _jumpChapter.storageChapterId = chapterRef.storageChapterId;
      _jumpChapter.logicalKey = chapterRef.logicalKey;
      _jumpChapter.chapterExtern = Map<String, dynamic>.from(chapterRef.extern);
      final index = seamless.catalogIndexByOrder(order);
      _jumpChapter.havePrev = index > 0;
      _jumpChapter.haveNext = index < seamless.catalogLength - 1;
    }
  }

  void _handleLayoutSettingChanged() {
    if (!mounted) return;
    final nextSetting = ref.readEffectiveReadSetting();
    final prevSetting = _lastEffectiveReadSetting;
    _lastEffectiveReadSetting = nextSetting;
    if (prevSetting == null) return;

    if (!_lifecycleController.hasBootstrappedReadState) return;
    final seamlessState = ref.read(readerSeamlessProvider);
    if (seamlessState.loadedChapters.isEmpty) return;

    // 首次历史恢复尚未落位且仍在第 0 槽时，交给 handleHistoryScroll 按最新设置恢复，
    // 避免本漫覆盖异步 bind() 完成时抢先钉死在 0 槽。
    final currentSlot = ref.read(readerProgressProvider).currentSlot;
    if (_config.isHistoryEntry &&
        !_historyController.isSkipped &&
        currentSlot == 0 &&
        _historyController.getHistoryPageIndex() > 1) {
      return;
    }

    final seamless = ref.read(readerSeamlessProvider.notifier);
    final targetSlot = seamless.remapGlobalSlot(
      currentGlobalSlot: currentSlot,
      fromSetting: prevSetting,
      toSetting: nextSetting,
    );
    _applyRemappedSlotAfterSettingChange(
      targetGlobalSlot: targetSlot,
      readSetting: nextSetting,
    );
  }

  void _applyRemappedSlotAfterSettingChange({
    required int targetGlobalSlot,
    required ReadSettingState readSetting,
  }) {
    if (!mounted) return;
    final seamless = ref.read(readerSeamlessProvider.notifier);
    final totalSlots = seamless.resolveTotalSlots(readSetting);
    final maxSlot = (totalSlots - 1).clamp(0, 999999999);
    final safeTarget = totalSlots > 0 ? targetGlobalSlot.clamp(0, maxSlot) : 0;

    final generation = ++_slotSyncGeneration;
    _suppressViewportSlotSync = true;

    ref.read(readerProgressProvider.notifier).jumpToSlot(safeTarget);
    seamless.applyCurrentChapterByGlobalSlot(safeTarget, readSetting);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || generation != _slotSyncGeneration) return;
      unawaited(
        _performPostLayoutSlotJump(
          safeTarget: safeTarget,
          readSetting: readSetting,
          generation: generation,
        ),
      );
    });
  }

  Future<void> _waitPostFrame() {
    final completer = Completer<void>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!completer.isCompleted) completer.complete();
    });
    WidgetsBinding.instance.ensureVisualUpdate();
    return completer.future;
  }

  Future<void> _performPostLayoutSlotJump({
    required int safeTarget,
    required ReadSettingState readSetting,
    required int generation,
  }) async {
    if (!mounted || generation != _slotSyncGeneration) return;

    if (!isColumnReadMode(readSetting.readMode)) {
      try {
        if (_pageController.hasClients) {
          _pageController.jumpToPage(safeTarget);
        }
        await _waitPostFrame();
      } finally {
        if (mounted && generation == _slotSyncGeneration) {
          _suppressViewportSlotSync = false;
          _prefetchImagesAroundSlot(safeTarget, readSetting);
        }
      }
      return;
    }

    try {
      // 布局/分槽变化后旧缓存的索引像素偏移已失效，必须清空后再跳。
      _columnScrollHandle.clearScrollIndexCache();
      if (!_scrollController.hasClients) return;

      final layout = ref.read(readerSlotLayoutProvider);
      _jumpColumnRoughOffset(safeTarget, readSetting);
      if (safeTarget == layout.columnCenterSlot &&
          layout.columnCenterSlot == 0) {
        await _waitPostFrame();
        return;
      }

      // 等一帧让 CustomScrollView 在粗略偏移处完成子节点布局，
      // 否则 observerController.jumpTo 会基于旧视口子项步进并覆盖粗略偏移。
      await _waitPostFrame();
      if (!mounted ||
          generation != _slotSyncGeneration ||
          !_scrollController.hasClients ||
          _isUserScrollActive) {
        return;
      }

      await _columnScrollHandle.jumpPreciseToGlobalSlot(
        layout: ref.read(readerSlotLayoutProvider),
        targetGlobalSlot: safeTarget,
        topOffset: getReaderTopOffset(context),
      );
      await _waitPostFrame();
    } finally {
      if (mounted && generation == _slotSyncGeneration) {
        _suppressViewportSlotSync = false;
        _prefetchImagesAroundSlot(safeTarget, readSetting);
      }
    }
  }

  double _resolveColumnTopPadding(ReadSettingState readSetting) {
    if (!readSetting.comicReadTopContainer) return 0.0;
    final padding = MediaQuery.paddingOf(context);
    final viewPadding = MediaQuery.viewPaddingOf(context);
    return padding.top > 0 ? padding.top : viewPadding.top;
  }

  void _jumpColumnRoughOffset(int safeTarget, ReadSettingState readSetting) {
    if (!mounted || !_scrollController.hasClients) return;
    final layout = ref.read(readerSlotLayoutProvider);
    final imageSizeNotifier = ref.read(readerImageSizeProvider.notifier);
    final containerWidth = MediaQuery.sizeOf(context).width;
    final contentWidth = getConstrainedImageWidth(
      containerWidth: containerWidth,
      enableSidePadding: readSetting.sidePaddingEnabled,
      sidePaddingPercent: readSetting.sidePaddingPercent,
    );
    _columnScrollHandle.jumpRoughToGlobalSlot(
      layout: layout,
      targetGlobalSlot: safeTarget,
      contentWidth: contentWidth,
      getSizeValue: imageSizeNotifier.getSizeValue,
      defaultHeight: imageSizeNotifier.defaultHeight,
      topPadding: _resolveColumnTopPadding(readSetting),
      topOffset: getReaderTopOffset(context),
    );
  }

  Future<void> _jumpToGlobalSlot(
    int targetGlobalSlot, {
    int prependedSlotCount = 0,
  }) async {
    if (!mounted) return;
    final readSetting = ref.readEffectiveReadSetting();
    final seamless = ref.read(readerSeamlessProvider.notifier);
    final totalSlots = seamless.resolveTotalSlots(readSetting);
    final maxSlot = (totalSlots - 1).clamp(0, 999999999);
    final safeTarget = targetGlobalSlot.clamp(0, maxSlot);

    final generation = ++_slotSyncGeneration;
    _suppressViewportSlotSync = true;

    ref.read(readerProgressProvider.notifier).jumpToSlot(safeTarget);
    seamless.applyCurrentChapterByGlobalSlot(safeTarget, readSetting);

    if (isColumnReadMode(readSetting.readMode)) {
      _columnScrollHandle.clearScrollIndexCache();
      final layout = ref.read(readerSlotLayoutProvider);

      // 向上加载上一话（prepend）：双向 CustomScrollView(center: ...) 会把新章节
      // 追加到中心锚点之上的反向 sliver，当前视口像素与已有槽位位置均不移动，
      // 因此无需 jumpTo，只需等待这一帧完成布局扩展 minScrollExtent 即可。
      if (prependedSlotCount > 0) {
        if (layout.columnCenterSlot == prependedSlotCount &&
            _scrollController.hasClients &&
            _scrollController.position.hasPixels) {
          final topPadding = _resolveColumnTopPadding(readSetting);
          if (topPadding > 0) {
            _scrollController.position.correctPixels(
              _scrollController.position.pixels - topPadding,
            );
          }
        }
        try {
          await _waitPostFrame();
        } finally {
          if (mounted && generation == _slotSyncGeneration) {
            _suppressViewportSlotSync = false;
          }
        }
        return;
      }

      try {
        final hadClients = _scrollController.hasClients;
        if (hadClients) {
          _jumpColumnRoughOffset(safeTarget, readSetting);
        }

        await _waitPostFrame();
        if (!mounted ||
            generation != _slotSyncGeneration ||
            !_scrollController.hasClients) {
          return;
        }
        if (!hadClients) {
          _jumpColumnRoughOffset(safeTarget, readSetting);
          await _waitPostFrame();
          if (!mounted ||
              generation != _slotSyncGeneration ||
              !_scrollController.hasClients) {
            return;
          }
        }
        if (safeTarget != layout.columnCenterSlot ||
            layout.columnCenterSlot > 0) {
          await _columnScrollHandle.jumpPreciseToGlobalSlot(
            layout: ref.read(readerSlotLayoutProvider),
            targetGlobalSlot: safeTarget,
            topOffset: getReaderTopOffset(context),
          );
          await _waitPostFrame();
        }
      } finally {
        if (mounted && generation == _slotSyncGeneration) {
          _suppressViewportSlotSync = false;
        }
      }
      return;
    }

    // 横向分页模式：向上前置章节时在首帧布局前直接修正像素偏移，
    // 避免 PageView 先渲染上一章第 1 页再跳回当前页的闪烁。
    ScrollHoldController? hold;
    if (prependedSlotCount > 0 && _pageController.hasClients) {
      final position = _pageController.position;
      if (position.hasPixels &&
          position.hasViewportDimension &&
          position.viewportDimension > 0) {
        final shiftedPixels =
            position.pixels + prependedSlotCount * position.viewportDimension;
        if (!_isUserScrollActive) {
          position.jumpTo(shiftedPixels);
          hold = position.hold(() {});
        } else {
          position.correctPixels(shiftedPixels);
        }
      }
    }

    try {
      await _waitPostFrame();
      hold?.cancel();
      hold = null;
      if (!mounted || generation != _slotSyncGeneration) return;
      if (_pageController.hasClients && !_isUserScrollActive) {
        final currentPage = _pageController.page;
        if (prependedSlotCount == 0 ||
            currentPage == null ||
            (currentPage - safeTarget).abs() > 0.01) {
          _pageController.jumpToPage(safeTarget);
        }
      }
    } finally {
      hold?.cancel();
      if (mounted && generation == _slotSyncGeneration) {
        _suppressViewportSlotSync = false;
      }
    }
  }
}
