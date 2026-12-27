// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_bootstrap_status_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// 应用启动页初始化进度提示文案。

@ProviderFor(AppBootstrapStatus)
final appBootstrapStatusProvider = AppBootstrapStatusProvider._();

/// 应用启动页初始化进度提示文案。
final class AppBootstrapStatusProvider
    extends $NotifierProvider<AppBootstrapStatus, String> {
  /// 应用启动页初始化进度提示文案。
  AppBootstrapStatusProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appBootstrapStatusProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appBootstrapStatusHash();

  @$internal
  @override
  AppBootstrapStatus create() => AppBootstrapStatus();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String>(value),
    );
  }
}

String _$appBootstrapStatusHash() =>
    r'57ed5a11239e72719ccbe1ad6cd6c750a67e02fa';

/// 应用启动页初始化进度提示文案。

abstract class _$AppBootstrapStatus extends $Notifier<String> {
  String build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<String, String>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<String, String>,
              String,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
