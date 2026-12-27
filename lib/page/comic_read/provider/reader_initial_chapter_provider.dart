import 'dart:ui' show Size;

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:zephyr/main.dart';
import 'package:zephyr/page/comic_read/method/get_local_info.dart';
import 'package:zephyr/page/comic_read/method/get_plugin_read_snapshot.dart';
import 'package:zephyr/page/comic_read/method/image_size_cache_store.dart';
import 'package:zephyr/page/comic_read/model/normal_comic_ep_info.dart';
import 'package:zephyr/page/comic_read/provider/reader_session_config.dart';
import 'package:zephyr/util/error/error_filter.dart';

part 'reader_initial_chapter_provider.g.dart';

/// 离线章节未下载时抛出的语义异常，供错误页展示「章节未下载」空状态。
class ReaderChapterMissingException implements Exception {
  const ReaderChapterMissingException();

  @override
  String toString() => 'no element';
}

/// 首章加载完成后的只读数据包（章节内容 + 持久化图片尺寸）。
class LoadedInitialChapter {
  const LoadedInitialChapter({
    required this.epInfo,
    required this.chapterOrder,
    required this.pageKeys,
    required this.persistedSizes,
  });

  final NormalComicEpInfo epInfo;
  final int chapterOrder;
  final List<String> pageKeys;
  final Map<int, Size> persistedSizes;
}

/// 生成单章的稳定图片尺寸持久化键列表。
List<String> buildReaderPageKeys({
  required String comicId,
  required NormalComicEpInfo epInfo,
}) {
  return List<String>.generate(epInfo.length, (index) {
    if (index >= epInfo.docs.length) {
      return '$comicId|${epInfo.epId}|index_$index';
    }
    final doc = epInfo.docs[index];
    final imageId = doc.id.isNotEmpty
        ? doc.id
        : (doc.originalName.isNotEmpty ? doc.originalName : doc.path);
    return '$comicId|${epInfo.epId}|$imageId';
  }, growable: false);
}

/// 首章异步加载 Provider（Riverpod 原生 `FutureProvider` / `AsyncValue`）。
///
/// - 替代原手写 `Status { initial, success, failure }` 状态机；
/// - 重试直接调用 `ref.invalidate(readerInitialChapterProvider)`；
/// - 下游 `readerImageSizeProvider` 与 `readerSeamlessProvider` 直接 `watch` 本 Provider，
///   加载完成后自动完成水合与初始化，不再由 Widget 手动 `bootstrap`。
@Riverpod(keepAlive: true, dependencies: [readerSessionConfig])
Future<LoadedInitialChapter?> readerInitialChapter(Ref ref) async {
  final config = ref.watch(readerSessionConfigProvider);
  if (config == null) return null;

  try {
    final NormalComicEpInfo epInfo;
    if (config.isDownloadEntry) {
      epInfo = await getPluginInfoFromLocal(
        config.from,
        config.comicId,
        config.initialOrder,
      );
    } else {
      epInfo = await getPluginReadSnapshot(
        config.comicId,
        config.initialOrder,
        config.from,
        config.comicInfo,
        config.chapterId,
        config.requestId,
        config.logicalKey,
        config.storageChapterId,
        config.chapterExtern,
      );
    }

    final pageKeys = buildReaderPageKeys(
      comicId: config.comicId,
      epInfo: epInfo,
    );
    Map<int, Size> persistedSizes = const <int, Size>{};
    try {
      persistedSizes = await ImageSizeCacheStore(
        sourceTag: config.from,
        pageKeys: pageKeys,
      ).readIndexedSizes(pageKeys: pageKeys, count: epInfo.length);
    } catch (_) {}

    return LoadedInitialChapter(
      epInfo: epInfo,
      chapterOrder: config.initialOrder,
      pageKeys: pageKeys,
      persistedSizes: persistedSizes,
    );
  } on StateError {
    throw const ReaderChapterMissingException();
  } catch (e, st) {
    logger.e(e, stackTrace: st);
    throw Exception(normalizeSearchErrorMessage(e));
  }
}
