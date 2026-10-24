import 'package:flutter_test/flutter_test.dart';
import 'package:harmonica_coach/data/harp/c_key_harp.dart';
import 'package:harmonica_coach/services/pitch/practice_engine.dart';

import 'support/synthetic_signal.dart';

const double _sampleRateHz = 44100;
const int _sampleCount = 4096;
const _engine = PracticeEngine(harpConfig: cKeyHarp);

/// The exact frequency a bend of [semitones] below [baseFrequencyHz]
/// produces — mirrors `PracticeEngine.analyzeBend`'s own math, used here
/// only to build a synthetic test signal at that target.
double _bentFrequency(double baseFrequencyHz, double semitones) {
  return withCentsOffset(baseFrequencyHz, -semitones * 100);
}

void main() {
  group(
    'bend-accuracy detection (v1.0): every standard bend target, clean and noisy',
    () {
      // Required by the build brief's v1.0 phase: extend the synthetic
      // tests to cover every standard bend target from Section 3 — every
      // bendable hole/breath, at every one of its standard depths.
      for (final tone in cKeyHarp.tones.where((t) => t.isBendable)) {
        for (final depth in tone.bendStepsSemitones) {
          final targetFrequency = _bentFrequency(tone.frequencyHz, depth);

          test(
            '${tone.label}, bent exactly $depth semitone(s), clean signal reads ~0 cents',
            () {
              final signal = generateHarmonicRichTone(
                frequencyHz: targetFrequency,
                sampleRateHz: _sampleRateHz,
                sampleCount: _sampleCount,
              );
              final reading = _engine.analyzeBend(
                signal,
                _sampleRateHz,
                baseTone: tone,
                bendSemitones: depth,
              );
              expect(
                reading,
                isNotNull,
                reason: 'expected a pitch to be detected for a clean bend tone',
              );
              expect(reading!.cents, closeTo(0, 5));
            },
          );

          test(
            '${tone.label}, bent exactly $depth semitone(s), with background noise reads ~0 cents',
            () {
              final signal = addNoise(
                generateHarmonicRichTone(
                  frequencyHz: targetFrequency,
                  sampleRateHz: _sampleRateHz,
                  sampleCount: _sampleCount,
                ),
                amplitude: 0.03,
                seed: tone.hole * 10 + (depth * 10).round(),
              );
              final reading = _engine.analyzeBend(
                signal,
                _sampleRateHz,
                baseTone: tone,
                bendSemitones: depth,
              );
              expect(reading, isNotNull);
              expect(reading!.cents, closeTo(0, 12));
            },
          );
        }
      }
    },
  );

  group('bend direction sanity checks', () {
    final tone = cKeyHarp.tones.firstWhere(
      (t) => t.hole == 3 && t.breath.name == 'draw',
    );

    test('playing the unbent note reads as "not bent enough" (positive cents)', () {
      // Hole 3 draw's full bend targets are 0.5/1.0/1.5 semitones down;
      // playing the plain, unbent note against a 1.0-semitone bend
      // target should read sharp of that target by ~100 cents.
      final signal = generateHarmonicRichTone(
        frequencyHz: tone.frequencyHz,
        sampleRateHz: _sampleRateHz,
        sampleCount: _sampleCount,
      );
      final reading = _engine.analyzeBend(
        signal,
        _sampleRateHz,
        baseTone: tone,
        bendSemitones: 1.0,
      );
      expect(reading, isNotNull);
      expect(reading!.cents, closeTo(100, 5));
      expect(reading.plainFeedback, isNot(contains('Right on target')));
    });

    test('bending past the target reads as negative cents', () {
      // Bend a full extra semitone past the 1.0-semitone target.
      final signal = generateHarmonicRichTone(
        frequencyHz: _bentFrequency(tone.frequencyHz, 2.0),
        sampleRateHz: _sampleRateHz,
        sampleCount: _sampleCount,
      );
      final reading = _engine.analyzeBend(
        signal,
        _sampleRateHz,
        baseTone: tone,
        bendSemitones: 1.0,
      );
      expect(reading, isNotNull);
      expect(reading!.cents, closeTo(-100, 5));
    });

    test('exactly on the bend target gives encouraging feedback', () {
      final signal = generateHarmonicRichTone(
        frequencyHz: _bentFrequency(tone.frequencyHz, 1.0),
        sampleRateHz: _sampleRateHz,
        sampleCount: _sampleCount,
      );
      final reading = _engine.analyzeBend(
        signal,
        _sampleRateHz,
        baseTone: tone,
        bendSemitones: 1.0,
      );
      expect(reading, isNotNull);
      expect(reading!.plainFeedback, contains('Right on target'));
    });
  });
}
