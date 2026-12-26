import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'memory_entry.dart';
import 'memory_repository.dart';

final memoryRepositoryProvider =
    Provider<MemoryRepository>((ref) => LocalMemoryRepository());

final memoryEntriesProvider =
    AsyncNotifierProvider<MemoryEntriesNotifier, List<MemoryEntry>>(
  MemoryEntriesNotifier.new,
);

class MemoryEntriesNotifier extends AsyncNotifier<List<MemoryEntry>> {
  @override
  FutureOr<List<MemoryEntry>> build() =>
      ref.watch(memoryRepositoryProvider).loadEntries();

  Future<void> upsert(MemoryEntry entry) async {
    final current = state.asData?.value ?? const <MemoryEntry>[];
    final index = current.indexWhere((item) => item.id == entry.id);
    final next = [...current];
    if (index < 0) {
      next.insert(0, entry);
    } else {
      next[index] = entry;
    }
    await _save(next);
  }

  Future<void> delete(String id) async {
    final current = state.asData?.value ?? const <MemoryEntry>[];
    await _save(current.where((item) => item.id != id).toList());
  }

  Future<void> clearAll() => _save(const <MemoryEntry>[]);

  Future<void> _save(List<MemoryEntry> entries) async {
    state = AsyncData(entries);
    await ref.read(memoryRepositoryProvider).saveEntries(entries);
  }
}
