// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'comic_edit_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// 漫画编辑页 Notifier（按 `from` + `comicId` 隔离）。

@ProviderFor(ComicEdit)
final comicEditProvider = ComicEditFamily._();

/// 漫画编辑页 Notifier（按 `from` + `comicId` 隔离）。
final class ComicEditProvider
    extends $NotifierProvider<ComicEdit, ComicEditState> {
  /// 漫画编辑页 Notifier（按 `from` + `comicId` 隔离）。
  ComicEditProvider._({
    required ComicEditFamily super.from,
    required ({String from, String comicId}) super.argument,
  }) : super(
         retry: null,
         name: r'comicEditProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$comicEditHash();

  @override
  String toString() {
    return r'comicEditProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  ComicEdit create() => ComicEdit();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ComicEditState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ComicEditState>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is ComicEditProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$comicEditHash() => r'054de55c4190118762bc07de7fc27d027045faf2';

/// 漫画编辑页 Notifier（按 `from` + `comicId` 隔离）。

final class ComicEditFamily extends $Family
    with
        $ClassFamilyOverride<
          ComicEdit,
          ComicEditState,
          ComicEditState,
          ComicEditState,
          ({String from, String comicId})
        > {
  ComicEditFamily._()
    : super(
        retry: null,
        name: r'comicEditProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// 漫画编辑页 Notifier（按 `from` + `comicId` 隔离）。

  ComicEditProvider call({required String from, required String comicId}) =>
      ComicEditProvider._(argument: (from: from, comicId: comicId), from: this);

  @override
  String toString() => r'comicEditProvider';
}

/// 漫画编辑页 Notifier（按 `from` + `comicId` 隔离）。

abstract class _$ComicEdit extends $Notifier<ComicEditState> {
  late final _$args = ref.$arg as ({String from, String comicId});
  String get from => _$args.from;
  String get comicId => _$args.comicId;

  ComicEditState build({required String from, required String comicId});
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<ComicEditState, ComicEditState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<ComicEditState, ComicEditState>,
              ComicEditState,
              Object?,
              Object?
            >;
    return element.handleCreate(
      ref,
      () => build(from: _$args.from, comicId: _$args.comicId),
    );
  }
}
