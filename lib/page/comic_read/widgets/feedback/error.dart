import 'package:auto_route/auto_route.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zephyr/i18n/strings.g.dart';
import 'package:zephyr/main.dart';
import 'package:zephyr/page/comic_read/provider/reader_initial_chapter_provider.dart';
import 'package:zephyr/ui/ui.dart';

class ComicErrorWidget extends ConsumerWidget {
  final Object error;

  const ComicErrorWidget({super.key, required this.error});

  String get _displayMessage {
    final raw = error.toString();
    const prefix = 'Exception: ';
    return raw.startsWith(prefix) ? raw.substring(prefix.length) : raw;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final message = _displayMessage;
    logger.d(message);
    // 离线章节目录为空时不是加载失败，回到上一页即可，不给重试按钮。
    final isChapterMissing =
        error is ReaderChapterMissingException ||
        message.toLowerCase().contains('no element');

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: isChapterMissing
              ? CalmEmptyState(
                  icon: Icons.download_for_offline_outlined,
                  title: t.reader.chapterNotDownloaded,
                  action: CalmButton(
                    label: t.common.back,
                    icon: Icons.arrow_back_rounded,
                    variant: CalmButtonVariant.secondary,
                    // 阅读页是全屏路由，eink 设备上没有可靠的手势返回；
                    // 错误页必须自带退出键，否则会被困在这里。
                    onPressed: () => context.pop(),
                  ),
                )
              : CalmErrorState(
                  title: t.error.loadFailed,
                  errorDetail: message,
                  errorDetailMaxLines: 3,
                  primaryLabel: t.common.back,
                  onPrimary: () => context.pop(),
                  retryLabel: t.common.retry,
                  onRetry: () => ref.invalidate(readerInitialChapterProvider),
                ),
        ),
      ),
    );
  }
}
