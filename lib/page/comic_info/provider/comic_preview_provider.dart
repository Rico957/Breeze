import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:zephyr/main.dart';
import 'package:zephyr/page/comic_info/method/get_plugin_detail.dart';
import 'package:zephyr/page/comic_info/models/comic_preview.dart';
import 'package:zephyr/page/comic_info/models/unified_plugin_preview.dart';
import 'package:zephyr/util/error/error_filter.dart';

part 'comic_preview_provider.freezed.dart';
part 'comic_preview_provider.g.dart';

enum ComicPreviewStatus {
  initial,
  success,
  failure,
  loadingMore,
  getMoreFailure,
}

@freezed
abstract class ComicPreviewState with _$ComicPreviewState {
  const factory ComicPreviewState({
    @Default(ComicPreviewStatus.initial) ComicPreviewStatus status,
    @Default(<UnifiedPluginPreviewItem>[]) List<UnifiedPluginPreviewItem> items,
    @Default(0) int page,
    @Default(false) bool hasReachedMax,
    @Default(<String, dynamic>{}) Map<String, dynamic> pluginExtern,
    @Default('') String result,
  }) = _ComicPreviewState;
}

class ComicPreviewConfig {
  const ComicPreviewConfig({
    required this.comicId,
    required this.from,
    required this.capability,
    this.extern = const <String, dynamic>{},
  });

  final String comicId;
  final String from;
  final ComicPreviewCapability capability;
  final Map<String, dynamic> extern;
}

@Riverpod(keepAlive: true)
ComicPreviewConfig? comicPreviewConfig(Ref ref) => null;

/// 漫画预览图分页 Notifier（替代 `ComicPreviewBloc` + `throttleDroppable(100ms)`）。
@Riverpod(keepAlive: true, dependencies: [comicPreviewConfig])
class ComicPreview extends _$ComicPreview {
  static const Duration _throttleDuration = Duration(milliseconds: 100);

  bool _isFetching = false;
  DateTime? _lastTriggerAt;

  @override
  ComicPreviewState build() => const ComicPreviewState();

  ComicPreviewConfig? get config => ref.read(comicPreviewConfigProvider);

  String get comicId => config?.comicId ?? '';
  String get from => config?.from ?? '';

  Future<void> load({bool loadMore = false}) async {
    final cfg = ref.read(comicPreviewConfigProvider);
    if (cfg == null || !ref.mounted) return;

    final now = DateTime.now();
    if (_isFetching) return;
    if (_lastTriggerAt != null &&
        now.difference(_lastTriggerAt!) < _throttleDuration) {
      return;
    }
    if (loadMore &&
        (state.hasReachedMax ||
            state.status == ComicPreviewStatus.loadingMore)) {
      return;
    }

    _isFetching = true;
    _lastTriggerAt = now;
    final page = loadMore ? state.page + 1 : 1;
    state = state.copyWith(
      status: loadMore
          ? ComicPreviewStatus.loadingMore
          : ComicPreviewStatus.initial,
    );

    final requestExtern = loadMore
        ? state.pluginExtern
        : {...cfg.extern, ...cfg.capability.extern};

    try {
      final response = await getComicPreviewByPlugin(
        cfg.comicId,
        page,
        cfg.from,
        extern: requestExtern,
      );
      if (!ref.mounted) return;
      final items = loadMore
          ? _appendUnique(state.items, response.items)
          : response.items;
      final hasNoProgress =
          response.items.isEmpty ||
          (loadMore &&
              (items.length == state.items.length ||
                  response.paging.page <= state.page));
      final hasReachedMax =
          response.paging.hasReachedMax ||
          (response.paging.pages > 0 &&
              response.paging.page >= response.paging.pages) ||
          hasNoProgress;

      state = state.copyWith(
        status: ComicPreviewStatus.success,
        items: items,
        page: response.paging.page,
        hasReachedMax: hasReachedMax,
        pluginExtern: response.extern,
        result: '',
      );
    } catch (error, stackTrace) {
      logger.e(error, stackTrace: stackTrace);
      if (!ref.mounted) return;
      state = state.copyWith(
        status: loadMore
            ? ComicPreviewStatus.getMoreFailure
            : ComicPreviewStatus.failure,
        result: normalizeSearchErrorMessage(error),
      );
    } finally {
      _isFetching = false;
    }
  }

  List<UnifiedPluginPreviewItem> _appendUnique(
    List<UnifiedPluginPreviewItem> current,
    List<UnifiedPluginPreviewItem> incoming,
  ) {
    final result = List<UnifiedPluginPreviewItem>.from(current);
    final keys = result.map(_itemKey).toSet();
    for (final item in incoming) {
      if (keys.add(_itemKey(item))) {
        result.add(item);
      }
    }
    return result;
  }

  String _itemKey(UnifiedPluginPreviewItem item) {
    if (item.id.trim().isNotEmpty) return 'id:${item.id}';
    return 'path:${item.path}|url:${item.url}';
  }
}
