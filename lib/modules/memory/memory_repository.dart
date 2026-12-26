import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'memory_entry.dart';

abstract interface class MemoryRepository {
  Future<List<MemoryEntry>> loadEntries();
  Future<void> saveEntries(List<MemoryEntry> entries);
}

class LocalMemoryRepository implements MemoryRepository {
  static const _key = 'life_ai.memory.entries.v1';

  @override
  Future<List<MemoryEntry>> loadEntries() async {
    final raw = (await SharedPreferences.getInstance()).getString(_key);
    if (raw == null || raw.isEmpty) return const [];
    try {
      return (jsonDecode(raw) as List<dynamic>)
          .map((item) => MemoryEntry.fromJson(
              Map<String, Object?>.from(item as Map<dynamic, dynamic>)))
          .toList();
    } on FormatException {
      return const [];
    } on TypeError {
      return const [];
    }
  }

  @override
  Future<void> saveEntries(List<MemoryEntry> entries) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key,
      jsonEncode(entries.map((entry) => entry.toJson()).toList()),
    );
  }
}
