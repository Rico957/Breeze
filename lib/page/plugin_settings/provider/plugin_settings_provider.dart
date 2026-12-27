import 'dart:async';

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:zephyr/i18n/strings.g.dart';
import 'package:zephyr/main.dart';
import 'package:zephyr/network/http/plugin/unified_comic_plugin.dart';
import 'package:zephyr/network/http/plugin/unified_plugin_envelope.dart';
import 'package:zephyr/util/error/error_filter.dart';
import 'package:zephyr/util/json/json_value.dart';

part 'plugin_settings_provider.freezed.dart';
part 'plugin_settings_provider.g.dart';

@freezed
abstract class PluginSettingsState with _$PluginSettingsState {
  const factory PluginSettingsState({
    @Default(true) bool loading,
    @Default('') String error,
    @Default(<Map<String, dynamic>>[]) List<Map<String, dynamic>> sections,
    @Default(<Map<String, dynamic>>[]) List<Map<String, dynamic>> actions,
    @Default(<String, dynamic>{}) Map<String, dynamic> values,
    @Default(<String, dynamic>{}) Map<String, dynamic> userInfo,
    @Default(false) bool canShowUserInfo,
    @Default(false) bool loginSupported,
    @Default('') String loginTitle,
    @Default('') String loginSubtitle,
    @Default(false) bool detailSupported,
    @Default(false) bool loadingUserInfo,
    @Default('') String userInfoError,
  }) = _PluginSettingsState;
}

/// 单个插件的设置页 Notifier（按插件 uuid [from] 隔离）。
@riverpod
class PluginSettings extends _$PluginSettings {
  @override
  PluginSettingsState build(String from) {
    unawaited(Future.microtask(load));
    return const PluginSettingsState();
  }

  Future<void> load() async {
    if (!ref.mounted) return;
    state = state.copyWith(loading: true, error: '');

    try {
      final settingsResponse = await callUnifiedComicPlugin(
        from: from,
        fnPath: 'getSettingsBundle',
        core: const <String, dynamic>{},
        extern: const <String, dynamic>{},
      );
      final settingsEnvelope = UnifiedPluginEnvelope.fromMap(
        settingsResponse.data,
        source: settingsResponse.source,
      );
      final settingsSections = asJsonList(settingsEnvelope.scheme['sections'])
          .map((item) => asJsonMap(item))
          .toList();
      final values = asJsonMap(settingsEnvelope.data['values']);
      final canShowUserInfo = settingsEnvelope.data['canShowUserInfo'] == true;
      final loginSupported = await _resolveLoginSupported(
        settingsEnvelope.data,
      );

      List<Map<String, dynamic>> actions = const [];
      try {
        final capabilityResponse = await callUnifiedComicPlugin(
          from: from,
          fnPath: 'getCapabilitiesBundle',
          core: const <String, dynamic>{},
          extern: const <String, dynamic>{},
        );
        final capabilityEnvelope = UnifiedPluginEnvelope.fromMap(
          capabilityResponse.data,
          source: capabilityResponse.source,
        );
        actions = asJsonList(capabilityEnvelope.scheme['actions'])
            .map((item) => asJsonMap(item))
            .where((item) => item['fnPath']?.toString() != 'dumpRuntimeInfo')
            .toList();
      } catch (_) {}

      if (!ref.mounted) return;
      state = state.copyWith(
        loading: false,
        error: '',
        sections: settingsSections,
        values: values,
        userInfo: const <String, dynamic>{},
        canShowUserInfo: canShowUserInfo,
        loginSupported: loginSupported,
        loginTitle: _resolveLoginText(settingsEnvelope.data['loginTitle']),
        loginSubtitle: _resolveLoginText(
          settingsEnvelope.data['loginSubtitle'],
        ),
        detailSupported: settingsEnvelope.data['canShowDetail'] == true,
        userInfoError: '',
        actions: actions,
      );

      if (canShowUserInfo) {
        unawaited(loadUserInfo());
      }
    } catch (e) {
      logger.e(e);
      if (!ref.mounted) return;
      state = state.copyWith(
        loading: false,
        error: normalizeSearchErrorMessage(e),
      );
    }
  }

  String _resolveLoginText(dynamic value) => value?.toString().trim() ?? '';

  Future<bool> _resolveLoginSupported(Map<String, dynamic> data) async {
    if (data['canLogin'] == true) return true;
    if (data.containsKey('canLogin')) return false;
    try {
      await callUnifiedComicPlugin(
        from: from,
        fnPath: 'getLoginBundle',
        core: const <String, dynamic>{},
        extern: const <String, dynamic>{},
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> loadUserInfo() async {
    if (!ref.mounted || state.loadingUserInfo) return;
    state = state.copyWith(loadingUserInfo: true, userInfoError: '');
    try {
      final response = await callUnifiedComicPlugin(
        from: from,
        fnPath: 'getUserInfoBundle',
        core: const <String, dynamic>{},
        extern: const <String, dynamic>{},
      );
      final envelope = UnifiedPluginEnvelope.fromMap(
        response.data,
        source: response.source,
      );
      if (!ref.mounted) return;
      state = state.copyWith(
        userInfo: asJsonMap(envelope.data),
        loadingUserInfo: false,
        userInfoError: '',
      );
    } catch (e, st) {
      logger.e(e, stackTrace: st);
      if (!ref.mounted) return;
      state = state.copyWith(
        loadingUserInfo: false,
        userInfoError: t.plugin.userInfoLoadFailed,
      );
    }
  }

  void saveFieldValue(String key, dynamic value) {
    if (!ref.mounted || key.isEmpty) return;
    state = state.copyWith(
      values: Map<String, dynamic>.from(state.values)..[key] = value,
    );
  }
}
