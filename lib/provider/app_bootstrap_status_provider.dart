import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:zephyr/i18n/strings.g.dart';

part 'app_bootstrap_status_provider.g.dart';

/// 应用启动页初始化进度提示文案。
@riverpod
class AppBootstrapStatus extends _$AppBootstrapStatus {
  @override
  String build() => t.appBootstrap.initializing;

  void setMessage(String message) {
    if (!ref.mounted || state == message) return;
    state = message;
  }
}
