import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:harmonica_coach/data/harp/c_key_harp.dart';
import 'package:harmonica_coach/data/harp/harp_config.dart';

/// A frequency [cents] away from [referenceHz] (inverse of centsBetween).
double _withCentsOffset(double referenceHz, double cents) {
  return referenceHz * math.exp(cents / 1200 * math.ln2);
}

void main() {
  group('centsBetween', () {
    test('is zero for identical frequencies', () {
      expect(centsBetween(440, 440), closeTo(0, 0.0001));
    });

    test('is +1200 cents for one octave up', () {
      expect(centsBetween(880, 440), closeTo(1200, 0.01));
    });

    test('is -100 cents for a semitone down', () {
      final semitoneDown = _withCentsOffset(440, -100);
      expect(centsBetween(semitoneDown, 440), closeTo(-100, 0.01));
    });
  });

  group('cKeyHarp.nearestTone', () {
    test('matches hole 4 blow (C5) exactly at its own frequency', () {
      final result = cKeyHarp.nearestTone(523.2511);
      expect(result.tone.hole, 4);
      expect(result.tone.breath, Breath.blow);
      expect(result.cents, closeTo(0, 0.01));
    });

    test('matches hole 6 draw (A5) when slightly sharp', () {
      final sharp = _withCentsOffset(880.0, 15);
      final result = cKeyHarp.nearestTone(sharp);
      expect(result.tone.hole, 6);
      expect(result.tone.breath, Breath.draw);
      expect(result.cents, closeTo(15, 0.1));
    });

    test('matches hole 1 draw (D4) when slightly flat', () {
      final flat = _withCentsOffset(293.6648, -12);
      final result = cKeyHarp.nearestTone(flat);
      expect(result.tone.hole, 1);
      expect(result.tone.breath, Breath.draw);
      expect(result.cents, closeTo(-12, 0.1));
    });

    test('has exactly 20 tones (10 holes x blow/draw)', () {
      expect(cKeyHarp.tones.length, 20);
    });

    test('bendable holes match the build brief exactly', () {
      bool bendable(int hole, Breath breath) => cKeyHarp.tones
          .firstWhere((t) => t.hole == hole && t.breath == breath)
          .isBendable;

      expect(bendable(1, Breath.draw), isTrue);
      expect(bendable(2, Breath.draw), isTrue);
      expect(bendable(3, Breath.draw), isTrue);
      expect(bendable(4, Breath.draw), isTrue);
      expect(bendable(6, Breath.draw), isTrue);
      expect(bendable(8, Breath.blow), isTrue);
      expect(bendable(9, Breath.blow), isTrue);
      expect(bendable(10, Breath.blow), isTrue);

      // Not bendable: every other hole/breath checked here.
      expect(bendable(5, Breath.draw), isFalse);
      expect(bendable(7, Breath.blow), isFalse);
      expect(bendable(10, Breath.draw), isFalse);
    });
  });
}
