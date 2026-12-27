// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'download_task_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// 下载任务队列 Notifier：合并本地 SQLite 未完成任务与服务端实时任务流。

@ProviderFor(DownloadTaskList)
final downloadTaskListProvider = DownloadTaskListProvider._();

/// 下载任务队列 Notifier：合并本地 SQLite 未完成任务与服务端实时任务流。
final class DownloadTaskListProvider
    extends $NotifierProvider<DownloadTaskList, DownloadTaskListState> {
  /// 下载任务队列 Notifier：合并本地 SQLite 未完成任务与服务端实时任务流。
  DownloadTaskListProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'downloadTaskListProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$downloadTaskListHash();

  @$internal
  @override
  DownloadTaskList create() => DownloadTaskList();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DownloadTaskListState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DownloadTaskListState>(value),
    );
  }
}

String _$downloadTaskListHash() => r'66b3bf67b1fe2c6bcae4aa38583f8f942495dbf3';

/// 下载任务队列 Notifier：合并本地 SQLite 未完成任务与服务端实时任务流。

abstract class _$DownloadTaskList extends $Notifier<DownloadTaskListState> {
  DownloadTaskListState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<DownloadTaskListState, DownloadTaskListState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<DownloadTaskListState, DownloadTaskListState>,
              DownloadTaskListState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// 待处理下载任务数（细粒度订阅）。

@ProviderFor(downloadTaskPendingCount)
final downloadTaskPendingCountProvider = DownloadTaskPendingCountProvider._();

/// 待处理下载任务数（细粒度订阅）。

final class DownloadTaskPendingCountProvider
    extends $FunctionalProvider<int, int, int>
    with $Provider<int> {
  /// 待处理下载任务数（细粒度订阅）。
  DownloadTaskPendingCountProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'downloadTaskPendingCountProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$downloadTaskPendingCountHash();

  @$internal
  @override
  $ProviderElement<int> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  int create(Ref ref) {
    return downloadTaskPendingCount(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$downloadTaskPendingCountHash() =>
    r'dbc86132f9e0d045be5f477c10a1caeac68a55f5';
