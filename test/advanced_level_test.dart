import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harmonica_coach/app/app.dart';
import 'package:harmonica_coach/app/providers.dart';
import 'package:harmonica_coach/data/harp/c_key_harp.dart';
import 'package:harmonica_coach/data/harp/harp_config.dart';
import 'package:harmonica_coach/data/models/app_settings.dart';

import 'support/app_harness.dart';

void main() {
  setUpAll(
    () => openTestHive(settings: AppSettings(level: PlayerLevel.advanced)),
  );
  tearDownAll(closeTestHive);

  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }

  Future<void> open(
    WidgetTester tester,
    String screen, {
    required FakeListeningService mic,
    FakeSoundPlayer? player,
  }) async {
    tester.view.physicalSize = const Size(1080, 2600);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          listeningServiceProvider.overrideWithValue(mic),
          soundPlayerProvider.overrideWithValue(player ?? FakeSoundPlayer()),
        ],
        child: const HarmonicaCoachApp(),
      ),
    );
    await tester.pump();
    await tester.tap(find.text('Train'));
    await tester.pump();
    await tester.tap(find.text(screen).last);
    await settle(tester);
  }

  testWidgets('Hear it plays the target and ignores the phone hearing itself', (
    tester,
  ) async {
    final mic = FakeListeningService();
    final player = FakeSoundPlayer();
    await open(tester, 'Bend trainer', mic: mic, player: player);
    await tester.tap(find.text('Start listening'));
    await tester.pump();

    await tester.tap(find.text('Hear it'));
    await tester.pump();
    expect(player.played, hasLength(1));
    expect(find.textContaining('This is 2 draw, ½ step'), findsOneWidget);

    mic.hear(369.99, seconds: 2); // the phone's own demonstration
    await tester.pump();
    expect(find.text('Landed it!'), findsNothing);
    expect(find.textContaining('landed'), findsNothing);

    await tester.pump(const Duration(seconds: 4));
    mic.hear(369.99, seconds: 2); // now it's the player
    await tester.pump();
    expect(find.text('Landed it!'), findsOneWidget);
    await tester.tap(find.text('Stop listening'));
    await tester.pump();
  });

  testWidgets('overblows can be picked on the harp picture', (tester) async {
    await open(tester, 'Bend trainer', mic: FakeListeningService());
    await tester.tap(find.bySemanticsLabel('6 overblow'));
    await tester.pump();
    expect(find.text('6 overblow'), findsOneWidget);
  });

  testWidgets('Free play names an octave and lights both holes', (
    tester,
  ) async {
    final mic = FakeListeningService();
    await open(tester, 'Free play', mic: mic);
    await tester.tap(find.text('Start listening'));
    await tester.pump();

    mic.hear(261.63);
    mic.hearChord([
      for (final t in cKeyHarp.tones)
        if (t.breath == Breath.blow && (t.hole == 1 || t.hole == 4))
          HarpNote(t),
    ]);
    await tester.pump();
    expect(find.text('Octave 1B 4B'), findsOneWidget);
    expect(find.text('Tongue block, covering holes 2 and 3'), findsOneWidget);
    expect(find.bySemanticsLabel('1 blow, playing'), findsOneWidget);
    expect(find.bySemanticsLabel('4 blow, playing'), findsOneWidget);

    await tester.tap(find.byTooltip('Back'));
    await settle(tester);
    await settle(tester);
    expect(mic.isListening, isFalse);
    expect(tester.takeException(), isNull);
  });
}
