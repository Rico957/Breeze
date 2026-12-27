// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'search_bookmark_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// 搜索书签 Notifier：SQLite 直读写，无同步、无墓碑。

@ProviderFor(SearchBookmarkNotifier)
final searchBookmarkProvider = SearchBookmarkNotifierProvider._();

/// 搜索书签 Notifier：SQLite 直读写，无同步、无墓碑。
final class SearchBookmarkNotifierProvider
    extends $NotifierProvider<SearchBookmarkNotifier, SearchBookmarkState> {
  /// 搜索书签 Notifier：SQLite 直读写，无同步、无墓碑。
  SearchBookmarkNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'searchBookmarkProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$searchBookmarkNotifierHash();

  @$internal
  @override
  SearchBookmarkNotifier create() => SearchBookmarkNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SearchBookmarkState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SearchBookmarkState>(value),
    );
  }
}

String _$searchBookmarkNotifierHash() =>
    r'32213e4bf6e51c7b73e407238020b8462ee99e12';

/// 搜索书签 Notifier：SQLite 直读写，无同步、无墓碑。

abstract class _$SearchBookmarkNotifier extends $Notifier<SearchBookmarkState> {
  SearchBookmarkState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<SearchBookmarkState, SearchBookmarkState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<SearchBookmarkState, SearchBookmarkState>,
              SearchBookmarkState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
