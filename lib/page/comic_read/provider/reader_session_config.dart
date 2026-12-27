import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:zephyr/cubit/string_select.dart';
import 'package:zephyr/page/comic_info/method/get_plugin_detail.dart';
import 'package:zephyr/page/comic_read/domain/reader_chapter_catalog.dart';
import 'package:zephyr/page/comic_read/type/chapter_extern.dart';
import 'package:zephyr/type/enum.dart';

part 'reader_session_config.g.dart';

/// 单次进入阅读页时的不可变会话配置。
///
/// 通过阅读页根节点 `ProviderScope` 的 `overrides` 注入，
/// 替代原先在路由、Bloc、Cubit、Controller 之间层层透传的 10+ 构造参数。
class ReaderSessionConfig {
  const ReaderSessionConfig({
    required this.comicId,
    required this.initialOrder,
    this.chapterId = '',
    this.requestId = '',
    this.storageChapterId = '',
    this.logicalKey = '',
    this.chapterExtern = const <String, dynamic>{},
    required this.epsNumber,
    required this.from,
    required this.type,
    required this.comicInfo,
    this.stringSelectCubit,
    this.initialViewportWidth = 400.0,
  });

  final String comicId;
  final int initialOrder;
  final String chapterId;
  final String requestId;
  final String storageChapterId;
  final String logicalKey;
  final ChapterExtern chapterExtern;
  final int epsNumber;
  final String from;
  final ComicEntryType type;
  final dynamic comicInfo;
  final StringSelectCubit? stringSelectCubit;
  final double initialViewportWidth;

  bool get isDownloadEntry =>
      type == ComicEntryType.download ||
      type == ComicEntryType.historyAndDownload;

  bool get isHistoryEntry =>
      type == ComicEntryType.history ||
      type == ComicEntryType.historyAndDownload;

  ComicEntryType get resolvedJumpEntryType {
    if (type == ComicEntryType.historyAndDownload) {
      return ComicEntryType.download;
    }
    if (type == ComicEntryType.history) {
      return ComicEntryType.normal;
    }
    return type;
  }
}

/// 当前阅读页会话配置。
///
/// 在 `ComicReadPage` 的局部 `ProviderScope` 中通过 `overrideWithValue` 注入；
/// 独立组件测试未注入时默认返回 `null`。
@Riverpod(keepAlive: true)
ReaderSessionConfig? readerSessionConfig(Ref ref) => null;

/// 当前漫画的只读章节目录索引（直接由会话配置派生）。
@Riverpod(keepAlive: true, dependencies: [readerSessionConfig])
ReaderChapterCatalog readerChapterCatalog(Ref ref) {
  final config = ref.watch(readerSessionConfigProvider);
  if (config == null) {
    return ReaderChapterCatalog.fromRefs(const <UnifiedComicChapterRef>[]);
  }
  return ReaderChapterCatalog.fromComicInfo(config.comicInfo, config.from);
}
