import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:zephyr/main.dart';
import 'package:zephyr/network/http/picture/picture.dart';
import 'package:zephyr/util/error/error_filter.dart';
import 'package:zephyr/widgets/picture_bloc/models/picture_info.dart';

export 'package:zephyr/widgets/picture_bloc/models/picture_info.dart';

part 'picture_provider.g.dart';

/// 图片资源返回 404 时抛出的语义异常。
class PictureNotFoundException implements Exception {
  const PictureNotFoundException();

  @override
  String toString() => '404';
}

/// 图片加载失败时抛出的可读异常。
class PictureLoadException implements Exception {
  const PictureLoadException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// 图片加载失败时不自动退避重试（交由用户点击手动重试）。
Duration? _noRetry(int retryCount, Object error) => null;

/// 按 [PictureInfo] 缓存并加载图片路径。
///
/// 使用 Riverpod `FutureProvider.autoDispose.family` 自动按值去重并管理取消与释放；
/// 失败时通过 `ref.invalidate(cachedPictureProvider(...))` 触发重试。
@Riverpod(retry: _noRetry)
Future<String> cachedPicture(
  Ref ref, {
  required PictureInfo pictureInfo,
  bool usePlugin = true,
}) async {
  try {
    final picturePath = await getCachePicture(
      from: pictureInfo.from,
      url: pictureInfo.url,
      path: pictureInfo.path,
      cartoonId: pictureInfo.cartoonId,
      chapterId: pictureInfo.chapterId,
      pictureType: pictureInfo.pictureType,
      extern: pictureInfo.extern,
      usePlugin: usePlugin,
    );
    if (picturePath == '404') {
      throw const PictureNotFoundException();
    }
    return picturePath;
  } on PictureNotFoundException {
    rethrow;
  } catch (e, s) {
    if (e.toString().contains('404')) {
      throw const PictureNotFoundException();
    }
    logger.e(e, stackTrace: s);
    throw PictureLoadException(normalizeSearchErrorMessage(e));
  }
}

/// 判断异步图片错误是否为 404。
bool isPictureNotFoundError(Object error) =>
    error is PictureNotFoundException || error.toString().contains('404');
