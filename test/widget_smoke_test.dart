import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harmonica_coach/app/app.dart';
import 'package:harmonica_coach/features/skill_tree/node_detail_screen.dart';

import 'support/app_harness.dart';

/// Walks through the app as a new, Beginner player sees it.
void main() {
  setUpAll(openTestHive);
  tearDownAll(closeTestHive);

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

  testWidgets('Lessons lists all 6 topics', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: HarmonicaCoachApp()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    await tester.tap(find.text('Lessons'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Orientation & Anatomy'), findsOneWidget);

    // The last node's card may start off-screen in the list, so scroll it
    // into view rather than assuming the whole list renders at once.
    await tester.scrollUntilVisible(
      find.text('Positions & Improvisation'),
      200,
      scrollable: find
          .descendant(
            of: find.byType(ListView),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(find.text('Positions & Improvisation'), findsOneWidget);
  });

  testWidgets('node detail screen shows the empty-videos gap prompt', (
    tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: HarmonicaCoachApp()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    await tester.tap(find.text('Lessons'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    await tester.tap(find.text('Orientation & Anatomy'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    await tester.scrollUntilVisible(
      find.text('No videos saved for this topic yet'),
      300,
      scrollable: find.descendant(
        of: find.byType(NodeDetailScreen),
        matching: find.byType(Scrollable),
      ),
    );
    expect(find.text('No videos saved for this topic yet'), findsOneWidget);
    expect(find.text('Add a video'), findsOneWidget);
  });

  testWidgets('Train opens Practice mode directly for a beginner', (
    tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: HarmonicaCoachApp()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    await tester.tap(find.text('Train'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Practice mode'), findsOneWidget);
    expect(find.text('Start listening'), findsOneWidget);
    expect(find.text('Hole 1 blow'), findsOneWidget);
  });

  testWidgets('More leads to Help and its topics', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: HarmonicaCoachApp()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    await tester.tap(find.text('More'));
    await tester.pump();
    await tester.tap(find.text('Help'));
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
