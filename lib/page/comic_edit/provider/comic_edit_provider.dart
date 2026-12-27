import 'dart:async';
import 'dart:io';

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:zephyr/i18n/strings.g.dart';
import 'package:zephyr/object_box/model.dart';
import 'package:zephyr/page/comic_edit/method/comic_edit_document.dart';
import 'package:zephyr/page/comic_edit/method/comic_edit_service.dart';
import 'package:zephyr/widgets/toast.dart';

part 'comic_edit_provider.freezed.dart';
part 'comic_edit_provider.g.dart';

@freezed
abstract class ComicEditState with _$ComicEditState {
  const ComicEditState._();

  const factory ComicEditState({
    @Default(true) bool loading,
    @Default(false) bool busy,
    @Default(0) Object imageRevision,
    @Default(false) bool locked,
    @Default('') String error,
    UnifiedComicDownload? record,
    ComicEditDocument? document,
    @Default('') String selectedChapterId,
    @Default(<String>{}) Set<String> selectedImagePaths,
  }) = _ComicEditState;

  List<Map<String, dynamic>> get chapters =>
      document?.chapterMaps ?? const <Map<String, dynamic>>[];

  String get title => document?.title ?? record?.title ?? '';

  Map<String, dynamic> get cover =>
      document?.cover ?? const <String, dynamic>{};

  Map<String, dynamic>? get selectedChapter {
    final id = selectedChapterId;
    for (final chapter in chapters) {
      if (comicEditChapterId(chapter) == id) return chapter;
    }
    return chapters.isEmpty ? null : chapters.first;
  }

  List<Map<String, dynamic>> get selectedImages {
    final chapter = selectedChapter;
    if (chapter == null) return const <Map<String, dynamic>>[];
    return ((chapter['images'] as List?) ?? const <dynamic>[])
        .whereType<Map>()
        .map((image) => Map<String, dynamic>.from(image))
        .toList();
  }
}

/// 漫画编辑页 Notifier（按 `from` + `comicId` 隔离）。
@riverpod
class ComicEdit extends _$ComicEdit {
  static const _service = ComicEditService();

  @override
  ComicEditState build({required String from, required String comicId}) {
    unawaited(Future.microtask(load));
    return const ComicEditState();
  }

  bool get isMounted => ref.mounted;

  Future<void> load() async {
    if (!ref.mounted || state.busy) return;
    state = state.copyWith(loading: true, error: '');
    try {
      final record = await _service.findRecord(from, comicId);
      if (!ref.mounted) return;
      if (record == null) {
        state = ComicEditState(loading: false, error: t.comicEdit.notFound);
        return;
      }
      if (await _service.hasIncompleteDownload(from, comicId)) {
        if (!ref.mounted) return;
        state = state.copyWith(loading: false, locked: true, record: record);
        return;
      }
      final document = _service.loadDocument(record);
      state = state.copyWith(
        loading: false,
        locked: false,
        imageRevision: Object(),
        record: record,
        document: document,
        selectedChapterId: _resolveSelectedChapter(
          document,
          state.selectedChapterId,
        ),
        selectedImagePaths: const <String>{},
      );
    } catch (e) {
      if (ref.mounted)
        state = state.copyWith(loading: false, error: e.toString());
    }
  }

  Future<void> saveTitle(String value) async {
    if (!ref.mounted) return;
    if (value.trim().isEmpty) {
      state = state.copyWith(error: t.comicEdit.titleEmpty);
      return;
    }
    await _run(
      () => _service.updateTitle(from: from, comicId: comicId, title: value),
      successMessage: t.comicEdit.saveSuccess,
    );
  }

  Future<void> saveCover(File file) {
    return _run(
      () => _service.updateCover(from: from, comicId: comicId, source: file),
      successMessage: t.comicEdit.coverUpdated,
      bumpImageRevision: true,
    );
  }

  Future<void> saveCoverFromImage(String chapterId, String imagePath) {
    return _run(
      () => _service.updateCoverFromImage(
        from: from,
        comicId: comicId,
        chapterId: chapterId,
        imagePath: imagePath,
      ),
      successMessage: t.comicEdit.coverUpdated,
      bumpImageRevision: true,
    );
  }

  Future<void> renameChapter(String chapterId, String name) async {
    if (!ref.mounted) return;
    if (name.trim().isEmpty) {
      state = state.copyWith(error: t.comicEdit.chapterNameEmpty);
      return;
    }
    await _run(
      () => _service.renameChapter(
        from: from,
        comicId: comicId,
        chapterId: chapterId,
        name: name,
      ),
      successMessage: t.comicEdit.chapterRenamed,
    );
  }

  Future<void> addChapter(String name) async {
    if (!ref.mounted) return;
    if (name.trim().isEmpty) {
      state = state.copyWith(error: t.comicEdit.chapterNameEmpty);
      return;
    }
    await _run(
      () => _service.addChapter(from: from, comicId: comicId, name: name),
      successMessage: t.comicEdit.chapterAdded,
      selectChapter: (document) => document.chapterMaps.isEmpty
          ? ''
          : comicEditChapterId(document.chapterMaps.last),
    );
  }

  Future<void> deleteChapter(String chapterId) async {
    if (!ref.mounted || chapterId.trim().isEmpty) return;
    await _run(
      () => _service.deleteChapter(
        from: from,
        comicId: comicId,
        chapterId: chapterId,
      ),
      successMessage: t.comicEdit.chapterDeleted,
      bumpImageRevision: true,
    );
  }

  Future<void> setChapterVolume(String chapterId, String groupTitle) async {
    await _run(
      () => _service.setChapterVolume(
        from: from,
        comicId: comicId,
        chapterId: chapterId,
        groupTitle: groupTitle,
      ),
      successMessage: t.comicEdit.volumeUpdated,
    );
  }

  Future<void> importImagesToChapter(String chapterId, List<File> files) async {
    if (!ref.mounted || files.isEmpty || chapterId.isEmpty) return;
    await _run(
      () => _service.importImagesToChapter(
        from: from,
        comicId: comicId,
        chapterId: chapterId,
        files: files,
      ),
      successMessage: t.comicEdit.imagesImported(count: files.length),
      selectChapter: (_) => chapterId,
      bumpImageRevision: true,
    );
  }

  Future<void> importChaptersFromPath({
    required String sourcePath,
    required bool isDirectory,
    String? cleanupRoot,
    String uncategorizedName = '未分类',
  }) async {
    await _run(
      () => _service.importChaptersFromPath(
        from: from,
        comicId: comicId,
        sourcePath: sourcePath,
        isDirectory: isDirectory,
        cleanupRoot: cleanupRoot,
        uncategorizedName: uncategorizedName,
      ),
      successMessage: t.comicEdit.chaptersImported,
      bumpImageRevision: true,
    );
  }

  Future<void> reorderChapters(int oldIndex, int newIndex) async {
    if (!ref.mounted || state.busy || state.loading || state.locked) return;
    final chapters = state.chapters;
    if (oldIndex < 0 || oldIndex >= chapters.length) return;
    if (newIndex < 0 || newIndex >= chapters.length) return;
    if (oldIndex == newIndex) return;

    final ordered = chapters.map(comicEditChapterId).toList();
    final moved = ordered.removeAt(oldIndex);
    ordered.insert(newIndex, moved);

    final document = state.document;
    if (document == null) return;
    state = state.copyWith(document: document.reorderChapters(ordered));
    await _run(
      () => _service.reorderChapters(
        from: from,
        comicId: comicId,
        orderedChapterIds: ordered,
      ),
    );
    if (ref.mounted && state.error.isNotEmpty) {
      await load();
    }
  }

  void selectChapter(String chapterId) {
    if (!ref.mounted || chapterId == state.selectedChapterId) return;
    state = state.copyWith(
      selectedChapterId: chapterId,
      selectedImagePaths: const <String>{},
    );
  }

  void toggleImage(String path) {
    if (!ref.mounted) return;
    final next = Set<String>.from(state.selectedImagePaths);
    if (!next.add(path)) {
      next.remove(path);
    }
    state = state.copyWith(selectedImagePaths: next);
  }

  void selectAllImages() {
    if (!ref.mounted) return;
    final paths = state.selectedImages
        .map((image) => image['path']?.toString() ?? '')
        .where((path) => path.isNotEmpty)
        .toSet();
    state = state.copyWith(selectedImagePaths: paths);
  }

  void clearSelection() {
    if (!ref.mounted || state.selectedImagePaths.isEmpty) return;
    state = state.copyWith(selectedImagePaths: const <String>{});
  }

  Future<void> reorderImages(List<String> orderedPaths) async {
    if (!ref.mounted || state.busy || state.loading || state.locked) return;
    final document = state.document;
    final chapterId = state.selectedChapterId;
    if (document == null || chapterId.isEmpty) return;

    final currentPaths = state.selectedImages
        .map((image) => image['path']?.toString() ?? '')
        .where((path) => path.isNotEmpty)
        .toList();
    if (_listEquals(currentPaths, orderedPaths)) return;

    final optimistic = document.reorderImages(chapterId, orderedPaths);
    state = state.copyWith(
      document: optimistic,
      selectedImagePaths: const <String>{},
    );
    await _run(
      () => _service.reorderImages(
        from: from,
        comicId: comicId,
        chapterId: chapterId,
        orderedPaths: orderedPaths,
      ),
    );
    if (ref.mounted && state.error.isNotEmpty) {
      await load();
    }
  }

  Future<void> deleteSelectedImages() async {
    final paths = state.selectedImagePaths.toList();
    if (paths.isEmpty) return;
    final chapterId = state.selectedChapterId;
    await _run(
      () => _service.deleteImages(
        from: from,
        comicId: comicId,
        chapterId: chapterId,
        imagePaths: paths,
      ),
      successMessage: t.comicEdit.deletedCount(count: paths.length),
      bumpImageRevision: true,
    );
  }

  Future<void> moveSelectedToChapter(String targetChapterId) async {
    final paths = state.selectedImagePaths.toList();
    if (paths.isEmpty) return;
    final sourceChapterId = state.selectedChapterId;
    await _run(
      () => _service.moveImages(
        from: from,
        comicId: comicId,
        sourceChapterId: sourceChapterId,
        targetChapterId: targetChapterId,
        imagePaths: paths,
      ),
      successMessage: t.comicEdit.movedCount(count: paths.length),
      selectChapter: (_) => targetChapterId,
      bumpImageRevision: true,
    );
  }

  Future<void> _run(
    Future<ComicEditDocument> Function() action, {
    String? successMessage,
    String Function(ComicEditDocument document)? selectChapter,
    bool bumpImageRevision = false,
  }) async {
    if (!ref.mounted || state.busy || state.loading || state.locked) return;
    state = state.copyWith(busy: true, error: '');
    try {
      final document = await action();
      if (!ref.mounted) return;
      final record = await _service.findRecord(from, comicId);
      if (!ref.mounted) return;
      final selectedChapterId =
          selectChapter?.call(document) ??
          _resolveSelectedChapter(document, state.selectedChapterId);
      state = state.copyWith(
        busy: false,
        record: record,
        document: document,
        imageRevision: bumpImageRevision ? Object() : state.imageRevision,
        selectedChapterId: selectedChapterId,
        selectedImagePaths: const <String>{},
      );
      if (successMessage != null) {
        showSuccessToast(successMessage);
      }
    } on ComicEditLockedException {
      if (ref.mounted) state = state.copyWith(busy: false, locked: true);
    } catch (e) {
      if (ref.mounted) state = state.copyWith(busy: false, error: e.toString());
    }
  }

  String _resolveSelectedChapter(ComicEditDocument document, String current) {
    final chapters = document.chapterMaps;
    if (chapters.isEmpty) return '';
    for (final chapter in chapters) {
      if (comicEditChapterId(chapter) == current) return current;
    }
    return comicEditChapterId(chapters.first);
  }

  bool _listEquals(List<String> a, List<String> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
