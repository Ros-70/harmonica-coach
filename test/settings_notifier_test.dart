import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harmonica_coach/app/providers.dart';
import 'package:harmonica_coach/core/hive_boxes.dart';
import 'package:harmonica_coach/data/models/app_settings.dart';
import 'package:harmonica_coach/data/models/content_item.dart';
import 'package:harmonica_coach/data/models/progress_note.dart';
import 'package:harmonica_coach/data/models/skill_node_progress.dart';
import 'package:harmonica_coach/hive_registrar.g.dart';
import 'package:hive_ce/hive.dart';

/// Regression test for a real bug (reported by the owner on a real
/// Android 16 phone: "the settings screen opens but none of the toggle
/// buttons work"). Root cause: `SettingsNotifier` used to mutate the
/// current `AppSettings` object in place and reassign it to itself
/// (`state = state`) to "notify listeners" — but Riverpod only notifies
/// watchers when the state *reference* actually changes, so that was a
/// silent no-op. Fixed by having every setter build a fresh `AppSettings`
/// via `copyWith` instead.
///
/// This is a plain `test()`, not `testWidgets()`, deliberately: see the
/// note in widget_smoke_test.dart for why — Hive's native-VM box writes
/// hang forever inside a `testWidgets` body in this environment, for
/// reasons unrelated to this app's code. A plain test exercises the
/// exact same Notifier/Hive code the UI calls, without that problem.
void main() {
  late Directory tempDir;
  var adaptersRegistered = false;

  setUp(() async {
    tempDir = Directory.systemTemp.createTempSync('settings_notifier_test_');
    Hive.init(tempDir.path);
    // Hive's adapter registry is a process-wide singleton: registering
    // twice throws, so only do it once across all tests in this file.
    if (!adaptersRegistered) {
      Hive.registerAdapters();
      adaptersRegistered = true;
    }
    await Hive.openBox<SkillNodeProgress>(HiveBoxes.skillNodeProgress);
    await Hive.openBox<ProgressNote>(HiveBoxes.progressNotes);
    await Hive.openBox<AppSettings>(HiveBoxes.appSettings);
    await Hive.openBox<bool>(HiveBoxes.dismissedTips);
    await Hive.openBox<ContentItem>(HiveBoxes.contentItems);
  });

  tearDown(() async {
    await Hive.close();
    tempDir.deleteSync(recursive: true);
  });

  test(
    'setShowTechnicalFeedback actually updates the provider state',
    () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      expect(container.read(settingsProvider).showTechnicalFeedback, isFalse);

      container.read(settingsProvider.notifier).setShowTechnicalFeedback(true);
      await Future<void>.delayed(const Duration(milliseconds: 100));

      expect(container.read(settingsProvider).showTechnicalFeedback, isTrue);
    },
  );

  test('setThemeMode actually updates the provider state', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    expect(container.read(settingsProvider).themeMode, AppThemeMode.system);

    container.read(settingsProvider.notifier).setThemeMode(AppThemeMode.dark);
    await Future<void>.delayed(const Duration(milliseconds: 100));

    expect(container.read(settingsProvider).themeMode, AppThemeMode.dark);
  });

  test(
    'setRemindersEnabled and setReminderTime both persist and update state',
    () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      container.read(settingsProvider.notifier).setRemindersEnabled(true);
      await Future<void>.delayed(const Duration(milliseconds: 100));
      expect(container.read(settingsProvider).remindersEnabled, isTrue);

      container.read(settingsProvider.notifier).setReminderTime(7, 45);
      await Future<void>.delayed(const Duration(milliseconds: 100));
      final settings = container.read(settingsProvider);
      expect(settings.reminderHour, 7);
      expect(settings.reminderMinute, 45);
    },
  );

  test('level and listening method are saved and read back', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    expect(container.read(settingsProvider).level, PlayerLevel.beginner);

    container.read(settingsProvider.notifier).setLevel(PlayerLevel.advanced);
    container
        .read(settingsProvider.notifier)
        .setPitchAlgorithm(PitchAlgorithm.mpm);
    await Future<void>.delayed(const Duration(milliseconds: 100));
    await Hive.box<AppSettings>(HiveBoxes.appSettings).close();
    final reopened = await Hive.openBox<AppSettings>(HiveBoxes.appSettings);

    final saved = reopened.get(appSettingsKey)!;
    expect(saved.pitchAlgorithm, PitchAlgorithm.mpm);
    expect(saved.level, PlayerLevel.advanced);
  });

  test(
    'each setter produces a new AppSettings instance, never the same reference',
    () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final before = container.read(settingsProvider);
      container.read(settingsProvider.notifier).setShowTechnicalFeedback(true);
      await Future<void>.delayed(const Duration(milliseconds: 100));
      final after = container.read(settingsProvider);

      expect(
        identical(before, after),
        isFalse,
        reason: 'Riverpod only notifies watchers when the reference changes',
      );
    },
  );
}
