import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zephyr/config/router/router.gr.dart';
import 'package:zephyr/i18n/strings.g.dart';
import 'package:zephyr/page/discover/provider/discover_provider.dart';
import 'package:zephyr/page/discover/service/discover_router.dart';
import 'package:zephyr/page/discover/view/plugin_order_dialog.dart';
import 'package:zephyr/page/discover/widgets/plugin_card.dart';
import 'package:zephyr/page/search/provider/search_query_provider.dart';
import 'package:zephyr/ui/ui.dart';
import 'package:zephyr/widgets/toast.dart';

@RoutePage()
class DiscoverPage extends ConsumerStatefulWidget {
  const DiscoverPage({super.key});

  @override
  ConsumerState<DiscoverPage> createState() => _DiscoverPageState();
}

class _DiscoverPageState extends ConsumerState<DiscoverPage> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (!mounted) return;
      ref.read(discoverProvider.notifier).load();
    });
  }

  @override
  Widget build(BuildContext context) {
    return CalmPageScaffold(
      title: t.discover.title,
      showBack: false,
      maxContentWidth: 880,
      actions: [
        CalmIconButton(
          icon: Icons.search_rounded,
          tooltip: t.discover.search,
          onPressed: () => _search(context),
        ),
        CalmIconButton(
          icon: Icons.reorder_rounded,
          tooltip: t.discover.customOrder,
          onPressed: () => showPluginOrderDialog(context),
        ),
      ],
      body: RefreshIndicator(
        onRefresh: () => ref.read(discoverProvider.notifier).reload(),
        child: _buildPluginHome(context),
      ),
    );
  }

  Widget _buildPluginHome(BuildContext context) {
    final pluginUuids = ref.watch(
      discoverProvider.select((s) => s.plugins.keys.toList()),
    );

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 120),
      children: [
        _buildPluginStoreButton(context),
        const SizedBox(height: 16),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: CalmSectionHeader(
            title: t.discover.pluginManagement,
            countText: pluginUuids.isEmpty ? null : '${pluginUuids.length}',
          ),
        ),
        const SizedBox(height: 8),
        if (pluginUuids.isEmpty)
          CalmEmptyState(
            icon: Icons.extension_outlined,
            title: t.discover.noPlugins,
            action: CalmButton(
              label: t.discover.pluginStore,
              icon: Icons.storefront_outlined,
              variant: CalmButtonVariant.tonal,
              size: CalmButtonSize.xs,
              onPressed: () => context.pushRoute(const PluginStoreRoute()),
            ),
          )
        else
          for (final uuid in pluginUuids)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _DiscoverPluginCardTile(
                key: ValueKey('discover-plugin-$uuid'),
                uuid: uuid,
                onSearch: () => _openPluginSearch(context, uuid),
                onSettings: (title) =>
                    _openPluginSettings(context, uuid, title),
              ),
            ),
      ],
    ).withWindowsWheel();
  }

  Widget _buildPluginStoreButton(BuildContext context) {
    final c = context.calm;
    final m = context.calmMetrics;
    return CalmCard(
      padding: EdgeInsets.zero,
      radius: 16,
      child: CalmListTile(
        title: t.discover.pluginStore,
        subtitle: t.discover.browseInstall,
        borderRadius: 16,
        onTap: () => context.pushRoute(const PluginStoreRoute()),
        leading: Container(
          width: m.isMobile ? 40 : 34,
          height: m.isMobile ? 40 : 34,
          decoration: BoxDecoration(
            color: c.accentSoft,
            borderRadius: BorderRadius.circular(11),
          ),
          alignment: Alignment.center,
          child: Icon(
            Icons.storefront_outlined,
            size: m.isMobile ? 21 : 18,
            color: c.accent,
          ),
        ),
        trailing: Icon(
          Icons.chevron_right_rounded,
          size: m.isMobile ? 20 : 18,
          color: c.text3,
        ),
      ),
    );
  }

  void _openPluginSearch(BuildContext context, String from) {
    final source = from.trim();
    if (source.isEmpty) {
      showErrorToast(t.error.missingPluginSource(action: t.discover.search));
      return;
    }
    context.pushRoute(
      SearchRoute(
        searchState: SearchStates.initial().copyWith(from: source),
        aggregateMode: false,
      ),
    );
  }

  void _openPluginSettings(BuildContext context, String uuid, String title) {
    context.pushRoute(
      PluginSettingsRoute(
        from: uuid,
        pluginUuid: uuid,
        pluginRuntimeName: uuid,
        pluginDisplayName: title,
      ),
    );
  }

  void _search(BuildContext context) {
    final source = ref.read(discoverProvider.notifier).currentFrom;
    if (source.isEmpty) {
      showErrorToast(t.discover.noPluginForSearch);
      return;
    }
    context.pushRoute(
      SearchRoute(
        searchState: SearchStates.initial().copyWith(from: source),
        aggregateMode: true,
      ),
    );
  }
}

class _DiscoverPluginCardTile extends ConsumerWidget {
  const _DiscoverPluginCardTile({
    super.key,
    required this.uuid,
    required this.onSearch,
    required this.onSettings,
  });

  final String uuid;
  final VoidCallback onSearch;
  final void Function(String title) onSettings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (:plugin, :info, :error, :toggling) = ref.watch(
      discoverPluginCardProvider(uuid),
    );
    if (plugin == null) return const SizedBox.shrink();
    final notifier = ref.read(discoverProvider.notifier);

    return PluginCard(
      pluginUuid: uuid,
      pluginState: plugin,
      info: info,
      error: error,
      isToggling: toggling,
      onSearch: onSearch,
      onSettings: onSettings,
      onToggleEnabled: (enabled) => notifier.toggleEnabled(uuid, enabled),
      onRetry: () => notifier.retryLoadInfo(uuid),
      onAction: (action) =>
          DiscoverRouter.route(context, action: action, currentFrom: uuid),
    );
  }
}
