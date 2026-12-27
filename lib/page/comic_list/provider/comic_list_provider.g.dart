// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'comic_list_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(ComicList)
final comicListProvider = ComicListFamily._();

final class ComicListProvider
    extends $NotifierProvider<ComicList, ComicListState> {
  ComicListProvider._({
    required ComicListFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'comicListProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$comicListHash();

  @override
  String toString() {
    return r'comicListProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  ComicList create() => ComicList();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ComicListState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ComicListState>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is ComicListProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$comicListHash() => r'374d9be2d45100fcfb07a91c2c8357fa07f966c6';

final class ComicListFamily extends $Family
    with
        $ClassFamilyOverride<
          ComicList,
          ComicListState,
          ComicListState,
          ComicListState,
          String
        > {
  ComicListFamily._()
    : super(
        retry: null,
        name: r'comicListProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  ComicListProvider call(String sessionId) =>
      ComicListProvider._(argument: sessionId, from: this);

  @override
  String toString() => r'comicListProvider';
}

abstract class _$ComicList extends $Notifier<ComicListState> {
  late final _$args = ref.$arg as String;
  String get sessionId => _$args;

  ComicListState build(String sessionId);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<ComicListState, ComicListState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<ComicListState, ComicListState>,
              ComicListState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
