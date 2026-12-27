import 'dart:async';

import 'package:flutter/widgets.dart' show Size;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:zephyr/main.dart';
import 'package:zephyr/page/comic_read/method/image_size_cache_store.dart';
import 'package:zephyr/page/comic_read/provider/reader_initial_chapter_provider.dart';
import 'package:zephyr/page/comic_read/provider/reader_session_config.dart';
import 'package:zephyr/page/comic_read/widgets/layout/read_layout.dart';

part 'reader_image_size_provider.g.dart';

class ImageSizeState {
  final Map<int, Size> sizeCache;
  final Set<int> resolvedIndices;
  final double defaultWidth;
  final double defaultHeight;

  const ImageSizeState({
    this.sizeCache = const <int, Size>{},
    this.resolvedIndices = const <int>{},
    this.defaultWidth = 400.0,
    this.defaultHeight = 480.0,
  });

  Size getSizeValue(int index) {
    return sizeCache[index] ?? Size(defaultWidth, defaultHeight);
  }
}

/// 图片尺寸运行时缓存与防抖落盘 Notifier。
///
/// 直接订阅 [readerInitialChapterProvider]：首章与本地缓存就绪时自动水合，
/// 不再需要 Widget 层手动调 `configureForChapter`；退出阅读页时通过
/// `ref.onDispose` 自动把未落盘尺寸写入磁盘。
@Riverpod(
  keepAlive: true,
  dependencies: [readerSessionConfig, readerInitialChapter],
)
class ReaderImageSize extends _$ReaderImageSize {
  static const Duration _saveDebounceDuration = Duration(milliseconds: 300);

  ReaderImageSize({this.initialState});

  factory ReaderImageSize.withInitial({
    required double defaultWidth,
    required int count,
    required String sourceTag,
    required List<String> pageKeys,
    required int chapterOrder,
    Map<int, Size>? persistedCache,
  }) {
    final notifier = ReaderImageSize(
      initialState: buildInitialImageSizeState(
        defaultWidth: defaultWidth,
        count: count,
        chapterOrder: chapterOrder,
        persistedCache: persistedCache,
      ),
    );
    notifier._count = count;
    notifier._sourceTag = sourceTag;
    notifier._pageKeys = pageKeys;
    notifier._chapterOrder = chapterOrder;
    notifier._cacheStore = ImageSizeCacheStore(
      sourceTag: sourceTag,
      pageKeys: pageKeys,
    );
    notifier._hydrateOnInit = persistedCache == null;
    return notifier;
  }

  final ImageSizeState? initialState;

  int _count = 0;
  String _sourceTag = '';
  List<String> _pageKeys = const <String>[];
  int _chapterOrder = 0;
  ImageSizeCacheStore? _cacheStore;
  bool _hydrateOnInit = false;

  Timer? _saveTimer;
  bool _hasPendingSave = false;
  bool _isFlushing = false;
  bool _isDisposed = false;
  ImageSizeState _latestState = const ImageSizeState();

  bool get isDisposed => _isDisposed || !ref.mounted;

  @override
  ImageSizeState build() {
    _isDisposed = false;
    ref.onDispose(() {
      _saveTimer?.cancel();
      unawaited(_flushBeforeDispose());
    });

    if (initialState != null) {
      if (_hydrateOnInit) {
        _hydrateOnInit = false;
        unawaited(_hydrateFromDisk());
      }
      _latestState = initialState!;
      return _latestState;
    }

    final config = ref.watch(readerSessionConfigProvider);
    final loaded = ref.watch(
      readerInitialChapterProvider.select((value) => value.asData?.value),
    );
    if (config == null || loaded == null) {
      _latestState = const ImageSizeState();
      return _latestState;
    }

    _count = loaded.epInfo.length;
    _sourceTag = config.from;
    _pageKeys = loaded.pageKeys;
    _chapterOrder = loaded.chapterOrder;
    _cacheStore = ImageSizeCacheStore(
      sourceTag: config.from,
      pageKeys: loaded.pageKeys,
    );

    _latestState = buildInitialImageSizeState(
      defaultWidth: config.initialViewportWidth,
      count: loaded.epInfo.length,
      chapterOrder: loaded.chapterOrder,
      persistedCache: loaded.persistedSizes,
    );
    return _latestState;
  }

  ({Size size, bool isCached}) getSize(int index) {
    final current = state;
    final size =
        current.sizeCache[index] ??
        Size(current.defaultWidth, current.defaultHeight);
    final isCached = current.resolvedIndices.contains(index);
    return (size: size, isCached: isCached);
  }

  Size getSizeValue(int index) => state.getSizeValue(index);

  double get defaultHeight => state.defaultHeight;

  void updateSize(int index, Size newSize) {
    if (isDisposed) return;
    final current = state;
    final isAlreadyResolved = current.resolvedIndices.contains(index);
    final isSizeChanged = current.sizeCache[index] != newSize;

    if (!isAlreadyResolved || isSizeChanged) {
      final newCache = Map<int, Size>.from(current.sizeCache);
      newCache[index] = newSize;
      final newResolved = Set<int>.from(current.resolvedIndices)..add(index);

      final nextState = ImageSizeState(
        sizeCache: newCache,
        resolvedIndices: newResolved,
        defaultWidth: current.defaultWidth,
        defaultHeight: current.defaultHeight,
      );
      _latestState = nextState;
      state = nextState;
      _markDirtyAndScheduleSave();
    }
  }

  Future<void> _hydrateFromDisk() async {
    final store = _cacheStore;
    if (store == null) return;
    try {
      final persisted = await store.readIndexedSizes(
        pageKeys: _pageKeys,
        count: _count,
      );
      if (persisted.isEmpty || isDisposed) return;

      final current = state;
      final newCache = Map<int, Size>.from(current.sizeCache);
      final newResolved = Set<int>.from(current.resolvedIndices);
      var changed = false;

      for (final entry in persisted.entries) {
        final cacheIndex = resolveStableSizeCacheIndex(
          chapterOrder: _chapterOrder,
          localPageIndex: entry.key,
        );
        newCache[cacheIndex] = entry.value;
        newResolved.add(cacheIndex);
        changed = true;
      }

      if (changed && !isDisposed) {
        final nextState = ImageSizeState(
          sizeCache: newCache,
          resolvedIndices: newResolved,
          defaultWidth: current.defaultWidth,
          defaultHeight: current.defaultHeight,
        );
        _latestState = nextState;
        state = nextState;
      }
    } catch (_) {}
  }

  void _markDirtyAndScheduleSave() {
    if (_cacheStore == null) return;
    _hasPendingSave = true;
    _saveTimer?.cancel();
    _saveTimer = Timer(_saveDebounceDuration, () {
      unawaited(flushNow());
    });
  }

  Future<void> _flushBeforeDispose() async {
    final snapshot = _hasPendingSave && !_isDisposed ? _latestState : null;
    _isDisposed = true;
    if (snapshot == null) return;
    await _writeSnapshot(snapshot);
  }

  Future<void> flushNow() async {
    if (isDisposed || !_hasPendingSave || _isFlushing) return;
    await _writeSnapshot(_latestState);
  }

  Future<void> _writeSnapshot(ImageSizeState snapshot) async {
    final store = _cacheStore;
    if (store == null || _isFlushing) return;

    _isFlushing = true;
    _hasPendingSave = false;
    try {
      final localSizes = <int, Size>{};
      final localResolved = <int>{};
      final max = _count < _pageKeys.length ? _count : _pageKeys.length;
      for (var i = 0; i < max; i++) {
        final runtimeIndex = resolveStableSizeCacheIndex(
          chapterOrder: _chapterOrder,
          localPageIndex: i,
        );
        if (!snapshot.resolvedIndices.contains(runtimeIndex)) continue;
        final size = snapshot.sizeCache[runtimeIndex];
        if (size == null) continue;
        localSizes[i] = size;
        localResolved.add(i);
      }
      await store.write(
        pageKeys: _pageKeys,
        sizeCache: localSizes,
        resolvedIndices: localResolved,
        count: _count,
      );
    } catch (e, st) {
      logger.e(e, stackTrace: st);
      _hasPendingSave = true;
    } finally {
      _isFlushing = false;
    }
  }

  Future<({int recordCount, int fileBytes, String filePath})>
  getCacheStats() async {
    final store = _cacheStore;
    if (store == null) {
      return (recordCount: 0, fileBytes: 0, filePath: '');
    }
    return store.getStats();
  }

  Future<void> debugPrintCacheStats() async {
    final stats = await getCacheStats();
    logger.d(
      '[ImageSizeCache] source=$_sourceTag records=${stats.recordCount} bytes=${stats.fileBytes} path=${stats.filePath}',
    );
  }

  static ImageSizeState buildInitialImageSizeState({
    required double defaultWidth,
    required int count,
    required int chapterOrder,
    Map<int, Size>? persistedCache,
  }) {
    final double defaultHeight = defaultWidth * 1.2;
    final initialCache = <int, Size>{};
    final initialResolved = <int>{};

    for (var i = 0; i < count; i++) {
      initialCache[i] = Size(defaultWidth, defaultHeight);
    }

    if (persistedCache != null && persistedCache.isNotEmpty) {
      for (final entry in persistedCache.entries) {
        if (entry.key < 0 || entry.key >= count) continue;
        final cacheIndex = resolveStableSizeCacheIndex(
          chapterOrder: chapterOrder,
          localPageIndex: entry.key,
        );
        initialCache[cacheIndex] = entry.value;
        initialResolved.add(cacheIndex);
      }
    }

    return ImageSizeState(
      sizeCache: initialCache,
      resolvedIndices: initialResolved,
      defaultWidth: defaultWidth,
      defaultHeight: defaultHeight,
    );
  }
}

/// 单张图片槽位尺寸的按需 family Provider（autoDispose）。
///
/// 槽位滚出屏幕释放后自动回收订阅；仅当该 [cacheIndex] 对应尺寸变化时通知。
@Riverpod(dependencies: [ReaderImageSize])
Size readerSlotImageSize(Ref ref, int cacheIndex) {
  return ref.watch(
    readerImageSizeProvider.select((state) => state.getSizeValue(cacheIndex)),
  );
}

/// 条漫双页槽位左右两张图片尺寸的按需 family Provider（autoDispose）。
@Riverpod(dependencies: [ReaderImageSize])
(Size, Size) readerDoubleSlotImageSize(
  Ref ref, {
  int? leftCacheIndex,
  int? rightCacheIndex,
}) {
  return ref.watch(
    readerImageSizeProvider.select(
      (state) => (
        leftCacheIndex != null
            ? state.getSizeValue(leftCacheIndex)
            : const Size(0, 0),
        rightCacheIndex != null
            ? state.getSizeValue(rightCacheIndex)
            : const Size(0, 0),
      ),
    ),
  );
}
