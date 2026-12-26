// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:life_ai/app.dart';
import 'package:life_ai/core/navigation/app_router.dart';
import 'package:life_ai/modules/daily/daily_task.dart';
import 'package:life_ai/modules/daily/daily_task_repository.dart';
import 'package:life_ai/modules/daily/daily_tasks_provider.dart';
import 'package:life_ai/modules/education/education_entry.dart';
import 'package:life_ai/modules/education/education_provider.dart';
import 'package:life_ai/modules/education/education_repository.dart';
import 'package:life_ai/modules/voice/voice_service.dart';
import 'package:life_ai/modules/smart_home/smart_device.dart';
import 'package:life_ai/modules/smart_home/smart_home_repository.dart';
import 'package:life_ai/modules/smart_home/smart_home_service.dart';
import 'package:life_ai/modules/memory/memory_entry.dart';
import 'package:life_ai/modules/memory/memory_provider.dart';
import 'package:life_ai/modules/memory/memory_repository.dart';
import 'package:life_ai/modules/settings/app_settings.dart';
import 'package:life_ai/modules/settings/settings_repository.dart';
import 'package:life_ai/modules/settings/settings_provider.dart';

void main() {
  testWidgets('dashboard opens with the main sections', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: LifeAiApp()));
    await tester.pumpAndSettle();

    expect(find.text('Genel Bakış'), findsOneWidget);
    expect(find.text('Bugünkü görevler'), findsOneWidget);
    expect(find.text('LIFE AI’a sor'), findsOneWidget);
  });

  testWidgets('assistant sends a message and shows a demo response',
      (tester) async {
    await tester.pumpWidget(const ProviderScope(child: LifeAiApp()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('AI Asistan'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Selam');
    await tester.tap(find.byKey(const ValueKey('assistant-send')));
    await tester.pumpAndSettle();

    expect(find.text('Selam'), findsNWidgets(2));
    expect(
        find.textContaining('Ben LIFE AI demo asistanıyım.'), findsOneWidget);
  });

  testWidgets('daily assistant adds and completes a task', (tester) async {
    final repository = _MemoryDailyTaskRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [dailyTaskRepositoryProvider.overrideWithValue(repository)],
        child: const LifeAiApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Günlük'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('daily-add-task')));
    await tester.pumpAndSettle();
    await tester.enterText(
        find.byKey(const ValueKey('daily-task-title')), 'Kitap oku');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('daily-save-task')));
    await tester.pumpAndSettle();

    expect(find.text('Kitap oku'), findsOneWidget);
    expect(repository.tasks, hasLength(1));

    await tester.tap(find.byType(Checkbox).last);
    await tester.pumpAndSettle();
    expect(repository.tasks.single.isCompleted, isTrue);
  });

  testWidgets('education assistant adds and completes homework',
      (tester) async {
    final repository = _MemoryEducationRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [educationRepositoryProvider.overrideWithValue(repository)],
        child: const LifeAiApp(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text('Eğitim'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ödev'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('education-add')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), 'Fen');
    await tester.enterText(find.byType(TextField).at(1), 'Deney raporu');
    await tester.ensureVisible(find.byKey(const ValueKey('education-save')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('education-save')));
    await tester.pumpAndSettle();

    expect(find.text('Deney raporu'), findsOneWidget);
    expect(repository.entries.single.subject, 'Fen');
    await tester.tap(find.byType(Checkbox).last);
    await tester.pumpAndSettle();
    expect(repository.entries.single.isCompleted, isTrue);
  });

  testWidgets('voice assistant accepts text and returns a demo answer',
      (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          voiceServiceProvider.overrideWithValue(_FakeVoiceService())
        ],
        child: const LifeAiApp(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text('Sesli'));
    await tester.pumpAndSettle();

    await tester.enterText(
        find.byKey(const ValueKey('voice-transcript')), 'Merhaba');
    await tester.pump();
    await tester.ensureVisible(find.byKey(const ValueKey('voice-ask')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('voice-ask')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(
        find.textContaining('Ben LIFE AI demo asistanıyım.'), findsOneWidget);
    expect(find.byKey(const ValueKey('voice-speak')), findsOneWidget);
  });

  testWidgets('iPhone Safari voice button focuses keyboard dictation field',
      (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          voiceServiceProvider.overrideWithValue(_FakeVoiceService()),
          isIosSafariWebProvider.overrideWithValue(true),
        ],
        child: const LifeAiApp(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text('Sesli'));
    await tester.pumpAndSettle();

    expect(find.textContaining('iPhone Safari'), findsOneWidget);
    expect(find.text('Klavyeden konuş'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('voice-microphone')));
    await tester.pump();

    expect(
      tester
          .widget<TextField>(find.byKey(const ValueKey('voice-transcript')))
          .focusNode!
          .hasFocus,
      isTrue,
    );
  });

  testWidgets('smart home demo switch stores local device state',
      (tester) async {
    final repository = _MemorySmartHomeRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          smartHomeRepositoryProvider.overrideWithValue(repository),
        ],
        child: const LifeAiApp(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    appRouter.go('/smart-home');
    await tester.pumpAndSettle();

    expect(find.text('Bağlantı kurulmadı'), findsOneWidget);
    expect(find.textContaining('Demo anahtarları sadece'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('smart-device-living-light')));
    await tester.pumpAndSettle();

    expect(
        repository.devices
            .firstWhere((device) => device.id == 'living-light')
            .isOn,
        isFalse);
  });

  testWidgets('memory assistant saves and searches a note', (tester) async {
    final repository = _MemoryNotesRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [memoryRepositoryProvider.overrideWithValue(repository)],
        child: const LifeAiApp(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    appRouter.go('/memory');
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('memory-add')));
    await tester.pumpAndSettle();
    await tester.enterText(
        find.byKey(const ValueKey('memory-title')), 'Bahçe fikri');
    await tester.enterText(find.byKey(const ValueKey('memory-content')),
        'Fesleğen ve nane yetiştir');
    await tester.ensureVisible(find.byKey(const ValueKey('memory-save')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('memory-save')));
    await tester.pumpAndSettle();

    expect(repository.entries, hasLength(1));
    expect(find.text('Bahçe fikri'), findsOneWidget);
    await tester.enterText(
        find.byKey(const ValueKey('memory-search')), 'fesleğen');
    await tester.pump();

    expect(find.text('Bahçe fikri'), findsOneWidget);
  });

  testWidgets('settings saves response style and updates home greeting',
      (tester) async {
    final settingsRepository = _MemorySettingsRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          settingsRepositoryProvider.overrideWithValue(settingsRepository),
          memoryRepositoryProvider.overrideWithValue(_MemoryNotesRepository()),
        ],
        child: const LifeAiApp(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    appRouter.go('/settings');
    await tester.pumpAndSettle();

    await tester.tap(find.text('Kısa'));
    await tester.pumpAndSettle();
    expect(
        settingsRepository.settings.aiResponseStyle, AiResponseStyle.concise);

    await tester.tap(find.text('Adını ekle'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Deniz');
    await tester.tap(find.text('Kaydet').last);
    await tester.pumpAndSettle();
    expect(settingsRepository.settings.profileName, 'Deniz');

    appRouter.go('/home');
    await tester.pumpAndSettle();
    expect(find.text('Merhaba, Deniz!\nGünün güzel geçsin.'), findsOneWidget);
  });
}

class _MemoryDailyTaskRepository implements DailyTaskRepository {
  List<DailyTask> tasks = [];

  @override
  Future<List<DailyTask>> loadTasks() async => List.of(tasks);

  @override
  Future<void> saveTasks(List<DailyTask> value) async {
    tasks = List.of(value);
  }
}

class _MemoryEducationRepository implements EducationRepository {
  List<EducationEntry> entries = [];

  @override
  Future<List<EducationEntry>> load() async => List.of(entries);

  @override
  Future<void> save(List<EducationEntry> value) async {
    entries = List.of(value);
  }
}

class _FakeVoiceService implements VoiceService {
  @override
  Future<bool> initialize(
          {required void Function(String status) onStatus}) async =>
      true;

  @override
  Future<void> listen(
      {required void Function(String text, bool isFinal) onResult}) async {}

  @override
  Future<void> stopListening() async {}

  @override
  Future<void> speak(String text) async {}

  @override
  Future<void> stopSpeaking() async {}
}

class _MemorySmartHomeRepository implements SmartHomeRepository {
  List<SmartDevice> devices = List.of(demoSmartDevices);

  @override
  Future<List<SmartDevice>> loadDevices() async => List.of(devices);

  @override
  Future<void> saveDevices(List<SmartDevice> value) async {
    devices = List.of(value);
  }
}

class _MemoryNotesRepository implements MemoryRepository {
  List<MemoryEntry> entries = [];

  @override
  Future<List<MemoryEntry>> loadEntries() async => List.of(entries);

  @override
  Future<void> saveEntries(List<MemoryEntry> value) async {
    entries = List.of(value);
  }
}

class _MemorySettingsRepository implements SettingsRepository {
  AppSettings settings = const AppSettings();

  @override
  Future<AppSettings> load() async => settings;

  @override
  Future<void> save(AppSettings value) async {
    settings = value;
  }
}
