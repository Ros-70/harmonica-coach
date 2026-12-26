import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harmonica_coach/app/app.dart';
import 'package:harmonica_coach/app/providers.dart';
import 'package:harmonica_coach/data/models/app_settings.dart';
import 'package:harmonica_coach/features/test_mode/test_mode_screen.dart';

import 'support/app_harness.dart';

void main() {
  setUpAll(
    () => openTestHive(settings: AppSettings(level: PlayerLevel.intermediate)),
  );
  tearDownAll(closeTestHive);

  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }

  Future<void> openTrainer(
    WidgetTester tester,
    FakeListeningService mic,
  ) async {
    // A tall screen, so the harp picture is in view.
    tester.view.physicalSize = const Size(1080, 2600);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [listeningServiceProvider.overrideWithValue(mic)],
        child: const HarmonicaCoachApp(),
      ),
    );
    await tester.pump();
    await tester.tap(find.text('Train'));
    await tester.pump();
    await tester.tap(find.text('Bend trainer').last);
    await settle(tester);
  }

  testWidgets('playing a bend coaches, times and lands it', (tester) async {
    final mic = FakeListeningService();
    await openTrainer(tester, mic);
    expect(find.text('2 draw, ½ step'), findsOneWidget);
    expect(
      find.bySemanticsLabel('6 overblow'),
      findsNothing,
      reason: 'overbends are for the Advanced level',
    );

    await tester.tap(find.bySemanticsLabel('3 draw, 1 step'));
    await tester.pump();
    expect(find.text('3 draw, 1 step'), findsOneWidget);

    await tester.tap(find.text('Start listening'));
    await tester.pump();
    mic.hear(493.88);
    await tester.pump();
    expect(find.textContaining('Keep bending'), findsOneWidget);
    expect(find.bySemanticsLabel('3 draw, playing'), findsOneWidget);

    mic.hear(440, seconds: 1.4);
    await tester.pump();
    expect(find.text('Landed it!'), findsOneWidget);
    expect(find.text('landed 1×'), findsOneWidget);

    await tester.tap(find.text('Stop listening'));
    await tester.pump();
    expect(mic.isListening, isFalse);
    expect(find.text('Start listening'), findsOneWidget);
  });

  testWidgets('leaving the trainer switches the microphone off', (
    tester,
  ) async {
    final mic = FakeListeningService();
    await openTrainer(tester, mic);
    await tester.tap(find.text('Start listening'));
    await tester.pump();
    expect(mic.isListening, isTrue);

    await tester.tap(find.byTooltip('Back'));
    await settle(tester);
    await settle(tester);
    expect(mic.isListening, isFalse);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a refused microphone is explained', (tester) async {
    await openTrainer(tester, FakeListeningService(permission: false));
    await tester.tap(find.text('Start listening'));
    await tester.pump();
    expect(find.textContaining('needs permission'), findsOneWidget);
    expect(find.text('Start listening'), findsOneWidget);
  });

  testWidgets('leaving a test part-way switches the microphone off', (
    tester,
  ) async {
    final mic = FakeListeningService();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [listeningServiceProvider.overrideWithValue(mic)],
        child: const MaterialApp(home: TestModeScreen(nodeId: 'bending')),
      ),
    );
    await tester.tap(find.text('Start test'));
    await tester.pump();
    expect(mic.isListening, isTrue);

    await tester.pumpWidget(const SizedBox());
    expect(mic.isListening, isFalse);
    expect(tester.takeException(), isNull);
  });
}
