// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'comic_preview_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(comicPreviewConfig)
final comicPreviewConfigProvider = ComicPreviewConfigProvider._();

final class ComicPreviewConfigProvider
    extends
        $FunctionalProvider<
          ComicPreviewConfig?,
          ComicPreviewConfig?,
          ComicPreviewConfig?
        >
    with $Provider<ComicPreviewConfig?> {
  ComicPreviewConfigProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'comicPreviewConfigProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$comicPreviewConfigHash();

  @$internal
  @override
  $ProviderElement<ComicPreviewConfig?> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ComicPreviewConfig? create(Ref ref) {
    return comicPreviewConfig(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ComicPreviewConfig? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ComicPreviewConfig?>(value),
    );
  }
}

String _$comicPreviewConfigHash() =>
    r'eff3adc5396e4a9d0d61d22539673bbb45418704';

/// 漫画预览图分页 Notifier（替代 `ComicPreviewBloc` + `throttleDroppable(100ms)`）。

@ProviderFor(ComicPreview)
final comicPreviewProvider = ComicPreviewProvider._();

/// 漫画预览图分页 Notifier（替代 `ComicPreviewBloc` + `throttleDroppable(100ms)`）。
final class ComicPreviewProvider
    extends $NotifierProvider<ComicPreview, ComicPreviewState> {
  /// 漫画预览图分页 Notifier（替代 `ComicPreviewBloc` + `throttleDroppable(100ms)`）。
  ComicPreviewProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'comicPreviewProvider',
        isAutoDispose: false,
        dependencies: <ProviderOrFamily>[comicPreviewConfigProvider],
        $allTransitiveDependencies: <ProviderOrFamily>[
          ComicPreviewProvider.$allTransitiveDependencies0,
        ],
      );

  static final $allTransitiveDependencies0 = comicPreviewConfigProvider;

  @override
  String debugGetCreateSourceHash() => _$comicPreviewHash();

  @$internal
  @override
  ComicPreview create() => ComicPreview();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ComicPreviewState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ComicPreviewState>(value),
    );
  }
}

String _$comicPreviewHash() => r'1c9d670d0ed2f4177a84ae3d465669d13ff85e5c';

/// 漫画预览图分页 Notifier（替代 `ComicPreviewBloc` + `throttleDroppable(100ms)`）。

abstract class _$ComicPreview extends $Notifier<ComicPreviewState> {
  ComicPreviewState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<ComicPreviewState, ComicPreviewState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<ComicPreviewState, ComicPreviewState>,
              ComicPreviewState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
