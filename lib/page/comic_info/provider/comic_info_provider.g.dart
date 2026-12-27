// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'comic_info_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// 漫画详情状态机 Notifier。
///
/// 通过 `ComicInfoPage` 局部 `ProviderScope` 隔离，支持递归压栈打开多本漫画。

@ProviderFor(ComicInfoNotifier)
final comicInfoProvider = ComicInfoNotifierProvider._();

/// 漫画详情状态机 Notifier。
///
/// 通过 `ComicInfoPage` 局部 `ProviderScope` 隔离，支持递归压栈打开多本漫画。
final class ComicInfoNotifierProvider
    extends $NotifierProvider<ComicInfoNotifier, GetComicInfoState> {
  /// 漫画详情状态机 Notifier。
  ///
  /// 通过 `ComicInfoPage` 局部 `ProviderScope` 隔离，支持递归压栈打开多本漫画。
  ComicInfoNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'comicInfoProvider',
        isAutoDispose: false,
        dependencies: <ProviderOrFamily>[comicHistorySummaryProvider],
        $allTransitiveDependencies: <ProviderOrFamily>[
          ComicInfoNotifierProvider.$allTransitiveDependencies0,
        ],
      );

  static final $allTransitiveDependencies0 = comicHistorySummaryProvider;

  @override
  String debugGetCreateSourceHash() => _$comicInfoNotifierHash();

  @$internal
  @override
  ComicInfoNotifier create() => ComicInfoNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GetComicInfoState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GetComicInfoState>(value),
    );
  }
}

String _$comicInfoNotifierHash() => r'5f6b1282e07d53cc29c5264c14ddfff9afba876b';

/// 漫画详情状态机 Notifier。
///
/// 通过 `ComicInfoPage` 局部 `ProviderScope` 隔离，支持递归压栈打开多本漫画。

abstract class _$ComicInfoNotifier extends $Notifier<GetComicInfoState> {
  GetComicInfoState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<GetComicInfoState, GetComicInfoState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<GetComicInfoState, GetComicInfoState>,
              GetComicInfoState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// 单个章节是否已读的按需派生 Provider（避免已读集合变化重建整页）。

@ProviderFor(comicChapterIsRead)
final comicChapterIsReadProvider = ComicChapterIsReadFamily._();

/// 单个章节是否已读的按需派生 Provider（避免已读集合变化重建整页）。

final class ComicChapterIsReadProvider
    extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  /// 单个章节是否已读的按需派生 Provider（避免已读集合变化重建整页）。
  ComicChapterIsReadProvider._({
    required ComicChapterIsReadFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'comicChapterIsReadProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  static final $allTransitiveDependencies0 = comicInfoProvider;
  static final $allTransitiveDependencies1 =
      ComicInfoNotifierProvider.$allTransitiveDependencies0;

  @override
  String debugGetCreateSourceHash() => _$comicChapterIsReadHash();

  @override
  String toString() {
    return r'comicChapterIsReadProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    final argument = this.argument as String;
    return comicChapterIsRead(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is ComicChapterIsReadProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$comicChapterIsReadHash() =>
    r'610b419c8af1d9f5f9bd30e53dd1ed1e532b5886';

/// 单个章节是否已读的按需派生 Provider（避免已读集合变化重建整页）。

final class ComicChapterIsReadFamily extends $Family
    with $FunctionalFamilyOverride<bool, String> {
  ComicChapterIsReadFamily._()
    : super(
        retry: null,
        name: r'comicChapterIsReadProvider',
        dependencies: <ProviderOrFamily>[comicInfoProvider],
        $allTransitiveDependencies: <ProviderOrFamily>[
          ComicChapterIsReadProvider.$allTransitiveDependencies0,
          ComicChapterIsReadProvider.$allTransitiveDependencies1,
        ],
        isAutoDispose: true,
      );

  /// 单个章节是否已读的按需派生 Provider（避免已读集合变化重建整页）。

  ComicChapterIsReadProvider call(String chapterKey) =>
      ComicChapterIsReadProvider._(argument: chapterKey, from: this);

  @override
  String toString() => r'comicChapterIsReadProvider';
}
