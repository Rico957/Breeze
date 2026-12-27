import 'package:auto_route/auto_route.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zephyr/i18n/strings.g.dart';
import 'package:zephyr/page/plugin_home/provider/plugin_home_provider.dart';
import 'package:zephyr/page/plugin_home/view/plugin_home_scaffold.dart';

/// 第一页：插件首页。
@RoutePage()
class PluginHomePage extends StatelessWidget {
  const PluginHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return PluginHomeScaffold(
      pageTitle: t.navigation.home,
      selectorTitle: t.navigation.home,
      mode: PluginHomeMode.home,
    );
  }
}

/// 第二页：云端收藏。
@RoutePage()
class PluginCloudFavoritePage extends StatelessWidget {
  const PluginCloudFavoritePage({super.key});

  @override
  Widget build(BuildContext context) {
    return PluginHomeScaffold(
      pageTitle: t.oldHome.cloudFavorite,
      selectorTitle: t.oldHome.cloudFavorite,
      mode: PluginHomeMode.cloudFavorite,
    );
  }
}
