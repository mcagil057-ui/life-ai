import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'education_entry.dart';

abstract interface class EducationRepository {
  Future<List<EducationEntry>> load();
  Future<void> save(List<EducationEntry> entries);
}

class LocalEducationRepository implements EducationRepository {
  static const _key = 'life_ai.education.v1';

  @override
  Future<List<EducationEntry>> load() async {
    final raw = (await SharedPreferences.getInstance()).getString(_key);
    if (raw == null || raw.isEmpty) return const [];
    try {
      return (jsonDecode(raw) as List<dynamic>)
          .map((item) =>
              EducationEntry.fromJson(Map<String, Object?>.from(item as Map)))
          .toList();
    } on FormatException {
      return const [];
    } on TypeError {
      return const [];
    }
  }

  @override
  Future<void> save(List<EducationEntry> entries) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        _key, jsonEncode(entries.map((item) => item.toJson()).toList()));
  }
}
