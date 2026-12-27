import 'package:zephyr/page/comic_read/model/normal_comic_ep_info.dart';

/// 半无缝拼接中已加载的章节数据。
class SeamlessChapter {
  const SeamlessChapter({required this.order, required this.epInfo});

  final int order;
  final NormalComicEpInfo epInfo;
}
