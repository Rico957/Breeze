import 'package:auto_route/auto_route.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zephyr/config/global/global_setting.dart';
import 'package:zephyr/config/router/router.gr.dart';
import 'package:zephyr/i18n/strings.g.dart';
import 'package:zephyr/page/comic_read/widgets/image/image_display.dart';
import 'package:zephyr/provider/comic_read_preference_provider.dart';
import 'package:zephyr/provider/picture_provider.dart';
import 'package:zephyr/type/enum.dart';
import 'package:zephyr/util/context/context_extensions.dart';

class ReadImageWidget extends ConsumerStatefulWidget {
  final PictureInfo pictureInfo;
  final int index;
  final bool isColumn;
  final int? cacheIndex;
  final int? displayNumber;
  final Alignment imageAlignment;

  const ReadImageWidget({
    super.key,
    required this.pictureInfo,
    required this.index,
    required this.isColumn,
    this.cacheIndex,
    this.displayNumber,
    this.imageAlignment = Alignment.center,
  });

  @override
  ConsumerState<ReadImageWidget> createState() => _ReadImageWidgetState();
}

class _ReadImageWidgetState extends ConsumerState<ReadImageWidget> {
  int get displayIndex => widget.displayNumber ?? widget.index + 1;
  int get cacheIndex => widget.cacheIndex ?? widget.index;
  bool get isColumn => widget.isColumn;

  @override
  Widget build(BuildContext context) {
    // 只监听背景色模式，其余阅读设置变更不会触发每一张图片的容器重建。
    final bgMode = ref.watch(
      effectiveReadSettingProvider.select((s) => s.readerBackgroundMode),
    );
    final brightness = Theme.of(context).brightness;
    final bgHelper = ReadSettingState(readerBackgroundMode: bgMode);
    final backgroundColor = bgHelper.resolveReaderBackgroundColor(brightness);
    final foregroundColor = bgHelper.resolveReaderForegroundColor(brightness);
    final pictureInfoTemp = widget.pictureInfo.copyWith(
      pictureType: PictureType.page,
    );
    final imageState = ref.watch(
      cachedPictureProvider(pictureInfo: pictureInfoTemp),
    );

    return SizedBox(
      width: context.screenWidth,
      child: imageState.when(
        loading: () => placeholder(
          backgroundColor: backgroundColor,
          foregroundColor: foregroundColor,
        ),
        data: (imagePath) => GestureDetector(
          onLongPress: () {
            context.pushRoute(FullRouteImageRoute(imagePath: imagePath));
          },
          child: Container(
            color: backgroundColor,
            child: ImageDisplay(
              imagePath: imagePath,
              isColumn: isColumn,
              pageSlotIndex: widget.index,
              sizeCacheIndex: cacheIndex,
              imageAlignment: widget.imageAlignment,
            ),
          ),
        ),
        error: (error, _) {
          if (isPictureNotFoundError(error)) {
            return Image.asset(
              'asset/image/error_image/404.png',
              fit: BoxFit.fill,
            );
          }
          return Container(
            color: backgroundColor,
            child: InkWell(
              onTap: () => ref.invalidate(
                cachedPictureProvider(pictureInfo: pictureInfoTemp),
              ),
              child: Center(
                child: Text(
                  t.reader.imageLoadFailedRetry(error: error.toString()),
                  style: TextStyle(fontSize: 20, color: foregroundColor),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget placeholder({
    required Color backgroundColor,
    required Color foregroundColor,
  }) => Container(
    color: backgroundColor,
    child: Center(
      child: Text(
        displayIndex.toString(),
        style: TextStyle(
          fontFamily: 'Pacifico-Regular',
          color: foregroundColor,
          fontSize: 150,
        ),
      ),
    ),
  );
}
