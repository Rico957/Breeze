# comic_read 模块架构与维护说明

> 阅读器已统一迁移至 **Riverpod 3 代码生成（`@Riverpod` / `riverpod_generator`）** 的作用域依赖图架构：异步首章走原生 `AsyncValue`、下游状态由 Provider 依赖图自动初始化与派生、热路径拆为原子 Provider 与 autoDispose `.family` Provider。

---

## 1. 目录结构

```text
comic_read/
├── comic_read.dart                        # barrel：对外 export
├── ARCHITECTURE.md                        # 本文
│
├── domain/                                # 纯领域逻辑（无 Flutter / Riverpod 依赖，易单测）
│   ├── reader_chapter_catalog.dart        # 章节目录索引（order <-> index、相邻章、排序）
│   └── reader_slot_mapper.dart            # 预计算槽位布局（ReaderSlotLayout / remap / 高度估算）
│
├── provider/                              # `@Riverpod` 代码生成的局部作用域状态层
│   ├── reader_providers.dart              # barrel + buildReaderScopeOverrides()
│   ├── reader_session_config.dart         # 会话配置 + 派生目录 readerChapterCatalogProvider
│   ├── reader_initial_chapter_provider.dart # 首章异步加载（AsyncValue<LoadedInitialChapter?>）
│   ├── reader_image_size_provider.dart    # 图片尺寸缓存 + family: readerSlotImageSizeProvider
│   ├── reader_seamless_provider.dart      # 半无缝状态机 + 派生 layout / totalSlots / currentChapter / boundary / range
│   └── reader_interaction_providers.dart  # 原子交互 Provider + family: readerShouldUpgradeImageProvider / readerIsActiveRowSlotProvider
│
├── view/
│   └── comic_read.dart                    # 路由入口（ProviderScope）+ 平台/滚动副作用接线
│
├── controller/                            # 平台与手势副作用控制器（不持有长期 UI 状态，不触发 setState）
├── widgets/                               # 按职责拆分，组件直接 watch 所需原子 / family Provider
├── method/                                # 数据读取、跳转、手势纯计算、图片头解析、缓存存储
├── model/                                 # 领域与页面模型
├── json/                                  # 章节 JSON 模型
└── type/                                  # 类型别名（ChapterExtern）
```

---

## 2. Provider 依赖图与数据流

每次打开 `ComicReadPage` 都会通过 `ProviderScope(overrides: buildReaderScopeOverrides(config))` 创建独立作用域：
- 换章走 `router.replace(ComicReadRoute(...))` 时，新旧阅读页完全隔离；
- 退出阅读页时作用域销毁，自动触发 `ReaderImageSize` 落盘等 `ref.onDispose` 清理；
- `.family` Provider 默认 autoDispose，图片滑出屏幕缓存区后自动回收订阅。

```text
effectiveReadSettingProvider (@Riverpod 全局)
        │
readerSessionConfigProvider (局部 override)
 ├──► readerChapterCatalogProvider
 └──► readerInitialChapterProvider (AsyncValue<LoadedInitialChapter?>)
       ├──► readerImageSizeProvider ──► readerSlotImageSizeProvider(cacheIndex)
       │                            └── readerDoubleSlotImageSizeProvider(left, right)
       └──► readerSeamlessProvider
             ├──► readerSlotLayoutProvider ──► readerTotalSlotsProvider
             ├──► readerCurrentChapterProvider
             ├──► readerBoundaryCapabilityProvider
             └──► readerChapterSlotRangeProvider

原子交互 Provider（互不干扰）：
 ├── readerProgressProvider        (currentSlot / sliderValue / rolling flags)
 ├── readerMenuVisibleProvider     (bool)
 ├── readerDesktopFullscreenProvider (bool)
 ├── readerAutoReadPausedProvider  (bool)
 └── readerZoomStateProvider       (isZoomed / isScrollLocked / isCtrlPressed)
       └──► readerShouldUpgradeImageProvider(slotIndex, isColumn)  [未放大时不订阅 currentSlot]
       └──► readerIsActiveRowSlotProvider(slotIndex)
```

---

## 3. 细粒度监听原则（加新功能必看）

1. **优先拆小 Provider / 派生 Provider，不要往大 `State` 塞无关字段**：独立开关（菜单、全屏、暂停等）各自做成原子 `@Riverpod` Notifier，组件直接 `ref.watch(xxxProvider)`。
2. **异步加载用原生 `AsyncValue`**：不要手写 `enum Status { initial, success, failure }` + `errorMessage`；重试直接 `ref.invalidate(...)`。
3. **跨 Provider 派生用 `ref.watch` 在 Provider 内部完成**：不要在 Widget 里用 `ref.listen` 把 A 的字段抄到 B（如 `totalSlots` 直接由 `readerSlotLayoutProvider` 派生）。
4. **多实例列表项用 autoDispose `.family` Provider**：例如 `readerSlotImageSizeProvider(cacheIndex)` 与 `readerShouldUpgradeImageProvider(...)`，正常滚动时已挂载图片 **0 次重建**。
5. 修改 `@Riverpod` 或 `@freezed` 定义后，统一执行 `dart ./script/codegen/code_generate.dart`。
