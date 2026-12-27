import 'package:auto_route/auto_route.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';
import 'package:zephyr/config/router/router.gr.dart';
import 'package:zephyr/network/http/plugin/unified_comic_plugin.dart';
import 'package:zephyr/page/search/provider/search_query_provider.dart';
import 'package:zephyr/page/search/widget/search_bar.dart'
    show showPluginAdvancedSearchDialog;
import 'package:zephyr/page/search/widget/search_input_dialog.dart';
import 'package:zephyr/page/search_result/provider/search_result_provider.dart';
import 'package:zephyr/i18n/strings.g.dart';
import 'package:zephyr/ui/ui.dart';
import 'package:zephyr/widgets/toast.dart';

class SearchResultBar extends ConsumerWidget implements PreferredSizeWidget {
  const SearchResultBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.calm;

    return AppBar(
      elevation: 0,
      scrolledUnderElevation: 0,
      backgroundColor: c.bg,
      foregroundColor: c.text,
      surfaceTintColor: Colors.transparent,
      titleSpacing: 0,
      automaticallyImplyLeading: false,
      title: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            CalmIconButton(
              icon: Icons.arrow_back_rounded,
              tooltip: t.common.back,
              onPressed: () => context.maybePop(),
            ),
            if (context.calmMetrics.isPhone) const SizedBox(width: 6),
            Expanded(
              child: Consumer(
                builder: (context, ref, _) {
                  final keyword = ref.watch(currentSearchKeywordProvider);
                  return SearchQueryField(
                    query: keyword,
                    hintText: t.search.searchHint,
                    semanticLabel: t.search.title,
                    onTap: () => _openSearchPage(context, ref),
                  );
                },
              ),
            ),
            if (context.calmMetrics.isPhone) const SizedBox(width: 6),
            CalmIconButton(
              icon: Icons.tune_rounded,
              tooltip: t.search.advancedSearchOptions,
              onPressed: () => _search(context, ref),
            ),
          ],
        ),
      ),
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Divider(height: 1, thickness: 1, color: c.border),
      ),
    );
  }

  void _openSearchPage(BuildContext context, WidgetRef ref) {
    final stack = context.router.stack;
    if (stack.length <= 1) return;

    final previousRoute = stack[stack.length - 2];
    if (previousRoute.name == SearchRoute.name) {
      context.maybePop();
      return;
    }

    final sessionId = ref.read(currentSearchSessionIdProvider);
    context.replaceRoute(
      SearchRoute(
        key: ValueKey(const Uuid().v4()),
        searchState: ref.read(searchQueryProvider(sessionId)),
        aggregateMode: false,
      ),
    );
  }

  Future<void> _search(BuildContext context, WidgetRef ref) async {
    final sessionId = ref.read(currentSearchSessionIdProvider);
    final queryProvider = searchQueryProvider(sessionId);
    final inputStates = withSearchInputExtern(ref.read(queryProvider));
    final source = inputStates.from;
    if (source.trim().isEmpty) {
      showWarningToast(t.search.advancedSearchNotSupported);
      return;
    }
    final scheme = await _loadAdvancedSearchScheme(
      source,
      searchInputExtern(inputStates),
    );
    if (!context.mounted) return;
    if (scheme == null) {
      showWarningToast(t.search.advancedSearchNotSupported);
      return;
    }
    final states = await showPluginAdvancedSearchDialog(
      context,
      initialState: inputStates,
      fields: scheme.fields,
      values: scheme.values,
    );

    if (states == null) return;
    final next = states.copyWith(
      inputPluginExtern: Map<String, dynamic>.from(states.pluginExtern),
    );
    ref.read(queryProvider.notifier).update(next);
    if (!context.mounted) return;

    await ref
        .read(searchResultProvider.notifier)
        .search(const SearchEvent().copyWith(searchStates: next));
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight + 1); // 高度要加上分割线

  Future<_AdvancedSearchScheme?> _loadAdvancedSearchScheme(
    String from,
    Map<String, dynamic> extern,
  ) async {
    try {
      final response = await callUnifiedComicPlugin(
        from: from,
        fnPath: 'getAdvancedSearchScheme',
        core: const <String, dynamic>{},
        extern: extern,
      );
      final scheme = Map<String, dynamic>.from(
        (response.data['scheme'] as Map?) ?? const <String, dynamic>{},
      );
      final data = Map<String, dynamic>.from(
        (response.data['data'] as Map?) ?? const <String, dynamic>{},
      );
      final fields = ((scheme['fields'] as List?) ?? const [])
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();

      if (fields.isEmpty) {
        return null;
      }

      final values = Map<String, dynamic>.from(
        (data['values'] as Map?) ?? const <String, dynamic>{},
      );
      _mergeExternValues(fields, extern, values);
      return _AdvancedSearchScheme(
        source: response.source.isNotEmpty ? response.source : from,
        fields: fields,
        values: values,
      );
    } catch (_) {
      return null;
    }
  }

  void _mergeExternValues(
    List<Map<String, dynamic>> fields,
    Map<String, dynamic> extern,
    Map<String, dynamic> values,
  ) {
    for (final field in fields) {
      final key = field['key']?.toString() ?? '';
      if (key.isEmpty || !extern.containsKey(key)) {
        continue;
      }
      final externValue = extern[key];
      if (externValue is Map) {
        values[key] = externValue.entries
            .where((entry) => entry.value == true)
            .map((entry) => entry.key.toString())
            .toList();
      } else {
        values[key] = externValue;
      }
    }
  }
}

class _AdvancedSearchScheme {
  const _AdvancedSearchScheme({
    required this.source,
    required this.fields,
    required this.values,
  });

  final String source;
  final List<Map<String, dynamic>> fields;
  final Map<String, dynamic> values;
}
