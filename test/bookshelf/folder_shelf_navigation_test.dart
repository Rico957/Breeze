import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zephyr/page/bookshelf/provider/folder_shelf_provider.dart';
import 'package:zephyr/page/bookshelf/models/shelf_page_mode.dart';

void main() {
  ProviderContainer createContainer() {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    return container;
  }

  test('进两级文件夹后 goBack 逐级回退，到根停住', () async {
    final container = createContainer();
    final notifier = container.read(
      folderShelfProvider(ShelfPageMode.favorite).notifier,
    );

    unawaited(notifier.enterFolder('A'));
    expect(
      container.read(folderShelfProvider(ShelfPageMode.favorite)).currentPath,
      'A',
    );

    unawaited(notifier.enterFolder('A/B'));
    expect(
      container.read(folderShelfProvider(ShelfPageMode.favorite)).currentPath,
      'A/B',
    );

    unawaited(notifier.goBack());
    expect(
      container.read(folderShelfProvider(ShelfPageMode.favorite)).currentPath,
      'A',
    );

    unawaited(notifier.goBack());
    expect(
      container.read(folderShelfProvider(ShelfPageMode.favorite)).isRoot,
      isTrue,
    );

    // 根上再退：无变化，不抛。
    unawaited(notifier.goBack());
    expect(
      container.read(folderShelfProvider(ShelfPageMode.favorite)).isRoot,
      isTrue,
    );
  });

  test('goHome 直接回根，根上调用无变化', () async {
    final container = createContainer();
    final notifier = container.read(
      folderShelfProvider(ShelfPageMode.favorite).notifier,
    );

    unawaited(notifier.enterFolder('A/B/C'));
    expect(
      container.read(folderShelfProvider(ShelfPageMode.favorite)).currentPath,
      'A/B/C',
    );

    unawaited(notifier.goHome());
    expect(
      container.read(folderShelfProvider(ShelfPageMode.favorite)).isRoot,
      isTrue,
    );

    unawaited(notifier.goHome());
    expect(
      container.read(folderShelfProvider(ShelfPageMode.favorite)).isRoot,
      isTrue,
    );
  });

  test('history 模式忽略文件夹导航事件，恒为根', () async {
    final container = createContainer();
    final notifier = container.read(
      folderShelfProvider(ShelfPageMode.history).notifier,
    );

    unawaited(notifier.enterFolder('A'));
    expect(
      container.read(folderShelfProvider(ShelfPageMode.history)).isRoot,
      isTrue,
    );

    unawaited(notifier.goBack());
    expect(
      container.read(folderShelfProvider(ShelfPageMode.history)).isRoot,
      isTrue,
    );
  });
}
