import 'package:auto_route/auto_route.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zephyr/i18n/strings.g.dart';
import 'package:zephyr/page/discover/view/discover_scheme_renderer.dart';
import 'package:zephyr/page/plugin_function/provider/plugin_function_provider.dart';
import 'package:zephyr/ui/ui.dart';

@RoutePage()
class PluginFunctionPage extends ConsumerWidget {
  const PluginFunctionPage({
    super.key,
    required this.from,
    required this.functionId,
    required this.title,
    required this.onAction,
  });

  final String from;
  final String functionId;
  final String title;
  final Future<void> Function(
    Map<String, dynamic> action, [
    BuildContext? coverContext,
  ])
  onAction;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = pluginFunctionProvider(from: from, functionId: functionId);
    final asyncState = ref.watch(provider);
    return CalmPageScaffold(
      title: title,
      maxContentWidth: 960,
      body: asyncState.when(
        loading: () => Center(child: CalmLoading(label: t.common.loading)),
        error: (error, _) => Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: CalmErrorState(
                title: t.common.loadingFailed,
                errorDetail: error.toString(),
                errorDetailMaxLines: 4,
                retryLabel: t.common.retry,
                onRetry: () => ref.invalidate(provider),
              ),
            ),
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
    );
  }
}
