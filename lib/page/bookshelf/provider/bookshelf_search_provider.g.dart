// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'bookshelf_search_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// 书架三个标签页（收藏 / 历史 / 下载）的搜索、排序与源筛选状态。

@ProviderFor(BookshelfSearch)
final bookshelfSearchProvider = BookshelfSearchProvider._();

/// 书架三个标签页（收藏 / 历史 / 下载）的搜索、排序与源筛选状态。
final class BookshelfSearchProvider
    extends $NotifierProvider<BookshelfSearch, BookshelfSearchState> {
  /// 书架三个标签页（收藏 / 历史 / 下载）的搜索、排序与源筛选状态。
  BookshelfSearchProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'bookshelfSearchProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$bookshelfSearchHash();

  @$internal
  @override
  BookshelfSearch create() => BookshelfSearch();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(BookshelfSearchState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<BookshelfSearchState>(value),
    );
  }
}

String _$bookshelfSearchHash() => r'a9e13d328033080808e49d39f5955dd671d2622e';

/// 书架三个标签页（收藏 / 历史 / 下载）的搜索、排序与源筛选状态。

abstract class _$BookshelfSearch extends $Notifier<BookshelfSearchState> {
  BookshelfSearchState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<BookshelfSearchState, BookshelfSearchState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<BookshelfSearchState, BookshelfSearchState>,
              BookshelfSearchState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// 单个书架标签页的搜索/排序/源筛选派生 Provider（细粒度监听）。

@ProviderFor(bookshelfModeSearch)
final bookshelfModeSearchProvider = BookshelfModeSearchFamily._();

/// 单个书架标签页的搜索/排序/源筛选派生 Provider（细粒度监听）。

final class BookshelfModeSearchProvider
    extends
        $FunctionalProvider<
          SearchStatusState,
          SearchStatusState,
          SearchStatusState
        >
    with $Provider<SearchStatusState> {
  /// 单个书架标签页的搜索/排序/源筛选派生 Provider（细粒度监听）。
  BookshelfModeSearchProvider._({
    required BookshelfModeSearchFamily super.from,
    required ShelfPageMode super.argument,
  }) : super(
         retry: null,
         name: r'bookshelfModeSearchProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$bookshelfModeSearchHash();

  @override
  String toString() {
    return r'bookshelfModeSearchProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<SearchStatusState> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  SearchStatusState create(Ref ref) {
    final argument = this.argument as ShelfPageMode;
    return bookshelfModeSearch(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SearchStatusState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SearchStatusState>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is BookshelfModeSearchProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$bookshelfModeSearchHash() =>
    r'ffe9df3e04bbfe1187a63c1c6d17d13305b87daa';

/// 单个书架标签页的搜索/排序/源筛选派生 Provider（细粒度监听）。

final class BookshelfModeSearchFamily extends $Family
    with $FunctionalFamilyOverride<SearchStatusState, ShelfPageMode> {
  BookshelfModeSearchFamily._()
    : super(
        retry: null,
        name: r'bookshelfModeSearchProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// 单个书架标签页的搜索/排序/源筛选派生 Provider（细粒度监听）。

  BookshelfModeSearchProvider call(ShelfPageMode mode) =>
      BookshelfModeSearchProvider._(argument: mode, from: this);

  @override
  String toString() => r'bookshelfModeSearchProvider';
}
