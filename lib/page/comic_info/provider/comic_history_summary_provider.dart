import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'comic_history_summary_provider.g.dart';

/// 单次进入漫画详情页时的阅读历史摘要（横幅与 FAB 的唯一展示源）。
///
/// 通过 `ComicInfoPage` 局部 `ProviderScope` 隔离；阅读页通过
/// `onHistorySummaryChanged` 回调写入，若详情页已销毁则 `ref.mounted` 自动跳过。
@Riverpod(keepAlive: true)
class ComicHistorySummary extends _$ComicHistorySummary {
  @override
  String build() => '';

  void setSummary(String value) {
    if (!ref.mounted || state == value) return;
    state = value;
  }
}

/// 是否有阅读历史摘要（原子派生 Provider，供 FAB / 按钮细粒度订阅）。
@Riverpod(keepAlive: true, dependencies: [ComicHistorySummary])
bool comicHasHistorySummary(Ref ref) =>
    ref.watch(comicHistorySummaryProvider.select((s) => s.isNotEmpty));
