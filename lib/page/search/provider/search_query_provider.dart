import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'search_query_provider.freezed.dart';
part 'search_query_provider.g.dart';

@freezed
abstract class SearchStates with _$SearchStates {
  const factory SearchStates({
    @Default('') String from,
    @Default('') String searchKeyword,
    @Default(<String, dynamic>{}) Map<String, dynamic> pluginExtern,
    @Default(<String, bool>{}) Map<String, bool> aggregateSources,
    // 书签跳转回放：只在跳转这一次请求里为 true，随 core.isSearchAggregate 发给插件；
    // 成功后 notifier 复位为 false，后续翻页走正常逻辑。json 持久化忽略。
    @Default(false) @JsonKey(includeToJson: false) bool isSearchAggregate,
    // 干净的搜索输入 extern：进入结果页/搜索页时记下，只含关键词与用户选择的
    // 筛选、排序参数，绝不包含插件响应回填的分页游标（nextUrl / prevUrl 等）。
    @Default(null)
    @JsonKey(includeToJson: false)
    Map<String, dynamic>? inputPluginExtern,
  }) = _SearchStates;

  factory SearchStates.initial() => const SearchStates();

  factory SearchStates.fromJson(Map<String, dynamic> json) =>
      _$SearchStatesFromJson(json);
}

/// 干净的搜索输入 extern。
Map<String, dynamic> searchInputExtern(SearchStates states) =>
    Map<String, dynamic>.from(states.inputPluginExtern ?? states.pluginExtern);

/// 补齐干净输入 extern：只在还没有记录时，用当前 extern 初始化一次。
SearchStates withSearchInputExtern(SearchStates states) {
  if (states.inputPluginExtern != null) return states;
  return states.copyWith(
    inputPluginExtern: Map<String, dynamic>.from(states.pluginExtern),
  );
}

int _searchSessionSeq = 0;
final Map<String, SearchStates> _pendingSearchSeeds = <String, SearchStates>{};

/// 为单次搜索会话生成唯一 ID 并暂存初始状态（支持跨路由共享状态，
/// 避免把可变控制器对象放进 `auto_route` 路由参数）。
String createSearchSession(SearchStates initialState) {
  final id = 'search_${++_searchSessionSeq}';
  _pendingSearchSeeds[id] = initialState;
  return id;
}

/// 当前搜索页面作用域绑定的会话 ID。
@Riverpod(keepAlive: true)
String currentSearchSessionId(Ref ref) => '';

/// 按 [sessionId] 隔离且支持跨路由共享的搜索状态 Notifier。
@riverpod
class SearchQuery extends _$SearchQuery {
  @override
  SearchStates build(String sessionId) {
    ref.onDispose(() {
      _pendingSearchSeeds.remove(sessionId);
    });
    return _pendingSearchSeeds.remove(sessionId) ?? SearchStates.initial();
  }

  void update(SearchStates next) {
    if (!ref.mounted || state == next) return;
    state = next;
  }
}

/// 当前搜索会话的关键词（细粒度派生 Provider）。
@Riverpod(dependencies: [currentSearchSessionId])
String currentSearchKeyword(Ref ref) {
  final sessionId = ref.watch(currentSearchSessionIdProvider);
  return ref.watch(
    searchQueryProvider(sessionId).select((s) => s.searchKeyword),
  );
}
