import 'package:flutter_test/flutter_test.dart';
import 'package:harmonica_coach/data/content/node_test_notes.dart';
import 'package:harmonica_coach/data/harp/c_key_harp.dart';
import 'package:harmonica_coach/data/harp/harp_config.dart';
import 'package:harmonica_coach/data/models/test_attempt.dart';
import 'package:harmonica_coach/services/pitch/test_scoring.dart';

HoleTone _tone(int hole, Breath breath) =>
    cKeyHarp.tones.firstWhere((t) => t.hole == hole && t.breath == breath);

void main() {
  group('scoreTarget (test mode pass/fail logic)', () {
    test('no readings at all: not heard, not correct', () {
      final target = TestTarget(tone: _tone(4, Breath.blow));
      final result = scoreTarget(target, centsSamples: [], holeMatches: []);

      expect(result.heard, isFalse);
      expect(result.correct, isFalse);
      expect(result.cents, 0);
    });

    test('plain note: in tune and matching hole counts as correct', () {
      final target = TestTarget(tone: _tone(4, Breath.blow));
      final result = scoreTarget(
        target,
        centsSamples: [2, -3, 1],
        holeMatches: [true, true, true],
      );

      expect(result.heard, isTrue);
      expect(result.correct, isTrue);
    });

    test('plain note: matching hole but too far off pitch is not correct', () {
      final target = TestTarget(tone: _tone(4, Breath.blow));
      final result = scoreTarget(
        target,
        centsSamples: [40, 45, 42],
        holeMatches: [true, true, true],
      );

      expect(result.heard, isTrue);
      expect(result.correct, isFalse);
    });

    test('plain note: in tune but mostly the wrong hole is not correct', () {
      final target = TestTarget(tone: _tone(4, Breath.blow));
      final result = scoreTarget(
        target,
        centsSamples: [1, -1, 0],
        holeMatches: [false, false, true],
      );

      expect(result.heard, isTrue);
      expect(result.correct, isFalse);
    });

    test(
      'bend target: sliding in from the unbent note, then holding, is correct',
      () {
        final target = TestTarget(
          tone: _tone(3, Breath.draw),
          bendSemitones: 3,
        );
        final result = scoreTarget(
          target,
          centsSamples: [
            ...List.filled(40, 300.0),
            for (var c = 290.0; c > 20; c -= 15) c,
            ...List.filled(12, 5.0),
            1200, // one stray reading
            ...List.filled(12, -5.0),
            60,
            200,
          ],
        );

        expect(result.heard, isTrue);
        expect(result.correct, isTrue);
        expect(result.cents.abs(), lessThan(10));
        expect(result.bendSemitones, 3);
      },
    );

    test(
      'bend target: touching the pitch without holding it is not correct',
      () {
        final target = TestTarget(
          tone: _tone(3, Breath.draw),
          bendSemitones: 2,
        );
        final result = scoreTarget(
          target,
          centsSamples: [
            ...List.filled(30, 200.0),
            ...List.filled(8, 0.0),
            ...List.filled(30, 200.0),
          ],
        );

        expect(result.correct, isFalse);
      },
    );

    test('bend target: too few readings to judge a hold is not correct', () {
      final target = TestTarget(tone: _tone(3, Breath.draw), bendSemitones: 1);
      final result = scoreTarget(target, centsSamples: [0, 0]);

      expect(result.heard, isTrue);
      expect(result.correct, isFalse);
    });

    test('bend target: far from target cents is not correct', () {
      final target = TestTarget(
        tone: _tone(3, Breath.draw),
        bendSemitones: 1.0,
      );
      final result = scoreTarget(target, centsSamples: List.filled(60, 95.0));

      expect(result.correct, isFalse);
    });
  });

  group('TestAttempt scoring', () {
    test('a perfect attempt scores 100', () {
      final attempt = TestAttempt(
        id: 'a',
        nodeId: 'clean-single-notes',
        timestamp: DateTime.now(),
        results: [
          for (var i = 0; i < 5; i++)
            TestNoteResult(
              hole: 4,
              breath: 'blow',
              bendSemitones: 0,
              heard: true,
              cents: 0,
              correct: true,
            ),
        ],
      );

      expect(attempt.accuracy, 1.0);
      expect(attempt.steadiness, 1.0);
      expect(attempt.scorePercent, 100);
    });

    test('a missed note hurts accuracy but not steadiness of the rest', () {
      final attempt = TestAttempt(
        id: 'b',
        nodeId: 'clean-single-notes',
        timestamp: DateTime.now(),
        results: [
          TestNoteResult(
            hole: 4,
            breath: 'blow',
            bendSemitones: 0,
            heard: true,
            cents: 0,
            correct: true,
          ),
          TestNoteResult(
            hole: 5,
            breath: 'blow',
            bendSemitones: 0,
            heard: false,
            cents: 0,
            correct: false,
          ),
        ],
      );

      expect(attempt.accuracy, 0.5);
      // Only the heard note counts toward steadiness, and it was dead on.
      expect(attempt.steadiness, 1.0);
      expect(attempt.scorePercent, greaterThan(50));
    });

    test('empty results score zero rather than throwing', () {
      final attempt = TestAttempt(
        id: 'c',
        nodeId: 'clean-single-notes',
        timestamp: DateTime.now(),
        results: [],
      );

      expect(attempt.accuracy, 0);
      expect(attempt.steadiness, 0);
      expect(attempt.scorePercent, 0);
    });
  });
}
