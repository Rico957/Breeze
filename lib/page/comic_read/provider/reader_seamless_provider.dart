import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:zephyr/config/global/global_setting.dart';
import 'package:zephyr/i18n/strings.g.dart';
import 'package:zephyr/main.dart';
import 'package:zephyr/page/comic_info/method/get_plugin_detail.dart';
import 'package:zephyr/page/comic_read/domain/reader_chapter_catalog.dart';
import 'package:zephyr/page/comic_read/domain/reader_slot_mapper.dart';
import 'package:zephyr/page/comic_read/method/get_local_info.dart';
import 'package:zephyr/page/comic_read/method/get_plugin_read_snapshot.dart';
import 'package:zephyr/page/comic_read/model/normal_comic_ep_info.dart';
import 'package:zephyr/page/comic_read/model/seamless_chapter.dart';
import 'package:zephyr/page/comic_read/model/seamless_transition_state.dart';
import 'package:zephyr/page/comic_read/provider/reader_initial_chapter_provider.dart';
import 'package:zephyr/page/comic_read/provider/reader_session_config.dart';
import 'package:zephyr/page/comic_read/widgets/layout/read_layout.dart';
import 'package:zephyr/page/comic_read/widgets/modes/read_mode_utils.dart';
import 'package:zephyr/page/download/adapters/download_chapter_adapter.dart';
import 'package:zephyr/page/download/adapters/download_chapter_matcher.dart';
import 'package:zephyr/provider/comic_read_preference_provider.dart';

export 'package:zephyr/page/comic_read/model/seamless_chapter.dart';

part 'reader_seamless_provider.freezed.dart';
part 'reader_seamless_provider.g.dart';

/// 边界解析动作的结果。
class SeamlessBoundaryResult {
  const SeamlessBoundaryResult({
    this.didLoad = false,
    this.targetGlobalSlot,
    this.prependedSlotCount = 0,
  });

  final bool didLoad;
  final int? targetGlobalSlot;
  final int prependedSlotCount;
}

/// 半无缝章节拼接状态。
@freezed
abstract class ReaderSeamlessState with _$ReaderSeamlessState {
  const factory ReaderSeamlessState({
    @Default(<SeamlessChapter>[]) List<SeamlessChapter> loadedChapters,
    @Default(<int, SeamlessTransitionStatus>{})
    Map<int, SeamlessTransitionStatus> transitionStatusByNextOrder,
    @Default(<int>{}) Set<int> visibleTransitionNextOrders,
    @Default(<int>{}) Set<int> loadingChapterOrders,
    @Default(<int>{}) Set<int> prefetchingChapterOrders,
    @Default(<int, NormalComicEpInfo>{})
    Map<int, NormalComicEpInfo> prefetchedChapterInfoByOrder,
    int? currentChapterOrder,
    @Default(0) int currentChapterStartSlot,
    @Default(0) int currentChapterSlotCount,
  }) = _ReaderSeamlessState;
}

/// 半无缝章节拼接状态机 Notifier。
///
/// 直接订阅 [readerInitialChapterProvider]：首章加载成功后自动组装初始章节队列、
/// 边缘过渡卡片与首轮邻章预取，不再依赖 Widget 手动调 `bootstrap`。
@Riverpod(
  keepAlive: true,
  dependencies: [
    readerSessionConfig,
    readerChapterCatalog,
    readerInitialChapter,
  ],
)
class ReaderSeamless extends _$ReaderSeamless {
  static const int _nextPrefetchThreshold = 2;
  static const int _nextAutoResolveThreshold = 1;

  late ReaderChapterCatalog _catalog;
  ReaderSessionConfig? _config;

  @override
  ReaderSeamlessState build() {
    _config = ref.watch(readerSessionConfigProvider);
    _catalog = ref.watch(readerChapterCatalogProvider);

    final loaded = ref.watch(
      readerInitialChapterProvider.select((value) => value.asData?.value),
    );
    if (loaded == null) {
      return const ReaderSeamlessState();
    }

    final readSetting = ref.read(effectiveReadSettingProvider);
    final initialState = _buildBootstrappedState(
      initialEpInfo: loaded.epInfo,
      initialOrder: loaded.chapterOrder,
      readSetting: readSetting,
    );
    unawaited(
      Future.microtask(
        () => _prefetchNextChaptersIfNeeded(readSetting.preloadChapterCount),
      ),
    );
    return initialState;
  }

  ReaderSeamlessState get currentState => state;

  ReaderChapterCatalog get catalog => _catalog;

  int get _initialOrder => _config?.initialOrder ?? 0;

  bool get isSeamlessEnabled => _catalog.isSeamlessEnabled;

  bool canLoadPreviousChapter() {
    if (state.loadedChapters.isEmpty) return false;
    return _catalog.canLoadPreviousFrom(state.loadedChapters.first.order);
  }

  bool canLoadNextChapter() {
    if (state.loadedChapters.isEmpty) return false;
    return _catalog.canLoadNextFrom(state.loadedChapters.last.order);
  }

  UnifiedComicChapterRef? chapterRefByOrder(int order) =>
      _catalog.refByOrder(order);

  int catalogIndexByOrder(int order) => _catalog.indexByOrder(order);

  int get catalogLength => _catalog.length;

  String chapterTitleByOrder(int order) =>
      _resolveChapterTitle(state.loadedChapters, order);

  String _resolveChapterTitle(List<SeamlessChapter> chapters, int order) {
    for (final chapter in chapters) {
      if (chapter.order == order) {
        final title = chapter.epInfo.epName.trim();
        if (title.isNotEmpty) return title;
        break;
      }
    }
    return _catalog.rawTitleByOrder(order) ??
        t.reader.chapterOrder(order: order);
  }

  /// 供纯单测在未提供 `readerInitialChapterProvider` 时手动注入首章。
  void bootstrap(
    NormalComicEpInfo initialEpInfo,
    int initialOrder,
    ReadSettingState readSetting,
  ) {
    if (state.loadedChapters.isNotEmpty || !ref.mounted) return;
    _setState(
      _buildBootstrappedState(
        initialEpInfo: initialEpInfo,
        initialOrder: initialOrder,
        readSetting: readSetting,
      ),
    );
    unawaited(_prefetchNextChaptersIfNeeded(readSetting.preloadChapterCount));
  }

  ReaderSeamlessState _buildBootstrappedState({
    required NormalComicEpInfo initialEpInfo,
    required int initialOrder,
    required ReadSettingState readSetting,
  }) {
    final chapters = <SeamlessChapter>[
      SeamlessChapter(order: initialOrder, epInfo: initialEpInfo),
    ];
    final visible = <int>{};
    final statuses = <int, SeamlessTransitionStatus>{};

    if (_catalog.previousOrderOf(initialOrder) != null) {
      visible.add(initialOrder);
      statuses[initialOrder] = SeamlessTransitionStatus.hidden;
    }
    final tailNextOrder = _catalog.nextOrderOf(initialOrder);
    if (tailNextOrder != null) {
      visible.add(tailNextOrder);
      statuses[tailNextOrder] = SeamlessTransitionStatus.hidden;
    }

    final layout = ReaderSlotMapper.buildLayout(
      catalog: _catalog,
      initialOrder: initialOrder,
      loadedChapters: chapters,
      visibleTransitionNextOrders: visible,
      resolveTransitionStatus: (order) =>
          statuses[order] ?? SeamlessTransitionStatus.hidden,
      resolveChapterTitle: (order) => _resolveChapterTitle(chapters, order),
      readSetting: readSetting,
    );
    final range = layout.chapterRangeByOrder(initialOrder);

    return ReaderSeamlessState(
      loadedChapters: chapters,
      visibleTransitionNextOrders: visible,
      transitionStatusByNextOrder: statuses,
      currentChapterOrder: initialOrder,
      currentChapterStartSlot: range?.startSlot ?? 0,
      currentChapterSlotCount:
          range?.slotCount ??
          getReadModeSlotCount(
            imageCount: initialEpInfo.length,
            enableDoublePage: readSetting.doublePageMode,
            insertLeadingBlank:
                readSetting.doublePageMode &&
                readSetting.doublePageLeadingBlank,
          ),
    );
  }

  // ==================== 槽位布局与映射 ====================

  ReaderSlotLayout buildLayoutForSetting(ReadSettingState readSetting) {
    return ReaderSlotMapper.buildLayout(
      catalog: _catalog,
      initialOrder: _initialOrder,
      loadedChapters: state.loadedChapters,
      visibleTransitionNextOrders: state.visibleTransitionNextOrders,
      resolveTransitionStatus: resolveTransitionStatus,
      resolveChapterTitle: chapterTitleByOrder,
      readSetting: readSetting,
    );
  }

  List<ReadModeEntry> buildColumnEntries(ReadSettingState readSetting) =>
      buildLayoutForSetting(readSetting).entries;

  List<ReadModeEntry> buildRowEntries(ReadSettingState readSetting) =>
      buildLayoutForSetting(readSetting).entries;

  int resolveTotalSlots(ReadSettingState readSetting) {
    if (state.loadedChapters.isEmpty) return 0;
    if (!isSeamlessEnabled) {
      return getReadModeSlotCount(
        imageCount: state.loadedChapters.first.epInfo.length,
        enableDoublePage: readSetting.doublePageMode,
        insertLeadingBlank:
            readSetting.doublePageMode && readSetting.doublePageLeadingBlank,
      );
    }
    return buildLayoutForSetting(readSetting).totalSlots;
  }

  int remapGlobalSlot({
    required int currentGlobalSlot,
    required ReadSettingState fromSetting,
    required ReadSettingState toSetting,
  }) {
    if (state.loadedChapters.isEmpty) return 0;
    final fromLayout = buildLayoutForSetting(fromSetting);
    final toLayout = buildLayoutForSetting(toSetting);
    return ReaderSlotMapper.remapGlobalSlot(
      currentGlobalSlot: currentGlobalSlot,
      fromLayout: fromLayout,
      toLayout: toLayout,
    );
  }

  int mapGlobalToLocalSlot(int globalIndex) {
    final local = globalIndex - state.currentChapterStartSlot;
    final maxLocal = effectiveCurrentChapterSlotCount() - 1;
    return local.clamp(0, maxLocal);
  }

  int mapLocalToGlobalSlot(int localIndex) {
    final maxLocal = effectiveCurrentChapterSlotCount() - 1;
    final clampedLocal = localIndex.clamp(0, maxLocal);
    return state.currentChapterStartSlot + clampedLocal;
  }

  int effectiveCurrentChapterSlotCount() =>
      state.currentChapterSlotCount > 0 ? state.currentChapterSlotCount : 1;

  bool isTransitionSlot(int globalSlot, ReadSettingState readSetting) {
    if (!isSeamlessEnabled || state.loadedChapters.isEmpty) return false;
    return buildLayoutForSetting(readSetting).isTransitionSlot(globalSlot);
  }

  int resolveHistoryGlobalSlot(
    int baseGlobalSlot,
    ReadSettingState readSetting,
  ) =>
      buildLayoutForSetting(readSetting)
          .resolveHistoryGlobalSlot(baseGlobalSlot);

  int resolveEntryDefaultGlobalSlot(ReadSettingState readSetting) =>
      buildLayoutForSetting(readSetting).entryDefaultGlobalSlot;

  SeamlessTransitionStatus resolveTransitionStatus(int nextOrder) {
    final previousOrder = _catalog.previousOrderOf(nextOrder);
    if (previousOrder == null) return SeamlessTransitionStatus.hidden;

    if (_isOrderLoaded(previousOrder) && _isOrderLoaded(nextOrder)) {
      return SeamlessTransitionStatus.ready;
    }

    final targetOrder = _resolveTargetOrderForBoundary(nextOrder);
    if (targetOrder != null &&
        state.prefetchingChapterOrders.contains(targetOrder)) {
      return SeamlessTransitionStatus.loading;
    }
    if (targetOrder != null &&
        state.prefetchedChapterInfoByOrder.containsKey(targetOrder)) {
      return SeamlessTransitionStatus.ready;
    }

    return state.transitionStatusByNextOrder[nextOrder] ??
        SeamlessTransitionStatus.hidden;
  }

  // ==================== 用户动作入口 ====================

  void applyCurrentChapterByGlobalSlot(
    int globalSlot,
    ReadSettingState readSetting,
  ) {
    if (state.loadedChapters.isEmpty) return;

    if (!isSeamlessEnabled) {
      final count = resolveTotalSlots(readSetting);
      if (state.currentChapterStartSlot != 0 ||
          state.currentChapterSlotCount != count) {
        _setState(
          state.copyWith(
            currentChapterStartSlot: 0,
            currentChapterSlotCount: count,
          ),
        );
      }
      return;
    }

    final layout = buildLayoutForSetting(readSetting);
    final range = layout.chapterRangeAtSlot(globalSlot);
    if (range == null) {
      syncCurrentChapterContext(readSetting);
      return;
    }
    _applyChapterRange(range);
  }

  int? syncCurrentChapterContext(ReadSettingState readSetting) {
    if (state.loadedChapters.isEmpty) return null;
    final order = state.currentChapterOrder ?? state.loadedChapters.first.order;
    final layout = buildLayoutForSetting(readSetting);
    final range = layout.chapterRangeByOrder(order);
    if (range == null) return null;
    _applyChapterRange(range);
    return range.startSlot;
  }

  Future<SeamlessBoundaryResult> onGlobalSlotObserved(
    int globalSlot,
    ReadSettingState readSetting,
  ) async {
    if (state.loadedChapters.isEmpty || !ref.mounted) {
      return const SeamlessBoundaryResult();
    }

    final layout = buildLayoutForSetting(readSetting);
    final range = layout.chapterRangeAtSlot(globalSlot);
    if (range != null) {
      _applyChapterRange(range);
    }
    if (!ref.mounted) return const SeamlessBoundaryResult();

    final transitionNextOrder = layout.transitionNextOrderAt(globalSlot);
    if (transitionNextOrder != null) {
      return _ensureBoundaryResolved(
        nextOrder: transitionNextOrder,
        currentGlobalSlot: globalSlot,
        readSetting: readSetting,
      );
    }

    final totalSlots = layout.totalSlots;
    if (totalSlots <= 0) return const SeamlessBoundaryResult();

    final remainToEnd = totalSlots - globalSlot - 1;
    if (remainToEnd <= _nextAutoResolveThreshold && canLoadNextChapter()) {
      final nextOrder = _resolveAdjacentChapterOrder(previous: false);
      if (nextOrder != null) {
        return _ensureBoundaryResolved(
          nextOrder: nextOrder,
          currentGlobalSlot: globalSlot,
          readSetting: readSetting,
        );
      }
    }

    if (remainToEnd <= _nextPrefetchThreshold && canLoadNextChapter()) {
      await _prefetchNextChaptersIfNeeded(readSetting.preloadChapterCount);
    }
    return const SeamlessBoundaryResult();
  }

  Future<SeamlessBoundaryResult> triggerBoundary({
    required bool previous,
    required ReadSettingState readSetting,
    int? currentGlobalSlot,
  }) async {
    if (state.loadedChapters.isEmpty || !ref.mounted) {
      return const SeamlessBoundaryResult();
    }

    final anchorSlot = currentGlobalSlot ?? state.currentChapterStartSlot;

    if (previous) {
      if (!canLoadPreviousChapter()) {
        return const SeamlessBoundaryResult();
      }
      final nextOrder = state.loadedChapters.first.order;
      if (readSetting.showChapterTransitionCard) {
        final revealed = _revealTransition(nextOrder: nextOrder);
        if (revealed) {
          _setTransitionStatus(nextOrder, SeamlessTransitionStatus.hidden);
          return SeamlessBoundaryResult(
            targetGlobalSlot: anchorSlot + 1,
            prependedSlotCount: 1,
          );
        }
      }
      return _ensureBoundaryResolved(
        nextOrder: nextOrder,
        currentGlobalSlot: anchorSlot,
        readSetting: readSetting,
      );
    }

    if (!canLoadNextChapter()) {
      return const SeamlessBoundaryResult();
    }
    final nextOrder = _resolveAdjacentChapterOrder(previous: false);
    if (nextOrder == null) return const SeamlessBoundaryResult();

    if (!readSetting.showChapterTransitionCard) {
      final status = resolveTransitionStatus(nextOrder);
      if (status != SeamlessTransitionStatus.loading) {
        return _ensureBoundaryResolved(
          nextOrder: nextOrder,
          currentGlobalSlot: anchorSlot,
          readSetting: readSetting,
        );
      }
      return const SeamlessBoundaryResult();
    }

    final revealed = _revealTransition(nextOrder: nextOrder);
    if (revealed) {
      _setTransitionStatus(nextOrder, SeamlessTransitionStatus.hidden);
    }
    final status = resolveTransitionStatus(nextOrder);
    if (status == SeamlessTransitionStatus.hidden ||
        status == SeamlessTransitionStatus.error) {
      return _ensureBoundaryResolved(
        nextOrder: nextOrder,
        currentGlobalSlot: anchorSlot,
        readSetting: readSetting,
      );
    }
    await _prefetchNextChaptersIfNeeded(readSetting.preloadChapterCount);
    return const SeamlessBoundaryResult();
  }

  Future<SeamlessBoundaryResult> onTransitionAction(
    int nextOrder,
    ReadSettingState readSetting,
    int currentGlobalSlot,
  ) async {
    _revealTransition(nextOrder: nextOrder);
    return _ensureBoundaryResolved(
      nextOrder: nextOrder,
      currentGlobalSlot: currentGlobalSlot,
      readSetting: readSetting,
    );
  }

  // ==================== 内部：章节加载与预取 ====================

  Future<void> _prefetchNextChaptersIfNeeded(int requestedCount) async {
    if (!ref.mounted || state.loadedChapters.isEmpty) return;

    final count = requestedCount.clamp(1, 3).toInt();
    var anchorOrder = state.loadedChapters.last.order;
    for (var i = 0; i < count; i++) {
      if (!ref.mounted) return;
      final nextOrder = _catalog.nextOrderOf(anchorOrder);
      if (nextOrder == null) return;
      await _prefetchChapterByOrderIfNeeded(nextOrder);
      anchorOrder = nextOrder;
    }
  }

  Future<void> _prefetchChapterByOrderIfNeeded(int order) async {
    if (_isOrderLoaded(order)) return;
    if (state.prefetchedChapterInfoByOrder.containsKey(order)) return;
    if (state.prefetchingChapterOrders.contains(order)) return;
    if (state.loadingChapterOrders.contains(order)) return;

    final isVisible = state.visibleTransitionNextOrders.contains(order);
    _setState(
      state.copyWith(
        prefetchingChapterOrders: {...state.prefetchingChapterOrders, order},
        transitionStatusByNextOrder: isVisible
            ? {
                ...state.transitionStatusByNextOrder,
                order: SeamlessTransitionStatus.loading,
              }
            : state.transitionStatusByNextOrder,
      ),
    );

    try {
      final chapterInfo = await _readChapterByOrder(order);
      if (!ref.mounted) return;
      if (chapterInfo.length <= 0 || chapterInfo.docs.isEmpty) {
        if (state.visibleTransitionNextOrders.contains(order)) {
          _setTransitionStatus(order, SeamlessTransitionStatus.error);
        }
        return;
      }

      final stillVisible = state.visibleTransitionNextOrders.contains(order);
      _setState(
        state.copyWith(
          prefetchedChapterInfoByOrder: {
            ...state.prefetchedChapterInfoByOrder,
            order: chapterInfo,
          },
          transitionStatusByNextOrder: stillVisible
              ? {
                  ...state.transitionStatusByNextOrder,
                  order: SeamlessTransitionStatus.ready,
                }
              : state.transitionStatusByNextOrder,
        ),
      );
    } catch (e, st) {
      logger.e(e, stackTrace: st);
      if (ref.mounted && state.visibleTransitionNextOrders.contains(order)) {
        _setTransitionStatus(order, SeamlessTransitionStatus.error);
      }
    } finally {
      if (ref.mounted) {
        _setState(
          state.copyWith(
            prefetchingChapterOrders: state.prefetchingChapterOrders
                .where((o) => o != order)
                .toSet(),
          ),
        );
      }
    }
  }

  Future<SeamlessBoundaryResult> _ensureBoundaryResolved({
    required int nextOrder,
    required int currentGlobalSlot,
    required ReadSettingState readSetting,
  }) async {
    if (!state.visibleTransitionNextOrders.contains(nextOrder)) {
      _revealTransition(nextOrder: nextOrder);
    }

    final targetOrder = _resolveTargetOrderForBoundary(nextOrder);
    if (targetOrder == null) {
      _setTransitionStatus(nextOrder, SeamlessTransitionStatus.ready);
      return const SeamlessBoundaryResult();
    }
    if (state.loadingChapterOrders.contains(targetOrder)) {
      return const SeamlessBoundaryResult();
    }

    _setState(
      state.copyWith(
        loadingChapterOrders: {...state.loadingChapterOrders, targetOrder},
        transitionStatusByNextOrder: {
          ...state.transitionStatusByNextOrder,
          nextOrder: SeamlessTransitionStatus.loading,
        },
      ),
    );

    try {
      final prefetched = state.prefetchedChapterInfoByOrder[targetOrder];
      final chapterInfo = prefetched ?? await _readChapterByOrder(targetOrder);
      if (prefetched != null && ref.mounted) {
        final updated = {...state.prefetchedChapterInfoByOrder}
          ..remove(targetOrder);
        _setState(state.copyWith(prefetchedChapterInfoByOrder: updated));
      }
      if (!ref.mounted) return const SeamlessBoundaryResult();

      if (chapterInfo.length <= 0 || chapterInfo.docs.isEmpty) {
        _setTransitionStatus(nextOrder, SeamlessTransitionStatus.error);
        return const SeamlessBoundaryResult();
      }

      final shouldPrepend =
          state.loadedChapters.isNotEmpty &&
          _catalog.shouldPrependOrder(
            targetOrder: targetOrder,
            firstLoadedOrder: state.loadedChapters.first.order,
          );
      final previousTotalSlots = resolveTotalSlots(readSetting);
      if (!_isOrderLoaded(targetOrder)) {
        _addLoadedChapter(order: targetOrder, epInfo: chapterInfo);
        unawaited(
          _prefetchNextChaptersIfNeeded(readSetting.preloadChapterCount),
        );
      }

      _ensureEdgeTransitionsVisible();
      _setTransitionStatus(nextOrder, SeamlessTransitionStatus.ready);

      if (shouldPrepend) {
        final latestTotalSlots = resolveTotalSlots(readSetting);
        final shiftBy = (latestTotalSlots - previousTotalSlots).clamp(
          0,
          999999999,
        );
        return SeamlessBoundaryResult(
          didLoad: true,
          targetGlobalSlot: currentGlobalSlot + shiftBy,
          prependedSlotCount: shiftBy,
        );
      }
      return const SeamlessBoundaryResult(didLoad: true);
    } catch (e, st) {
      logger.e(e, stackTrace: st);
      if (ref.mounted) {
        _setTransitionStatus(nextOrder, SeamlessTransitionStatus.error);
      }
      return const SeamlessBoundaryResult();
    } finally {
      if (ref.mounted) {
        _setState(
          state.copyWith(
            loadingChapterOrders: state.loadingChapterOrders
                .where((o) => o != targetOrder)
                .toSet(),
          ),
        );
      }
    }
  }

  Future<NormalComicEpInfo> _readChapterByOrder(int order) async {
    final config = _config;
    if (config == null) {
      throw StateError('ReaderSessionConfig is missing');
    }
    if (config.isDownloadEntry) {
      return getPluginInfoFromLocal(config.from, config.comicId, order);
    }
    const adapter = DownloadChapterAdapter();
    const matcher = DownloadChapterMatcher();
    final chapters = _catalog.chapters.map(adapter.fromChapterRef).toList();
    final chapter =
        matcher.findByOrder(chapters, order) ??
        (chapters.isNotEmpty ? chapters.first : null);
    return getPluginReadSnapshot(
      config.comicId,
      order,
      config.from,
      config.comicInfo,
      chapter?.id,
      chapter?.effectiveRequestId ?? '',
      chapter?.id ?? '',
      chapter?.effectiveStorageId ?? '',
      Map<String, dynamic>.from(chapter?.extern ?? const <String, dynamic>{}),
    );
  }

  // ==================== 内部：状态更新辅助 ====================

  void _setState(ReaderSeamlessState nextState) {
    if (ref.mounted) {
      state = nextState;
    }
  }

  void _addLoadedChapter({
    required int order,
    required NormalComicEpInfo epInfo,
  }) {
    final updated = List<SeamlessChapter>.from(state.loadedChapters)
      ..add(SeamlessChapter(order: order, epInfo: epInfo));
    updated.sort((a, b) => _catalog.compareOrders(a.order, b.order));
    _setState(state.copyWith(loadedChapters: updated));
  }

  void _ensureEdgeTransitionsVisible() {
    if (state.loadedChapters.isEmpty) return;

    final firstOrder = state.loadedChapters.first.order;
    final lastOrder = state.loadedChapters.last.order;
    final requiredNextOrders = <int>{};

    if (_catalog.previousOrderOf(firstOrder) != null) {
      requiredNextOrders.add(firstOrder);
    }
    final tailNextOrder = _catalog.nextOrderOf(lastOrder);
    if (tailNextOrder != null) {
      requiredNextOrders.add(tailNextOrder);
    }

    final needUpdate = requiredNextOrders.any(
      (order) =>
          !state.visibleTransitionNextOrders.contains(order) ||
          !state.transitionStatusByNextOrder.containsKey(order),
    );
    if (!needUpdate) return;

    final updatedVisible = {...state.visibleTransitionNextOrders}
      ..addAll(requiredNextOrders);
    final updatedStatus = {...state.transitionStatusByNextOrder};
    for (final order in requiredNextOrders) {
      updatedStatus.putIfAbsent(order, () => resolveTransitionStatus(order));
    }

    _setState(
      state.copyWith(
        visibleTransitionNextOrders: updatedVisible,
        transitionStatusByNextOrder: updatedStatus,
      ),
    );
  }

  void _applyChapterRange(ChapterSlotRange range) {
    final chapter = state.loadedChapters.firstWhere(
      (item) => item.order == range.chapterOrder,
      orElse: () => state.loadedChapters.last,
    );
    if (state.currentChapterOrder == chapter.order &&
        state.currentChapterStartSlot == range.startSlot &&
        state.currentChapterSlotCount == range.slotCount) {
      return;
    }
    _setState(
      state.copyWith(
        currentChapterOrder: chapter.order,
        currentChapterStartSlot: range.startSlot,
        currentChapterSlotCount: range.slotCount,
      ),
    );
  }

  bool _revealTransition({required int nextOrder}) {
    if (state.visibleTransitionNextOrders.contains(nextOrder)) return false;
    final updatedStatus = {...state.transitionStatusByNextOrder};
    updatedStatus.putIfAbsent(
      nextOrder,
      () => resolveTransitionStatus(nextOrder),
    );
    _setState(
      state.copyWith(
        visibleTransitionNextOrders: {
          ...state.visibleTransitionNextOrders,
          nextOrder,
        },
        transitionStatusByNextOrder: updatedStatus,
      ),
    );
    return true;
  }

  void _setTransitionStatus(int nextOrder, SeamlessTransitionStatus status) {
    if (state.transitionStatusByNextOrder[nextOrder] == status) return;
    _setState(
      state.copyWith(
        transitionStatusByNextOrder: {
          ...state.transitionStatusByNextOrder,
          nextOrder: status,
        },
      ),
    );
  }

  int? _resolveAdjacentChapterOrder({required bool previous}) {
    if (_catalog.isEmpty || state.loadedChapters.isEmpty) return null;
    final anchorOrder = previous
        ? state.loadedChapters.first.order
        : state.loadedChapters.last.order;
    return previous
        ? _catalog.previousOrderOf(anchorOrder)
        : _catalog.nextOrderOf(anchorOrder);
  }

  int? _resolveTargetOrderForBoundary(int nextOrder) {
    final previousOrder = _catalog.previousOrderOf(nextOrder);
    if (previousOrder == null) return null;
    if (!_isOrderLoaded(previousOrder)) return previousOrder;
    if (!_isOrderLoaded(nextOrder)) return nextOrder;
    return null;
  }

  bool _isOrderLoaded(int order) =>
      state.loadedChapters.any((chapter) => chapter.order == order);
}

/// 预计算的槽位布局快照（派生缓存 Provider）。
///
/// 仅在已加载章节、可见过渡卡片状态或影响分槽的三个阅读设置（双页、首页留白、
/// 章节衔接卡片）变化时重算；后台静默预取或滚动换章均不会触发重算与重建。
@Riverpod(
  keepAlive: true,
  dependencies: [readerSessionConfig, readerChapterCatalog, ReaderSeamless],
)
ReaderSlotLayout readerSlotLayout(Ref ref) {
  final (loadedChapters, visibleTransitions, transitionStatuses) = ref.watch(
    readerSeamlessProvider.select(
      (state) => (
        state.loadedChapters,
        state.visibleTransitionNextOrders,
        state.transitionStatusByNextOrder,
      ),
    ),
  );
  final (doublePageMode, doublePageLeadingBlank, showTransitionCard) = ref
      .watch(
        effectiveReadSettingProvider.select(
          (setting) => (
            setting.doublePageMode,
            setting.doublePageLeadingBlank,
            setting.showChapterTransitionCard,
          ),
        ),
      );

  if (loadedChapters.isEmpty) return ReaderSlotLayout.empty;

  final catalog = ref.watch(readerChapterCatalogProvider);
  final notifier = ref.read(readerSeamlessProvider.notifier);
  final layoutSetting = ReadSettingState(
    doublePageMode: doublePageMode,
    doublePageLeadingBlank: doublePageLeadingBlank,
    showChapterTransitionCard: showTransitionCard,
  );
  return ReaderSlotMapper.buildLayout(
    catalog: catalog,
    initialOrder: ref.read(readerSessionConfigProvider)?.initialOrder ?? 0,
    loadedChapters: loadedChapters,
    visibleTransitionNextOrders: visibleTransitions,
    resolveTransitionStatus: (nextOrder) =>
        transitionStatuses[nextOrder] ??
        notifier.resolveTransitionStatus(nextOrder),
    resolveChapterTitle: notifier.chapterTitleByOrder,
    readSetting: layoutSetting,
  );
}

/// 当前视图的总槽位数（直接派生自布局快照，不再在别处维护副本）。
@Riverpod(keepAlive: true, dependencies: [readerSlotLayout])
int readerTotalSlots(Ref ref) =>
    ref.watch(readerSlotLayoutProvider.select((layout) => layout.totalSlots));

/// 当前活跃章节（仅在活跃章节变化时通知）。
@Riverpod(keepAlive: true, dependencies: [ReaderSeamless])
SeamlessChapter? readerCurrentChapter(Ref ref) {
  final (loadedChapters, currentOrder) = ref.watch(
    readerSeamlessProvider.select(
      (state) => (state.loadedChapters, state.currentChapterOrder),
    ),
  );
  if (loadedChapters.isEmpty) return null;
  if (currentOrder == null) return loadedChapters.first;
  for (final chapter in loadedChapters) {
    if (chapter.order == currentOrder) return chapter;
  }
  return loadedChapters.first;
}

/// 上下章边界是否还可加载（仅在首尾章节变化时通知）。
@Riverpod(keepAlive: true, dependencies: [readerChapterCatalog, ReaderSeamless])
({bool canLoadPrev, bool canLoadNext}) readerBoundaryCapability(Ref ref) {
  final (firstOrder, lastOrder) = ref.watch(
    readerSeamlessProvider.select(
      (state) => (
        state.loadedChapters.isEmpty ? null : state.loadedChapters.first.order,
        state.loadedChapters.isEmpty ? null : state.loadedChapters.last.order,
      ),
    ),
  );
  if (firstOrder == null || lastOrder == null) {
    return (canLoadPrev: false, canLoadNext: false);
  }
  final catalog = ref.watch(readerChapterCatalogProvider);
  return (
    canLoadPrev: catalog.canLoadPreviousFrom(firstOrder),
    canLoadNext: catalog.canLoadNextFrom(lastOrder),
  );
}

/// 当前活跃章节的槽位范围（供进度条与页码浮层独立监听）。
@Riverpod(keepAlive: true, dependencies: [ReaderSeamless])
({int startSlot, int slotCount}) readerChapterSlotRange(Ref ref) {
  return ref.watch(
    readerSeamlessProvider.select(
      (state) => (
        startSlot: state.currentChapterStartSlot,
        slotCount: state.currentChapterSlotCount,
      ),
    ),
  );
}
