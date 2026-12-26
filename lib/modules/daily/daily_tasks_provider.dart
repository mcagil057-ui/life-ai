import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'daily_task.dart';
import 'daily_task_repository.dart';

final dailyTaskRepositoryProvider = Provider<DailyTaskRepository>(
  (ref) => SharedPreferencesDailyTaskRepository(),
);

final dailyTasksProvider =
    AsyncNotifierProvider<DailyTasksNotifier, List<DailyTask>>(
  DailyTasksNotifier.new,
);

class DailyTasksNotifier extends AsyncNotifier<List<DailyTask>> {
  @override
  FutureOr<List<DailyTask>> build() {
    return ref.watch(dailyTaskRepositoryProvider).loadTasks();
  }

  Future<void> upsert(DailyTask task) async {
    final current = state.asData?.value ?? const <DailyTask>[];
    final index = current.indexWhere((item) => item.id == task.id);
    final next = [...current];
    if (index == -1) {
      next.add(task);
    } else {
      next[index] = task;
    }
    await _save(next);
  }

  Future<void> setCompleted(String id, bool isCompleted) async {
    final current = state.asData?.value ?? const <DailyTask>[];
    final next = [
      for (final task in current)
        if (task.id == id) task.copyWith(isCompleted: isCompleted) else task,
    ];
    await _save(next);
  }

  Future<void> delete(String id) async {
    final current = state.asData?.value ?? const <DailyTask>[];
    await _save(current.where((task) => task.id != id).toList());
  }

  Future<void> _save(List<DailyTask> tasks) async {
    state = AsyncData(tasks);
    await ref.read(dailyTaskRepositoryProvider).saveTasks(tasks);
  }
}
