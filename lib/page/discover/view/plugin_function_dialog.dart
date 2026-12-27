import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zephyr/i18n/strings.g.dart';
import 'package:zephyr/page/discover/view/discover_scheme_renderer.dart';
import 'package:zephyr/page/plugin_function/provider/plugin_function_provider.dart';
import 'package:zephyr/ui/ui.dart';

/// 插件函数弹窗的内容由插件加载，弹出和拖动由共享路由处理。
class PluginFunctionDialog extends ConsumerWidget {
  const PluginFunctionDialog({
    super.key,
    required this.from,
    required this.functionId,
    required this.title,
    required this.onAction,
    required this.isBottomSheet,
  });

  final String from;
  final String functionId;
  final String title;
  final Future<void> Function(
    Map<String, dynamic> action, [
    BuildContext? coverContext,
  ])
  onAction;
  final bool isBottomSheet;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = pluginFunctionProvider(from: from, functionId: functionId);
    final asyncState = ref.watch(provider);
    return CalmDialogSurface(
      title: title,
      icon: Icons.widgets_outlined,
      isBottomSheet: isBottomSheet,
      body: SizedBox(
        width: double.infinity,
        height: 320,
        child: asyncState.when(
          loading: () => Center(child: CalmLoading(label: t.common.loading)),
          error: (error, _) => Center(
            child: CalmErrorState(
              title: t.common.loadingFailed,
              errorDetail: error.toString(),
              retryLabel: t.common.retry,
              onRetry: () => ref.invalidate(provider),
            ),
          ),
          data: (payload) => const DiscoverSchemeRenderer().buildPage(
            context,
            from: from,
            scheme: payload.scheme,
            data: payload.data,
            onReachBottom: () async {},
            onAction: onAction,
            isLoadingMore: false,
            showLoadMoreRetry: false,
            onRetryLoadMore: () {},
          ),
        ),
      ),
      actions: [
        CalmButton(
          label: t.common.close,
          variant: CalmButtonVariant.ghost,
          size: CalmButtonSize.xs,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}
