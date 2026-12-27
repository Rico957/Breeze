import 'package:auto_route/auto_route.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zephyr/config/router/router.gr.dart';
import 'package:zephyr/provider/picture_provider.dart';
import 'package:zephyr/ui/ui.dart';
import 'package:zephyr/util/io/local_image.dart';

/// 用户头像（CalmUI 版）：圆角描边环 + 柔和底色兜底，点击可看大图。
class UserAvatar extends ConsumerWidget {
  final PictureInfo pictureInfo;

  const UserAvatar({super.key, required this.pictureInfo});

  static const double _size = 75;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.calm;
    final imageState = ref.watch(
      cachedPictureProvider(pictureInfo: pictureInfo),
    );
    return SizedBox(
      height: _size,
      width: _size,
      child: imageState.when(
        loading: () => _frame(child: const Center(child: CalmLoading())),
        data: (imagePath) => GestureDetector(
          onTap: () {
            context.pushRoute(FullRouteImageRoute(imagePath: imagePath));
          },
          child: _frame(
            child: pictureInfo.url.contains('nopic-Male.gif')
                ? Image.asset(
                    'asset/image/assets/default_cover.png',
                    fit: BoxFit.cover,
                  )
                : localImage(imagePath, fit: BoxFit.cover),
          ),
        ),
        error: (error, _) {
          if (isPictureNotFoundError(error)) {
            return _frame(
              child: Image.asset(
                'asset/image/assets/default_cover.png',
                fit: BoxFit.cover,
              ),
            );
          }
          return _frame(
            child: Center(
              child: MouseRegion(
                cursor: SystemMouseCursors.click,
                child: GestureDetector(
                  onTap: () => ref.invalidate(
                    cachedPictureProvider(pictureInfo: pictureInfo),
                  ),
                  child: Icon(
                    Icons.refresh_rounded,
                    size: context.calmMetrics.isMobile ? 24 : 20,
                    color: c.text3,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _frame({required Widget child}) {
    return Builder(
      builder: (context) {
        final c = context.calm;
        return Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: c.surface2,
            border: Border.all(color: c.accentBorder, width: 1.5),
          ),
          clipBehavior: Clip.antiAlias,
          child: child,
        );
      },
    );
  }
}
