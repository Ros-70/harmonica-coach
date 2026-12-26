import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:harmonica_coach/data/harp/c_key_harp.dart';
import 'package:harmonica_coach/data/harp/harp_config.dart';
import 'package:harmonica_coach/data/models/app_settings.dart';
import 'package:harmonica_coach/features/bend_trainer/bend_session.dart';
import 'package:harmonica_coach/services/pitch/pitch_analyzer.dart';
import 'package:harmonica_coach/services/reed_sound.dart';

HarpNote _note(int hole, Breath breath, [double bend = 0]) => HarpNote(
  cKeyHarp.tones.firstWhere((t) => t.hole == hole && t.breath == breath),
  bend,
);

/// Plays pitches into a session at the real rate, keeping time.
class _Player {
  _Player(this.session);

  final BendSession session;
  double time = 0;

  void play(double? hz, double seconds) =>
      glide((_) => hz ?? 0, seconds, silent: hz == null);

  void glide(
    double Function(double) hz,
    double seconds, {
    bool silent = false,
  }) {
    for (var t = 0.0; t < seconds; t += 1 / pitchFramesPerSecond) {
      time += 1 / pitchFramesPerSecond;
      session.add(
        PitchFrame(timeSeconds: time, frequencyHz: silent ? null : hz(t)),
      );
    }
  }
}

void main() {
  late BendSession session;
  late _Player player;

  // 3 draw, 1 step: plain B4 is 493.88 Hz, the target A4 is 440 Hz.
  setUp(() {
    session = BendSession(harp: cKeyHarp, target: _note(3, Breath.draw, 2));
    player = _Player(session);
  });

  test('sliding in and holding for a second lands the bend once', () {
    player.play(493.88, 0.6);
    expect(session.advice, startsWith('Keep bending'));
    player.glide((t) => 493.88 * math.pow(2, -t * 4 / 12).toDouble(), 0.5);
    player.play(440, 0.6);
    expect(session.advice, 'Right on it. Hold steady.');
    expect(session.timesLanded, 0);

    player.play(440, 1);
    expect(session.advice, 'Landed it!');
    expect(session.timesLanded, 1);
    expect(session.heldSeconds, closeTo(1.6, 0.15));
  });

  test('a brief wobble does not end a hold, but a real break does', () {
    player.play(440, 0.6);
    player.play(null, 0.07);
    player.play(440, 0.6);
    expect(session.timesLanded, 1);

    player.play(null, 0.5);
    player.play(440, 0.4);
    expect(session.heldSeconds, lessThan(0.5));
    player.play(440, 0.8);
    expect(session.timesLanded, 2);
  });

  test('says which way to go when close but off', () {
    player.play(452, 0.5); // about 47 cents short
    expect(session.advice, startsWith('Nearly there'));
    player.play(425, 0.5); // about 60 cents past
    expect(session.advice, startsWith('A bit too far'));
  });

  test('names a wrong hole instead of coaching the bend', () {
    player.play(523.25, 0.5); // 4 blow
    expect(session.advice, 'That sounds like 4 blow. Aim for 3 draw.');
    player.play(587.33, 0.5); // 4 draw
    expect(session.advice, 'That sounds like 4 draw. Aim for 3 draw.');
  });

  test('advice never changes faster than it can be read', () {
    var changes = 0;
    var last = session.advice;
    for (var i = 0; i < 40; i++) {
      player.play(i.isEven ? 440 : 452, 0.1);
      if (session.advice != last) changes++;
      last = session.advice;
    }
    expect(changes, lessThanOrEqualTo(1));
  });

  test('silence goes back to waiting and lights nothing up', () {
    player.play(440, 0.5);
    expect(session.playing, _note(3, Breath.draw, 2));
    player.play(null, 1);
    expect(session.playing, isNull);
    expect(session.advice, startsWith('Play 3 draw'));
  });

  test('the shared pitch lights up whichever breath is being trained', () {
    player.play(392, 0.2);
    expect(session.playing, _note(2, Breath.draw));

    final blow = BendSession(harp: cKeyHarp, target: _note(8, Breath.blow, 1));
    _Player(blow).play(392, 0.2);
    expect(blow.playing, _note(3, Breath.blow));
  });

  group('overblow', () {
    // 6 blow is G5 (783.99); its overblow is Bb5 (932.33).
    setUp(() {
      session = BendSession(
        harp: cKeyHarp,
        target: HarpNote.overbend(_note(6, Breath.blow).tone),
      );
      player = _Player(session);
    });

    test('jumping up and holding lands it', () {
      player.play(783.99, 0.6);
      expect(session.advice, startsWith("That's the plain note"));
      player.play(932.33, 1.4);
      expect(session.advice, 'Landed it!');
      expect(session.timesLanded, 1);
      expect(session.playing!.label, '6 overblow');
    });

    test('says whether the jump landed low or high', () {
      player.play(905, 0.5);
      expect(session.advice, contains('a little low'));
      player.play(960, 0.5);
      expect(session.advice, contains('a little high'));
    });

    test('names the draw note next door', () {
      player.play(880, 0.5);
      expect(session.advice, 'That sounds like 6 draw. Aim for 6 overblow.');
    });
  });

  test('overbends land on their published pitches', () {
    const published = {
      '1 overblow': 311.13,
      '4 overblow': 622.25,
      '5 overblow': 739.99,
      '6 overblow': 932.33,
      '7 overdraw': 1108.73,
      '9 overdraw': 1661.22,
      '10 overdraw': 2217.46,
    };
    expect(cKeyHarp.overbends.map((n) => n.label), published.keys);
    for (final note in cKeyHarp.overbends) {
      expect(
        centsBetween(note.frequencyHz, published[note.label]!),
        closeTo(0, 0.1),
      );
      expect(
        cKeyHarp.nearestNote(
          published[note.label]!,
          preferBreath: Breath.draw,
          includeOverbends: true,
        ),
        note,
      );
    }
  });

  test('every "Hear it" sound would itself land its target', () {
    for (final target in [...cKeyHarp.bends, ...cKeyHarp.overbends]) {
      final session = BendSession(harp: cKeyHarp, target: target);
      final sound = demonstrationWav(target).sublist(44);
      PitchAnalyzer(PitchAlgorithm.hybrid).add(sound).forEach(session.add);
      expect(session.timesLanded, 1, reason: target.label);
    }
  });

  test('every bend is lit up by its published pitch', () {
    const published = {
      '1 draw, ½ step': 277.18,
      '2 draw, ½ step': 369.99,
      '2 draw, 1 step': 349.23,
      '3 draw, ½ step': 466.16,
      '3 draw, 1 step': 440.00,
      '3 draw, 1½ step': 415.30,
      '4 draw, ½ step': 554.37,
      '6 draw, ½ step': 830.61,
      '8 blow, ½ step': 1244.51,
      '9 blow, ½ step': 1479.98,
      '10 blow, ½ step': 1975.53,
      '10 blow, 1 step': 1864.66,
    };
    expect(cKeyHarp.bends.map((n) => n.label), published.keys);
    published.forEach((label, hz) {
      expect(cKeyHarp.nearestNote(hz, preferBreath: Breath.draw).label, label);
    });
  });
}
