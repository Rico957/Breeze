import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:zephyr/config/global/global_setting.dart';
import 'package:zephyr/main.dart';
import 'package:zephyr/page/search/provider/search_query_provider.dart';
import 'package:zephyr/page/search_result/method/get_plugin_result.dart';
import 'package:zephyr/page/search_result/models/bloc_state.dart';
import 'package:zephyr/page/search_result/models/models.dart';
import 'package:zephyr/type/pipe.dart';
import 'package:zephyr/util/async/worker_pool.dart';
import 'package:zephyr/util/error/error_filter.dart';
import 'package:zephyr/util/rust/rust_loader.dart';
import 'package:zephyr/util/text/chinese_convert.dart';

part 'search_result_provider.freezed.dart';
part 'search_result_provider.g.dart';

enum SearchStatus { initial, success, failure, loadingMore, getMoreFailure }

@freezed
abstract class SearchEvent with _$SearchEvent {
  const factory SearchEvent({
    @Default(SearchStatus.initial) SearchStatus status,
    @Default(SearchStates()) SearchStates searchStates,
    @Default(1) int page,
  }) = _SearchEvent;

  factory SearchEvent.fromJson(Map<String, dynamic> json) =>
      _$SearchEventFromJson(json);
}

@freezed
abstract class SearchState with _$SearchState {
  const factory SearchState({
    @Default(SearchStatus.initial) SearchStatus status,
    @Default(<ComicNumber>[]) List<ComicNumber> comics,
    @Default(false) bool hasReachedMax,
    @Default('') String result,
    @Default(SearchEvent()) SearchEvent searchEvent,
  }) = _SearchState;

  factory SearchState.fromJson(Map<String, dynamic> json) =>
      _$SearchStateFromJson(json);
}

Map<String, dynamic> _asWorkerMap(dynamic value) {
  if (value is Map<String, dynamic>) {
    return value;
  }
  if (value is Map) {
    return value.map((key, item) => MapEntry(key.toString(), item));
  }
  return const <String, dynamic>{};
}

String _normalizeMaskedText(String text) {
  final lower = text.toLowerCase();
  try {
    return t2s(lower);
  } catch (_) {
    return lower;
  }
}

Future<List<Map<String, dynamic>>> filterShieldedComicJsonList(
  Map<String, dynamic> payload,
) async {
  await initRustLib(silent: true);
  final comics = ((payload['comics'] as List?) ?? const <dynamic>[])
      .whereType<Map>()
      .map((entry) => _asWorkerMap(entry))
      .toList();
  final maskedKeywords =
      ((payload['maskedKeywords'] as List?) ?? const <dynamic>[])
          .map((entry) => entry.toString().trim())
          .where((entry) => entry.isNotEmpty)
          .toList();

  if (comics.isEmpty || maskedKeywords.isEmpty) {
    return comics;
  }

  final visible = <Map<String, dynamic>>[];
  for (final entry in comics) {
    final comic = _asWorkerMap(entry['comic']);
    final metadata = ((comic['metadata'] as List?) ?? const <dynamic>[])
        .whereType<Map>()
        .map((item) => _asWorkerMap(item))
        .toList();

    final valueNames = <String>[];
    for (final meta in metadata) {
      final values = (meta['value'] as List?) ?? const <dynamic>[];
      for (final val in values) {
        if (val is Map) {
          final name = val['name']?.toString() ?? '';
          if (name.isNotEmpty) valueNames.add(name);
        } else {
          final name = val.toString().trim();
          if (name.isNotEmpty) valueNames.add(name);
        }
      }
    }

    final allText = _normalizeMaskedText(
      [
        comic['title']?.toString() ?? '',
        comic['subtitle']?.toString() ?? '',
        valueNames.join(),
      ].join(),
    );

    if (!maskedKeywords.any(allText.contains)) {
      visible.add(entry);
    }
  }
  return visible;
}

/// 搜索结果分页 Notifier（替代 `SearchBloc` + `throttleDroppable(100ms)`）。
///
/// 由 `SearchResultPage` 通过局部 `ProviderScope` 隔离，支持多层栈叠加。
@Riverpod(keepAlive: true)
class SearchResult extends _$SearchResult {
  static const Duration _throttleDuration = Duration(milliseconds: 100);

  BlocState _blocState = BlocState();
  bool _isFetching = false;
  DateTime? _lastTriggerAt;

  @override
  SearchState build() => const SearchState();

  Future<void> search(SearchEvent event) async {
    if (!ref.mounted) return;
    final now = DateTime.now();
    if (_isFetching) return;
    if (_lastTriggerAt != null &&
        now.difference(_lastTriggerAt!) < _throttleDuration) {
      return;
    }

    _isFetching = true;
    _lastTriggerAt = now;
    try {
      if (event.status == SearchStatus.initial) {
        _blocState = BlocState();
        state = state.copyWith(status: SearchStatus.initial);
      }

      if (_blocState.hasReachedMax) return;

      if (event.status == SearchStatus.loadingMore) {
        state = state.copyWith(
          status: SearchStatus.loadingMore,
          comics: _blocState.visibleComics,
          hasReachedMax: _blocState.hasReachedMax,
          searchEvent: event,
        );
      }

      final previousRawCount = _blocState.comics.length;
      _blocState = await getPluginSearchResult(event, _blocState);
      if (!ref.mounted) return;
      final (maskedKeywords, fingerprint) = _loadMaskedKeywords();

      if (fingerprint != _blocState.maskedKeywordsFingerprint) {
        _blocState.visibleComics = await _filterShieldedComicsByWorker(
          _blocState.comics,
          maskedKeywords,
        );
        _blocState.maskedKeywordsFingerprint = fingerprint;
      } else {
        final appended = _blocState.comics.skip(previousRawCount).toList();
        final filteredAppended = await _filterShieldedComicsByWorker(
          appended,
          maskedKeywords,
        );
        if (filteredAppended.isNotEmpty) {
          _blocState.visibleComics = [
            ..._blocState.visibleComics,
            ...filteredAppended,
          ];
        }
      }
      if (!ref.mounted) return;

      state = state.copyWith(
        status: SearchStatus.success,
        comics: _blocState.visibleComics,
        hasReachedMax: _blocState.hasReachedMax,
        searchEvent: event.copyWith(
          page: _blocState.pagesCount,
          searchStates: event.searchStates.copyWith(
            pluginExtern: _blocState.pluginExtern,
            isSearchAggregate: false,
          ),
        ),
      );
    } catch (e, s) {
      logger.e(e, stackTrace: s);
      if (!ref.mounted) return;
      if (_blocState.comics.isNotEmpty) {
        state = state.copyWith(
          status: SearchStatus.getMoreFailure,
          comics: _blocState.visibleComics,
          searchEvent: event,
          result: normalizeSearchErrorMessage(e),
        );
        return;
      }

      state = state.copyWith(
        status: SearchStatus.failure,
        searchEvent: event,
        result: normalizeSearchErrorMessage(e),
      );
    } finally {
      _isFetching = false;
    }
  }

  (List<String>, String) _loadMaskedKeywords() {
    final maskedKeywords = globalSetting.maskedKeywords
        .where((keyword) => keyword.trim().isNotEmpty)
        .map((keyword) => _normalizeMaskedText(keyword.trim()))
        .where((keyword) => keyword.isNotEmpty)
        .toSet()
        .toList();
    maskedKeywords.sort();
    return (maskedKeywords, maskedKeywords.join('\u0001'));
  }

  List<ComicNumber> _filterShieldedComicsFallback(
    List<ComicNumber> comics,
    List<String> maskedKeywords,
  ) {
    if (comics.isEmpty || maskedKeywords.isEmpty) return comics;
    return comics.where((comic) {
      final data = comic.comic;
      final allText = [
        data.title,
        data.subtitle,
        data.metadata.expand((item) => item.value).join(),
      ].join().toLowerCase().let(t2s);
      return !maskedKeywords.any(allText.contains);
    }).toList();
  }

  Future<List<ComicNumber>> _filterShieldedComicsByWorker(
    List<ComicNumber> comics,
    List<String> maskedKeywords,
  ) async {
    if (comics.isEmpty || maskedKeywords.isEmpty) return comics;
    final payload = <String, dynamic>{
      'comics': comics.map((item) => item.toJson()).toList(),
      'maskedKeywords': maskedKeywords,
    };
    try {
      final filtered = await runInIsolate(filterShieldedComicJsonList, payload);
      return filtered.map(ComicNumber.fromJson).toList();
    } catch (e, s) {
      logger.w('search shield filter fallback to main isolate', error: e);
      logger.d(s);
      return _filterShieldedComicsFallback(comics, maskedKeywords);
    }
  }
}
