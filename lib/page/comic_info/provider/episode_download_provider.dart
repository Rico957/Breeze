import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:zephyr/page/download/models/download_chapter.dart';

part 'episode_download_provider.g.dart';

/// 章节下载状态（详情页章节行右侧按钮用）。
enum ChapterDownloadStatus {
  notDownloaded,
  queued,
  downloading,
  failed,
  downloaded,
}

/// 单个章节的未完成任务快照。
class ChapterTaskSnap {
  const ChapterTaskSnap({
    required this.isDownloading,
    required this.isFailed,
    this.progress,
  });

  final bool isDownloading;
  final bool isFailed;
  final double? progress;

  @override
  bool operator ==(Object other) {
    return other is ChapterTaskSnap &&
        other.isDownloading == isDownloading &&
        other.isFailed == isFailed &&
        other.progress == progress;
  }

  @override
  int get hashCode => Object.hash(isDownloading, isFailed, progress);
}

/// 章节下载状态：已下载 id 集合 + 未完成任务快照表。
class EpisodeDownloadStatusState {
  const EpisodeDownloadStatusState({
    this.downloadedIds = const {},
    this.taskSnaps = const {},
  });

  final Set<String> downloadedIds;
  final Map<String, ChapterTaskSnap> taskSnaps;

  EpisodeDownloadStatusState copyWith({
    Set<String>? downloadedIds,
    Map<String, ChapterTaskSnap>? taskSnaps,
  }) {
    return EpisodeDownloadStatusState(
      downloadedIds: downloadedIds ?? this.downloadedIds,
      taskSnaps: taskSnaps ?? this.taskSnaps,
    );
  }

  bool _sameIds(Set<String> other) {
    if (identical(downloadedIds, other)) return true;
    if (downloadedIds.length != other.length) return false;
    return downloadedIds.containsAll(other);
  }

  bool _sameSnaps(Map<String, ChapterTaskSnap> other) {
    if (identical(taskSnaps, other)) return true;
    if (taskSnaps.length != other.length) return false;
    for (final entry in taskSnaps.entries) {
      if (other[entry.key] != entry.value) return false;
    }
    return true;
  }

  @override
  bool operator ==(Object other) {
    return other is EpisodeDownloadStatusState &&
        _sameIds(other.downloadedIds) &&
        _sameSnaps(other.taskSnaps);
  }

  @override
  int get hashCode =>
      Object.hash(Object.hashAllUnordered(downloadedIds), taskSnaps.length);

  bool isDownloaded(DownloadChapter chapter) {
    if (downloadedIds.contains(chapter.id)) return true;
    if (downloadedIds.contains(chapter.effectiveRequestId)) return true;
    return downloadedIds.contains(chapter.order.toString());
  }

  ChapterDownloadStatus statusOf(DownloadChapter chapter) {
    if (isDownloaded(chapter)) {
      return ChapterDownloadStatus.downloaded;
    }
    final snap = taskSnaps[chapter.id] ?? taskSnaps[chapter.effectiveRequestId];
    if (snap == null) return ChapterDownloadStatus.notDownloaded;
    if (snap.isDownloading) return ChapterDownloadStatus.downloading;
    if (snap.isFailed) return ChapterDownloadStatus.failed;
    return ChapterDownloadStatus.queued;
  }

  double? progressOf(DownloadChapter chapter) {
    return (taskSnaps[chapter.id] ?? taskSnaps[chapter.effectiveRequestId])
        ?.progress;
  }
}

/// 章节下载状态 Notifier（行级 UI 只订阅自己那一章的 `(status, progress)`）。
@Riverpod(keepAlive: true)
class EpisodeDownloadStatus extends _$EpisodeDownloadStatus {
  @override
  EpisodeDownloadStatusState build() => const EpisodeDownloadStatusState();

  void update({
    Set<String>? downloadedIds,
    Map<String, ChapterTaskSnap>? taskSnaps,
  }) {
    if (!ref.mounted) return;
    final next = state.copyWith(
      downloadedIds: downloadedIds,
      taskSnaps: taskSnaps,
    );
    if (next == state) return;
    state = next;
  }
}

/// 章节多选态版本号 Notifier（只在进入/切换/全选/清空/退出选择时 +1）。
@Riverpod(keepAlive: true)
class EpisodeSelection extends _$EpisodeSelection {
  @override
  int build() => 0;

  void bump() {
    if (!ref.mounted) return;
    state = state + 1;
  }
}

/// 单章下载状态与进度的细粒度派生 Provider。
@Riverpod(dependencies: [EpisodeDownloadStatus])
(ChapterDownloadStatus, double?) episodeChapterDownloadStatus(
  Ref ref, {
  required String id,
  required String requestId,
  required int order,
}) {
  return ref.watch(
    episodeDownloadStatusProvider.select((s) {
      final downloaded =
          s.downloadedIds.contains(id) ||
          s.downloadedIds.contains(requestId) ||
          s.downloadedIds.contains(order.toString());
      final snap = s.taskSnaps[id] ?? s.taskSnaps[requestId];
      if (downloaded) return (ChapterDownloadStatus.downloaded, snap?.progress);
      if (snap == null) return (ChapterDownloadStatus.notDownloaded, null);
      if (snap.isDownloading) {
        return (ChapterDownloadStatus.downloading, snap.progress);
      }
      if (snap.isFailed) return (ChapterDownloadStatus.failed, snap.progress);
      return (ChapterDownloadStatus.queued, snap.progress);
    }),
  );
}
