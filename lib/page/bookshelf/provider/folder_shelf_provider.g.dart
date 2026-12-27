// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'folder_shelf_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// 书架目录与批量操作 Notifier（按 [ShelfPageMode] 分槽隔离）。

@ProviderFor(FolderShelf)
final folderShelfProvider = FolderShelfFamily._();

/// 书架目录与批量操作 Notifier（按 [ShelfPageMode] 分槽隔离）。
final class FolderShelfProvider
    extends $NotifierProvider<FolderShelf, FolderShelfState> {
  /// 书架目录与批量操作 Notifier（按 [ShelfPageMode] 分槽隔离）。
  FolderShelfProvider._({
    required FolderShelfFamily super.from,
    required ShelfPageMode super.argument,
  }) : super(
         retry: null,
         name: r'folderShelfProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$folderShelfHash();

  @override
  String toString() {
    return r'folderShelfProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  FolderShelf create() => FolderShelf();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(FolderShelfState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<FolderShelfState>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is FolderShelfProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$folderShelfHash() => r'829bd3cd1038f48570f5bfdbe4f1d0fb2bb54368';

/// 书架目录与批量操作 Notifier（按 [ShelfPageMode] 分槽隔离）。

final class FolderShelfFamily extends $Family
    with
        $ClassFamilyOverride<
          FolderShelf,
          FolderShelfState,
          FolderShelfState,
          FolderShelfState,
          ShelfPageMode
        > {
  FolderShelfFamily._()
    : super(
        retry: null,
        name: r'folderShelfProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// 书架目录与批量操作 Notifier（按 [ShelfPageMode] 分槽隔离）。

  FolderShelfProvider call(ShelfPageMode mode) =>
      FolderShelfProvider._(argument: mode, from: this);

  @override
  String toString() => r'folderShelfProvider';
}

/// 书架目录与批量操作 Notifier（按 [ShelfPageMode] 分槽隔离）。

abstract class _$FolderShelf extends $Notifier<FolderShelfState> {
  late final _$args = ref.$arg as ShelfPageMode;
  ShelfPageMode get mode => _$args;

  FolderShelfState build(ShelfPageMode mode);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<FolderShelfState, FolderShelfState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<FolderShelfState, FolderShelfState>,
              FolderShelfState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}

/// 单个文件夹条目的选择状态（细粒度订阅，避免勾选时整网格重建）。

@ProviderFor(folderShelfFolderSelection)
final folderShelfFolderSelectionProvider = FolderShelfFolderSelectionFamily._();

/// 单个文件夹条目的选择状态（细粒度订阅，避免勾选时整网格重建）。

final class FolderShelfFolderSelectionProvider
    extends
        $FunctionalProvider<
          ({bool selected, bool selectionMode}),
          ({bool selected, bool selectionMode}),
          ({bool selected, bool selectionMode})
        >
    with $Provider<({bool selected, bool selectionMode})> {
  /// 单个文件夹条目的选择状态（细粒度订阅，避免勾选时整网格重建）。
  FolderShelfFolderSelectionProvider._({
    required FolderShelfFolderSelectionFamily super.from,
    required (ShelfPageMode, String) super.argument,
  }) : super(
         retry: null,
         name: r'folderShelfFolderSelectionProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$folderShelfFolderSelectionHash();

  @override
  String toString() {
    return r'folderShelfFolderSelectionProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $ProviderElement<({bool selected, bool selectionMode})> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ({bool selected, bool selectionMode}) create(Ref ref) {
    final argument = this.argument as (ShelfPageMode, String);
    return folderShelfFolderSelection(ref, argument.$1, argument.$2);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(({bool selected, bool selectionMode}) value) {
    return $ProviderOverride(
      origin: this,
      providerOverride:
          $SyncValueProvider<({bool selected, bool selectionMode})>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is FolderShelfFolderSelectionProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$folderShelfFolderSelectionHash() =>
    r'd4021f34b9e8173341ca5e5f10a8ef2aec8ad74c';

/// 单个文件夹条目的选择状态（细粒度订阅，避免勾选时整网格重建）。

final class FolderShelfFolderSelectionFamily extends $Family
    with
        $FunctionalFamilyOverride<
          ({bool selected, bool selectionMode}),
          (ShelfPageMode, String)
        > {
  FolderShelfFolderSelectionFamily._()
    : super(
        retry: null,
        name: r'folderShelfFolderSelectionProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// 单个文件夹条目的选择状态（细粒度订阅，避免勾选时整网格重建）。

  FolderShelfFolderSelectionProvider call(
    ShelfPageMode mode,
    String folderPath,
  ) => FolderShelfFolderSelectionProvider._(
    argument: (mode, folderPath),
    from: this,
  );

  @override
  String toString() => r'folderShelfFolderSelectionProvider';
}

/// 单个漫画条目的选择状态（细粒度订阅，避免勾选时整网格重建）。

@ProviderFor(folderShelfComicSelection)
final folderShelfComicSelectionProvider = FolderShelfComicSelectionFamily._();

/// 单个漫画条目的选择状态（细粒度订阅，避免勾选时整网格重建）。

final class FolderShelfComicSelectionProvider
    extends
        $FunctionalProvider<
          ({bool selected, bool selectionMode}),
          ({bool selected, bool selectionMode}),
          ({bool selected, bool selectionMode})
        >
    with $Provider<({bool selected, bool selectionMode})> {
  /// 单个漫画条目的选择状态（细粒度订阅，避免勾选时整网格重建）。
  FolderShelfComicSelectionProvider._({
    required FolderShelfComicSelectionFamily super.from,
    required (ShelfPageMode, String) super.argument,
  }) : super(
         retry: null,
         name: r'folderShelfComicSelectionProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$folderShelfComicSelectionHash();

  @override
  String toString() {
    return r'folderShelfComicSelectionProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $ProviderElement<({bool selected, bool selectionMode})> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ({bool selected, bool selectionMode}) create(Ref ref) {
    final argument = this.argument as (ShelfPageMode, String);
    return folderShelfComicSelection(ref, argument.$1, argument.$2);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(({bool selected, bool selectionMode}) value) {
    return $ProviderOverride(
      origin: this,
      providerOverride:
          $SyncValueProvider<({bool selected, bool selectionMode})>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is FolderShelfComicSelectionProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$folderShelfComicSelectionHash() =>
    r'29b5df32314659b1cce0b04a70b48a131ae89269';

/// 单个漫画条目的选择状态（细粒度订阅，避免勾选时整网格重建）。

final class FolderShelfComicSelectionFamily extends $Family
    with
        $FunctionalFamilyOverride<
          ({bool selected, bool selectionMode}),
          (ShelfPageMode, String)
        > {
  FolderShelfComicSelectionFamily._()
    : super(
        retry: null,
        name: r'folderShelfComicSelectionProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// 单个漫画条目的选择状态（细粒度订阅，避免勾选时整网格重建）。

  FolderShelfComicSelectionProvider call(ShelfPageMode mode, String comicKey) =>
      FolderShelfComicSelectionProvider._(
        argument: (mode, comicKey),
        from: this,
      );

  @override
  String toString() => r'folderShelfComicSelectionProvider';
}
