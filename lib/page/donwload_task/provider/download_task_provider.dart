import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:zephyr/main.dart';
import 'package:zephyr/object_box/model.dart';
import 'package:zephyr/service/download/download_queue_manager.dart';
import 'package:zephyr/service/download/download_service_manager.dart';
import 'package:zephyr/service/download/download_task_repository.dart';

part 'download_task_provider.freezed.dart';
part 'download_task_provider.g.dart';

/// 下载任务页状态。
@freezed
abstract class DownloadTaskListState with _$DownloadTaskListState {
  const factory DownloadTaskListState({
    @Default(false) bool loaded,
    @Default(<DownloadTask>[]) List<DownloadTask> tasks,
    @Default(0) int pendingCount,
  }) = _DownloadTaskListState;
}

/// 下载任务队列 Notifier：合并本地 SQLite 未完成任务与服务端实时任务流。
@riverpod
class DownloadTaskList extends _$DownloadTaskList {
  List<DownloadTask> _localTasks = const <DownloadTask>[];
  List<DownloadTask> _serverTasks = const <DownloadTask>[];

  @override
  DownloadTaskListState build() {
    final watchSub = database.downloadTasks.watchIncomplete().listen((tasks) {
      if (!ref.mounted) return;
      _localTasks = tasks;
      _emitMerged();
    });
    // 服务端任务流在未配置服务器时为 null，此时行为与纯本地模式一致。
    final serverSub = DownloadServiceManager.instance.serverTaskStream?.listen((
      tasks,
    ) {
      if (!ref.mounted) return;
      _serverTasks = tasks;
      _emitMerged();
    });
    ref.onDispose(() {
      unawaited(watchSub.cancel());
      unawaited(serverSub?.cancel());
    });
    unawaited(
      Future.microtask(DownloadServiceManager.instance.refreshServerTasks),
    );
    return const DownloadTaskListState();
  }

  void _emitMerged() {
    final merged = _serverTasks.isEmpty
        ? _localTasks
        : <DownloadTask>[..._localTasks, ..._serverTasks];
    state = DownloadTaskListState(
      loaded: true,
      tasks: merged,
      pendingCount: merged.length,
    );
  }

  Future<void> deleteTask(int taskId) => deleteTasks(<int>[taskId]);

  Future<void> deleteTasks(List<int> taskIds) async {
    if (taskIds.isEmpty) return;
    final localIds = <int>[];
    final serverIds = <int>[];
    for (final id in taskIds.toSet()) {
      if (id < 0) {
        serverIds.add(id);
      } else if (id > 0) {
        localIds.add(id);
      }
    }

    for (final id in serverIds) {
      await DownloadServiceManager.instance.deleteTaskById(id);
    }

    if (localIds.isEmpty) return;
    final incompleteIds = <int>[];
    final completedIds = <int>[];
    for (final id in localIds) {
      final task = await database.downloadTasks.getById(id);
      if (task == null) continue;
      if (task.isCompleted) {
        String? taskKey;
        try {
          taskKey = task.taskInfo?.taskKey;
        } catch (e, st) {
          logger.e(e, stackTrace: st);
          taskKey = null;
        }
        if (taskKey != null) {
          await const DownloadTaskRepository().flushTaskWrites(taskKey);
        }
        completedIds.add(id);
      } else {
        incompleteIds.add(id);
      }
    }

    if (incompleteIds.isNotEmpty) {
      await DownloadQueueManager.instance.cancelTasksByIds(incompleteIds);
    }
    if (completedIds.isNotEmpty) {
      await database.downloadTasks.removeByIds(completedIds);
    }
  }

  Future<void> retryTask(int taskId) =>
      DownloadServiceManager.instance.retryTaskById(taskId);

  Future<void> cancelTask(int taskId) =>
      DownloadServiceManager.instance.cancelTaskById(taskId);

  Future<void> cancelGroup(List<int> taskIds) =>
      DownloadServiceManager.instance.cancelTasksByIds(taskIds);

  Future<void> cancelAll() => DownloadServiceManager.instance.cancelAllTasks();

  void cancelCurrentTask() {
    final running = _serverTasks.where((task) => task.isDownloading).toList();
    if (running.isNotEmpty) {
      for (final task in running) {
        unawaited(DownloadServiceManager.instance.cancelTaskById(task.id));
      }
      return;
    }
    DownloadQueueManager.instance.cancelCurrentTask();
  }

  Future<void> clearCompleted() async {
    await DownloadQueueManager.instance.clearCompletedTasks();
    final completedServerTasks = _serverTasks.where((task) {
      final payload = task.taskInfo;
      return task.isCompleted &&
          payload?.stateCode == 'completed' &&
          payload?.phaseCode != 'cancelled';
    }).toList();
    for (final task in completedServerTasks) {
      await DownloadServiceManager.instance.deleteTaskById(task.id);
    }
  }
}

/// 待处理下载任务数（细粒度订阅）。
@riverpod
int downloadTaskPendingCount(Ref ref) =>
    ref.watch(downloadTaskListProvider.select((s) => s.pendingCount));
