import 'package:auto_route/auto_route.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart' hide SearchBar;
import 'package:zephyr/page/search/provider/search_query_provider.dart';
import 'package:zephyr/page/search/view/search_scheme_renderer.dart';
import 'package:zephyr/ui/ui.dart';

@RoutePage()
class SearchPage extends StatefulWidget {
  final SearchStates searchState;
  final bool aggregateMode;

  const SearchPage({
    super.key,
    required this.searchState,
    this.aggregateMode = true,
  });

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  late final String _sessionId;
  late final SearchSchemeRenderer _renderer;

  @override
  void initState() {
    super.initState();
    _sessionId = createSearchSession(widget.searchState);
    _renderer = SearchSchemeRenderer(aggregateMode: widget.aggregateMode);
  }

  @override
  Widget build(BuildContext context) {
    return ProviderScope(
      overrides: [currentSearchSessionIdProvider.overrideWithValue(_sessionId)],
      child: Scaffold(
        backgroundColor: context.calm.bg,
        body: SafeArea(child: _renderer.build()),
      ),
    );
  }
}
