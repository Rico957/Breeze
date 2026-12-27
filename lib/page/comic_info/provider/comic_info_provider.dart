import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:zephyr/i18n/strings.g.dart';
import 'package:zephyr/main.dart';
import 'package:zephyr/object_box/model.dart';
import 'package:zephyr/page/comic_info/json/normal/normal_comic_all_info.dart';
import 'package:zephyr/page/comic_info/method/get_plugin_detail.dart';
import 'package:zephyr/page/comic_info/models/collect_comic.dart';
import 'package:zephyr/page/comic_info/provider/comic_history_summary_provider.dart';
import 'package:zephyr/plugin/local_comic_plugin.dart';
import 'package:zephyr/service/download/download_chapter_isolate.dart';
import 'package:zephyr/service/reader/comic_read_chapter_repository.dart';
import 'package:zephyr/type/enum.dart';
import 'package:zephyr/util/error/error_filter.dart';

part 'comic_info_provider.freezed.dart';
part 'comic_info_provider.g.dart';

enum GetComicInfoStatus { initial, success, failure }

@freezed
abstract class GetComicInfoState with _$GetComicInfoState {
  const factory GetComicInfoState({
    @Default(GetComicInfoStatus.initial) GetComicInfoStatus status,
    NormalComicAllInfo? allInfo,
    // 用来存储漫画的原本的信息
    dynamic comicInfo,
    String? comicId,
    // 本地收藏状态与详情同一次更新：首帧就要显示正确状态，
    // 不再由页面先渲染「未收藏」再异步查库跳变。
    @Default(false) bool localCollected,
    // 已读章节集合与详情一起返回，章节已读灰标首帧即正确；
    // 之后由 notifier 订阅 SQLite 表变更持续刷新。
    @Default(<String>{}) Set<String> readChapterIds,
    @Default('') String result,
  }) = _GetComicInfoState;
}

/// 漫画详情状态机 Notifier。
///
/// 通过 `ComicInfoPage` 局部 `ProviderScope` 隔离，支持递归压栈打开多本漫画。
@Riverpod(keepAlive: true, dependencies: [ComicHistorySummary])
class ComicInfoNotifier extends _$ComicInfoNotifier {
  StreamSubscription<void>? _readChapterChanges;

  /// 当前详情对应的漫画键；已读表变化时按它重查章节集合。
  String? _readFrom;
  String? _readComicId;

  /// 已读表变更计数：详情加载期间有写入时，据此丢弃预读的旧快照。
  int _readChapterRevision = 0;

  /// 单调递增代次（替代 `restartable()`）。
  int _loadGeneration = 0;
  int _readRefreshGeneration = 0;

  @override
  GetComicInfoState build() {
    _readChapterChanges?.cancel();
    _readChapterChanges = ComicReadChapterRepository.instance.changes.listen(
      (_) => _onReadChapterTableChanged(),
    );
    ref.onDispose(() {
      _loadGeneration++;
      _readRefreshGeneration++;
      unawaited(_readChapterChanges?.cancel());
      _readChapterChanges = null;
    });
    return const GetComicInfoState();
  }

  void _onReadChapterTableChanged() {
    _readChapterRevision++;
    if (_readFrom == null || _readComicId == null || !ref.mounted) return;
    unawaited(_refreshReadChapterIds());
  }

  Future<void> _refreshReadChapterIds() async {
    final gen = ++_readRefreshGeneration;
    final from = _readFrom;
    final comicId = _readComicId;
    if (from == null || comicId == null) return;
    final ids = await _readReadChapterIds(from, comicId);
    if (!ref.mounted || gen != _readRefreshGeneration) return;
    if (_readFrom != from || _readComicId != comicId) return;
    if (ids.length == state.readChapterIds.length &&
        ids.containsAll(state.readChapterIds)) {
      return;
    }
    state = state.copyWith(readChapterIds: ids);
  }

  Future<void> load({
    required String comicId,
    required String from,
    required ComicEntryType type,
    Map<String, dynamic>? extern,
  }) async {
    final gen = ++_loadGeneration;
    try {
      if (!ref.mounted) return;
      state = state.copyWith(status: GetComicInfoStatus.initial);

      final inputComicId = comicId;
      final readRevisionBeforePrefetch = _readChapterRevision;
      final collectedForInputId = _readLocalCollected(from, inputComicId);
      final historyForInputId = _readHistory(from, inputComicId);
      final readIdsForInputId = _readReadChapterIds(from, inputComicId);

      late NormalComicAllInfo normalComicInfo;
      late String resolvedComicId;
      dynamic comicInfo;
      NormalComicAllInfo? downloadedInfo;

      final readLocalDownload =
          type == ComicEntryType.download || isLocalComicPluginId(from);
      if (readLocalDownload) {
        final task = DownloadComicInfoTask(downloadKey: '$from:$inputComicId');
        final downloaded = await database.runInIsolateWithDb(
          (db) => readDownloadedComicInfoInWorker(db, task),
        );
        if (!ref.mounted || gen != _loadGeneration) return;
        comicInfo = downloaded.record;
        downloadedInfo = downloaded.info;
      }

      if (comicInfo == null && isLocalComicPluginId(from)) {
        throw StateError(t.comicEdit.notFound);
      }

      if (comicInfo == null) {
        final pluginResult = await getComicDetailByPlugin(
          inputComicId,
          from,
          extern: extern,
        );
        if (!ref.mounted || gen != _loadGeneration) return;
        comicInfo = pluginResult.source;
        normalComicInfo = pluginResult.normalInfo;
        resolvedComicId = pluginResult.comicId;
      } else {
        final download = comicInfo as UnifiedComicDownload;
        normalComicInfo = downloadedInfo!;
        resolvedComicId = download.comicId;
      }

      final reusePrefetch = resolvedComicId == inputComicId;
      final localCollected = reusePrefetch
          ? await collectedForInputId
          : await _readLocalCollected(from, resolvedComicId);
      final history = reusePrefetch
          ? await historyForInputId
          : await _readHistory(from, resolvedComicId);
      if (!ref.mounted || gen != _loadGeneration) return;

      final readFrom = from.trim();
      _readFrom = readFrom;
      _readComicId = resolvedComicId;
      var readRevision = reusePrefetch
          ? readRevisionBeforePrefetch
          : _readChapterRevision;
      var readChapterIds = reusePrefetch
          ? await readIdsForInputId
          : await _readReadChapterIds(readFrom, resolvedComicId);
      while (_readChapterRevision != readRevision) {
        if (!ref.mounted || gen != _loadGeneration) return;
        readRevision = _readChapterRevision;
        readChapterIds = await _readReadChapterIds(readFrom, resolvedComicId);
      }
      if (!ref.mounted || gen != _loadGeneration) return;

      final historySummary = _buildHistorySummary(history, normalComicInfo.eps);

      // 先刷新历史展示源再更新 success：横幅与 FAB 首帧即可正确。
      ref.read(comicHistorySummaryProvider.notifier).setSummary(historySummary);
      state = state.copyWith(
        status: GetComicInfoStatus.success,
        allInfo: normalComicInfo,
        comicInfo: comicInfo,
        comicId: resolvedComicId,
        localCollected: localCollected,
        readChapterIds: readChapterIds,
      );
    } catch (e, s) {
      logger.e(e, stackTrace: s);
      if (!ref.mounted || gen != _loadGeneration) return;
      state = state.copyWith(
        status: GetComicInfoStatus.failure,
        result: normalizeSearchErrorMessage(e),
      );
    }
  }

  Future<bool> _readLocalCollected(String from, String comicId) async {
    try {
      return await isLocalComicCollected(from: from, comicId: comicId);
    } catch (e, s) {
      logger.e(e, stackTrace: s);
      return false;
    }
  }

  Future<UnifiedComicHistory?> _readHistory(String from, String comicId) async {
    try {
      final history = await database.histories.getByKey(
        '${from.trim()}:$comicId',
      );
      if (history == null || history.deleted) return null;
      return history;
    } catch (e, s) {
      logger.e(e, stackTrace: s);
      return null;
    }
  }

  Future<Set<String>> _readReadChapterIds(String from, String comicId) async {
    try {
      return await ComicReadChapterRepository.instance.readChapterIds(
        source: from,
        comicId: comicId,
      );
    } catch (e, s) {
      logger.e(e, stackTrace: s);
      return const <String>{};
    }
  }

  String _buildHistorySummary(UnifiedComicHistory? history, List<Ep> chapters) {
    if (history == null) return '';
    final chapterTitle = history.chapterTitle.isNotEmpty
        ? history.chapterTitle
        : '';
    int? order;
    if (history.chapterId.isNotEmpty) {
      final matched = chapters.cast<Ep?>().firstWhere(
        (ep) => ep?.id == history.chapterId,
        orElse: () => null,
      );
      order = matched?.order;
    }
    final prefix = (order != null && order > 0) ? '$order-' : '';
    return '$prefix$chapterTitle / '
        '${history.pageIndex - 1} / '
        '${history.lastReadAt.toLocal().toString().substring(0, 19)}';
  }
}

/// 单个章节是否已读的按需派生 Provider（避免已读集合变化重建整页）。
@Riverpod(dependencies: [ComicInfoNotifier])
bool comicChapterIsRead(Ref ref, String chapterKey) {
  return ref.watch(
    comicInfoProvider.select((s) => s.readChapterIds.contains(chapterKey)),
  );
}
