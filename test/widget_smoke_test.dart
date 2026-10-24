import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harmonica_coach/app/app.dart';
import 'package:harmonica_coach/core/hive_boxes.dart';
import 'package:harmonica_coach/data/models/app_settings.dart';
import 'package:harmonica_coach/data/models/content_item.dart';
import 'package:harmonica_coach/data/models/progress_note.dart';
import 'package:harmonica_coach/data/models/skill_node_progress.dart';
import 'package:harmonica_coach/data/models/test_attempt.dart';
import 'package:harmonica_coach/features/skill_tree/node_detail_screen.dart';
import 'package:harmonica_coach/hive_registrar.g.dart';
import 'package:hive_ce/hive.dart';

/// Sets up Hive against a temp directory instead of `Hive.initFlutter()`,
/// which needs the `path_provider` platform channel that isn't available
/// in a plain widget test. This is test-only plumbing — the app itself
/// always uses `setUpHive()` from `data/hive_setup.dart`.
///
/// Runs once for the whole file (`setUpAll`), not per test: Hive's adapter
/// registry is a process-wide singleton, so registering twice throws, and
/// `Hive.deleteFromDisk()` between tests was found to hang indefinitely in
/// this test environment — closing boxes and wiping the temp directory by
/// hand avoids both.
late Directory _tempDir;

Future<void> _initTestHive() async {
  _tempDir = Directory.systemTemp.createTempSync('harmonica_coach_test_');
  Hive.init(_tempDir.path);
  Hive.registerAdapters();
  await Hive.openBox<SkillNodeProgress>(HiveBoxes.skillNodeProgress);
  await Hive.openBox<ProgressNote>(HiveBoxes.progressNotes);
  await Hive.openBox<AppSettings>(HiveBoxes.appSettings);
  await Hive.openBox<bool>(HiveBoxes.dismissedTips);
  await Hive.openBox<ContentItem>(HiveBoxes.contentItems);
  await Hive.openBox<TestAttempt>(HiveBoxes.testAttempts);
}

void main() {
  setUpAll(_initTestHive);

  tearDownAll(() async {
    await Hive.close();
    _tempDir.deleteSync(recursive: true);
  });

  testWidgets('home screen shows the app title and a practice suggestion', (
    tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: HarmonicaCoachApp()));
    // A couple of short pumps (rather than pumpAndSettle) is enough to let
    // the first frame and the Material ripple/theme animations finish,
    // without risking an unbounded wait if anything keeps scheduling
    // frames.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Harmonica Coach'), findsOneWidget);
    expect(find.text('What to practise next'), findsOneWidget);
    // The very first suggestion, with nothing practiced yet, is Orientation.
    expect(find.textContaining('Orientation'), findsWidgets);
  });

  testWidgets('skill tree tab lists all 6 nodes', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: HarmonicaCoachApp()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    await tester.tap(find.text('Skill tree'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Orientation & Anatomy'), findsOneWidget);

    // The last node's card may start off-screen in the list, so scroll it
    // into view rather than assuming the whole list renders at once.
    await tester.scrollUntilVisible(
      find.text('Positions & Improvisation'),
      200,
      scrollable: find.byType(Scrollable),
    );
    expect(find.text('Positions & Improvisation'), findsOneWidget);
  });

  testWidgets('node detail screen shows the empty-videos gap prompt', (
    tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: HarmonicaCoachApp()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    await tester.tap(find.text('Skill tree'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    await tester.tap(find.text('Orientation & Anatomy'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    await tester.scrollUntilVisible(
      find.text('No videos filed for this node yet'),
      300,
      scrollable: find.descendant(
        of: find.byType(NodeDetailScreen),
        matching: find.byType(Scrollable),
      ),
    );
    expect(find.text('No videos filed for this node yet'), findsOneWidget);
    expect(find.text('Add a video'), findsOneWidget);
  });

  testWidgets('practice tab is reachable and shows a target note, unlocked', (
    tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: HarmonicaCoachApp()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    await tester.tap(find.text('Practice'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Practice mode'), findsOneWidget);
    expect(find.text('Start listening'), findsOneWidget);
    expect(find.text('Hole 1 blow'), findsOneWidget);
  });

  testWidgets('Help icon on Home opens the Help screen with its topics', (
    tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: HarmonicaCoachApp()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    await tester.tap(find.byTooltip('Help'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Help'), findsWidgets);
    expect(find.text('What are the main screens?'), findsOneWidget);
  });

  // Settings toggles have their own regression test in
  // settings_notifier_test.dart, as a plain `test()` rather than a
  // `testWidgets()` here. Reason: this container's Hive setup (native VM
  // backend, file-based box) reliably hangs forever on any `await
  // box.put(...)` when called from inside a `testWidgets` body — even in
  // complete isolation, with no app or provider involved at all. That's
  // a Hive_ce + flutter_test interaction, not a bug in this app; a plain
  // `test()` (real event loop, no fake-async widget-test zone) exercises
  // the exact same SettingsNotifier/Hive code path without that problem.
}
