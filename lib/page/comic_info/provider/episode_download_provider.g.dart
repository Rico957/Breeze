// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'episode_download_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// 章节下载状态 Notifier（行级 UI 只订阅自己那一章的 `(status, progress)`）。

@ProviderFor(EpisodeDownloadStatus)
final episodeDownloadStatusProvider = EpisodeDownloadStatusProvider._();

/// 章节下载状态 Notifier（行级 UI 只订阅自己那一章的 `(status, progress)`）。
final class EpisodeDownloadStatusProvider
    extends
        $NotifierProvider<EpisodeDownloadStatus, EpisodeDownloadStatusState> {
  /// 章节下载状态 Notifier（行级 UI 只订阅自己那一章的 `(status, progress)`）。
  EpisodeDownloadStatusProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'episodeDownloadStatusProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$episodeDownloadStatusHash();

  @$internal
  @override
  EpisodeDownloadStatus create() => EpisodeDownloadStatus();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(EpisodeDownloadStatusState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<EpisodeDownloadStatusState>(value),
    );
  }
}

String _$episodeDownloadStatusHash() =>
    r'c2e8679f18ca297c76a46f313a671b8e6386792b';

/// 章节下载状态 Notifier（行级 UI 只订阅自己那一章的 `(status, progress)`）。

abstract class _$EpisodeDownloadStatus
    extends $Notifier<EpisodeDownloadStatusState> {
  EpisodeDownloadStatusState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref
            as $Ref<EpisodeDownloadStatusState, EpisodeDownloadStatusState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<
                EpisodeDownloadStatusState,
                EpisodeDownloadStatusState
              >,
              EpisodeDownloadStatusState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// 章节多选态版本号 Notifier（只在进入/切换/全选/清空/退出选择时 +1）。

@ProviderFor(EpisodeSelection)
final episodeSelectionProvider = EpisodeSelectionProvider._();

/// 章节多选态版本号 Notifier（只在进入/切换/全选/清空/退出选择时 +1）。
final class EpisodeSelectionProvider
    extends $NotifierProvider<EpisodeSelection, int> {
  /// 章节多选态版本号 Notifier（只在进入/切换/全选/清空/退出选择时 +1）。
  EpisodeSelectionProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'episodeSelectionProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$episodeSelectionHash();

  @$internal
  @override
  EpisodeSelection create() => EpisodeSelection();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$episodeSelectionHash() => r'14e0f27b6e40efe129e5c7ab81cf824f43820f64';

/// 章节多选态版本号 Notifier（只在进入/切换/全选/清空/退出选择时 +1）。

abstract class _$EpisodeSelection extends $Notifier<int> {
  int build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<int, int>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<int, int>,
              int,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// 单章下载状态与进度的细粒度派生 Provider。

@ProviderFor(episodeChapterDownloadStatus)
final episodeChapterDownloadStatusProvider =
    EpisodeChapterDownloadStatusFamily._();

/// 单章下载状态与进度的细粒度派生 Provider。

final class EpisodeChapterDownloadStatusProvider
    extends
        $FunctionalProvider<
          (ChapterDownloadStatus, double?),
          (ChapterDownloadStatus, double?),
          (ChapterDownloadStatus, double?)
        >
    with $Provider<(ChapterDownloadStatus, double?)> {
  /// 单章下载状态与进度的细粒度派生 Provider。
  EpisodeChapterDownloadStatusProvider._({
    required EpisodeChapterDownloadStatusFamily super.from,
    required ({String id, String requestId, int order}) super.argument,
  }) : super(
         retry: null,
         name: r'episodeChapterDownloadStatusProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  static final $allTransitiveDependencies0 = episodeDownloadStatusProvider;

  @override
  String debugGetCreateSourceHash() => _$episodeChapterDownloadStatusHash();

  @override
  String toString() {
    return r'episodeChapterDownloadStatusProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $ProviderElement<(ChapterDownloadStatus, double?)> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  (ChapterDownloadStatus, double?) create(Ref ref) {
    final argument =
        this.argument as ({String id, String requestId, int order});
    return episodeChapterDownloadStatus(
      ref,
      id: argument.id,
      requestId: argument.requestId,
      order: argument.order,
    );
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue((ChapterDownloadStatus, double?) value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<(ChapterDownloadStatus, double?)>(
        value,
      ),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is EpisodeChapterDownloadStatusProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$episodeChapterDownloadStatusHash() =>
    r'30e7d355a1ba77fc18c032bbf6fc6b60607cb5fb';

/// 单章下载状态与进度的细粒度派生 Provider。

final class EpisodeChapterDownloadStatusFamily extends $Family
    with
        $FunctionalFamilyOverride<
          (ChapterDownloadStatus, double?),
          ({String id, String requestId, int order})
        > {
  EpisodeChapterDownloadStatusFamily._()
    : super(
        retry: null,
        name: r'episodeChapterDownloadStatusProvider',
        dependencies: <ProviderOrFamily>[episodeDownloadStatusProvider],
        $allTransitiveDependencies: <ProviderOrFamily>[
          EpisodeChapterDownloadStatusProvider.$allTransitiveDependencies0,
        ],
        isAutoDispose: true,
      );

  /// 单章下载状态与进度的细粒度派生 Provider。

  EpisodeChapterDownloadStatusProvider call({
    required String id,
    required String requestId,
    required int order,
  }) => EpisodeChapterDownloadStatusProvider._(
    argument: (id: id, requestId: requestId, order: order),
    from: this,
  );

  @override
  String toString() => r'episodeChapterDownloadStatusProvider';
}
