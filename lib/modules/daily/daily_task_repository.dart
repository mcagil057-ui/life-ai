import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'daily_task.dart';

abstract interface class DailyTaskRepository {
  Future<List<DailyTask>> loadTasks();
  Future<void> saveTasks(List<DailyTask> tasks);
}

class SharedPreferencesDailyTaskRepository implements DailyTaskRepository {
  static const _storageKey = 'life_ai.daily_tasks.v1';

  @override
  Future<List<DailyTask>> loadTasks() async {
    final preferences = await SharedPreferences.getInstance();
    final stored = preferences.getString(_storageKey);
    if (stored == null || stored.isEmpty) return const [];

    try {
      final decoded = jsonDecode(stored) as List<dynamic>;
      return decoded
          .map((item) => DailyTask.fromJson(
              Map<String, Object?>.from(item as Map<dynamic, dynamic>)))
          .toList();
    } on FormatException {
      return const [];
    } on TypeError {
      return const [];
    }
  }

  @override
  Future<void> saveTasks(List<DailyTask> tasks) async {
    final preferences = await SharedPreferences.getInstance();
    final encoded = jsonEncode(tasks.map((task) => task.toJson()).toList());
    await preferences.setString(_storageKey, encoded);
  }
}
