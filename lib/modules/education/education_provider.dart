import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'education_entry.dart';
import 'education_repository.dart';

final educationRepositoryProvider =
    Provider<EducationRepository>((ref) => LocalEducationRepository());

final educationEntriesProvider =
    AsyncNotifierProvider<EducationNotifier, List<EducationEntry>>(
        EducationNotifier.new);

class EducationNotifier extends AsyncNotifier<List<EducationEntry>> {
  @override
  FutureOr<List<EducationEntry>> build() =>
      ref.watch(educationRepositoryProvider).load();

  Future<void> upsert(EducationEntry entry) async {
    final current = state.asData?.value ?? const <EducationEntry>[];
    final index = current.indexWhere((item) => item.id == entry.id);
    final next = [...current];
    if (index < 0) {
      next.add(entry);
    } else {
      next[index] = entry;
    }
    await _save(next);
  }

  Future<void> delete(String id) async {
    final current = state.asData?.value ?? const <EducationEntry>[];
    await _save(current.where((item) => item.id != id).toList());
  }

  Future<void> setCompleted(String id, bool value) async {
    final current = state.asData?.value ?? const <EducationEntry>[];
    await _save([
      for (final item in current)
        if (item.id == id) item.copyWith(isCompleted: value) else item
    ]);
  }

  Future<void> _save(List<EducationEntry> entries) async {
    state = AsyncData(entries);
    await ref.read(educationRepositoryProvider).save(entries);
  }
}
