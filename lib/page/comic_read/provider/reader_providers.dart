import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:zephyr/page/comic_read/provider/reader_image_size_provider.dart';
import 'package:zephyr/page/comic_read/provider/reader_interaction_providers.dart';
import 'package:zephyr/page/comic_read/provider/reader_seamless_provider.dart';
import 'package:zephyr/page/comic_read/provider/reader_session_config.dart';

export 'package:zephyr/page/comic_read/provider/reader_image_size_provider.dart';
export 'package:zephyr/page/comic_read/provider/reader_initial_chapter_provider.dart';
export 'package:zephyr/page/comic_read/provider/reader_interaction_providers.dart';
export 'package:zephyr/page/comic_read/provider/reader_seamless_provider.dart';
export 'package:zephyr/page/comic_read/provider/reader_session_config.dart';

/// 为单次进入阅读页构造完全隔离的局部 `ProviderScope` overrides。
///
/// 这样切换章节走 `router.replace(ComicReadRoute(...))` 时，新旧两个阅读页
/// 即使在转场动画期间短暂共存，也不会共享任何阅读器内部状态；派生 Provider
/// 与 `.family` Provider 通过 `@Riverpod(dependencies: [...])` 自动绑定到本作用域。
List<Override> buildReaderScopeOverrides(ReaderSessionConfig config) {
  return [
    readerSessionConfigProvider.overrideWithValue(config),
    readerImageSizeProvider.overrideWith(ReaderImageSize.new),
    readerSeamlessProvider.overrideWith(ReaderSeamless.new),
    readerProgressProvider.overrideWith(ReaderProgress.new),
    readerMenuVisibleProvider.overrideWith(ReaderMenuVisible.new),
    readerDesktopFullscreenProvider.overrideWith(ReaderDesktopFullscreen.new),
    readerAutoReadPausedProvider.overrideWith(ReaderAutoReadPaused.new),
    readerZoomStateProvider.overrideWith(ReaderZoomState.new),
  ];
}
