import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:zephyr/page/comic_info/provider/comic_history_summary_provider.dart';
import 'package:zephyr/page/comic_info/provider/comic_info_provider.dart';
import 'package:zephyr/page/comic_info/provider/episode_download_provider.dart';

export 'package:zephyr/page/comic_info/provider/comic_history_summary_provider.dart';
export 'package:zephyr/page/comic_info/provider/comic_info_provider.dart';
export 'package:zephyr/page/comic_info/provider/comic_preview_provider.dart';
export 'package:zephyr/page/comic_info/provider/episode_download_provider.dart';

/// 为单次进入漫画详情页构造完全隔离的局部 `ProviderScope` overrides。
List<Override> buildComicInfoScopeOverrides() {
  return [
    comicHistorySummaryProvider.overrideWith(ComicHistorySummary.new),
    comicInfoProvider.overrideWith(ComicInfoNotifier.new),
    episodeDownloadStatusProvider.overrideWith(EpisodeDownloadStatus.new),
    episodeSelectionProvider.overrideWith(EpisodeSelection.new),
  ];
}
