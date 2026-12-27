import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zephyr/provider/picture_provider.dart';
import 'package:zephyr/type/enum.dart';
import 'package:zephyr/util/io/local_image.dart';

/// 发现页和插件商店共用的图标，按 URL 缓存，不依赖插件是否已安装。
class PluginIcon extends ConsumerWidget {
  const PluginIcon({super.key, required this.url, required this.placeholder});

  final String url;
  final Widget placeholder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final iconUrl = url.trim();
    if (iconUrl.isEmpty) return placeholder;

    final pictureInfo = PictureInfo(
      from: 'plugin_icons',
      url: iconUrl,
      path: sha256.convert(utf8.encode(iconUrl)).toString(),
      pictureType: PictureType.avatar,
    );

    final imageState = ref.watch(
      cachedPictureProvider(pictureInfo: pictureInfo, usePlugin: false),
    );
    return imageState.when(
      loading: () => placeholder,
      error: (_, _) => placeholder,
      data: (imagePath) => localImage(
        imagePath,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => placeholder,
      ),
    );
  }
}
