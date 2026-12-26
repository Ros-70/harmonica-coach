import 'package:flutter_test/flutter_test.dart';
import 'package:harmonica_coach/data/harp/c_key_harp.dart';
import 'package:harmonica_coach/data/harp/harp_config.dart';
import 'package:harmonica_coach/services/pitch/practice_engine.dart';
import 'package:harmonica_coach/services/pitch/yin_pitch_detector.dart';

import 'support/synthetic_signal.dart';

const double _sampleRateHz = 44100;
const int _sampleCount = 4096;
const _engine = PracticeEngine(harpConfig: cKeyHarp);

/// The real note each bend must reach, as published equal-tempered
/// frequencies (A4 = 440). Written out by hand on purpose: v1.0 shipped
/// with every target at half depth because these tests derived their
/// expected pitch from the same wrong numbers as the app.
const _bends = [
  (hole: 1, breath: Breath.draw, step: 0, note: 'Db4', hz: 277.18),
  (hole: 2, breath: Breath.draw, step: 0, note: 'F#4', hz: 369.99),
  (hole: 2, breath: Breath.draw, step: 1, note: 'F4', hz: 349.23),
  (hole: 3, breath: Breath.draw, step: 0, note: 'Bb4', hz: 466.16),
  (hole: 3, breath: Breath.draw, step: 1, note: 'A4', hz: 440.00),
  (hole: 3, breath: Breath.draw, step: 2, note: 'Ab4', hz: 415.30),
  (hole: 4, breath: Breath.draw, step: 0, note: 'Db5', hz: 554.37),
  (hole: 6, breath: Breath.draw, step: 0, note: 'Ab5', hz: 830.61),
  (hole: 8, breath: Breath.blow, step: 0, note: 'Eb6', hz: 1244.51),
  (hole: 9, breath: Breath.blow, step: 0, note: 'F#6', hz: 1479.98),
  (hole: 10, breath: Breath.blow, step: 0, note: 'B6', hz: 1975.53),
  (hole: 10, breath: Breath.blow, step: 1, note: 'Bb6', hz: 1864.66),
];

HoleTone _tone(int hole, Breath breath) =>
    cKeyHarp.tones.firstWhere((t) => t.hole == hole && t.breath == breath);

BendReading? _analyze(List<double> signal, HoleTone tone, double depth) {
  final pitch = const YinPitchDetector().detectPitch(signal, _sampleRateHz);
  if (pitch == null) return null;
  return _engine.bendReadingFor(
    pitch.frequencyHz,
    baseTone: tone,
    bendSemitones: depth,
  );
}

List<double> _play(double hz) => generateHarmonicRichTone(
  frequencyHz: hz,
  sampleRateHz: _sampleRateHz,
  sampleCount: _sampleCount,
);

void main() {
  test('the table covers every bend in the harp config', () {
    final configured = cKeyHarp.tones.expand((t) => t.bendStepsSemitones);
    expect(configured.length, _bends.length);
  });

  test(
    'the deepest bend stops a semitone above the other note in the hole',
    () {
      // How a Richter harp physically works, independent of our data.
      for (final tone in cKeyHarp.tones.where((t) => t.isBendable)) {
        final other = cKeyHarp.tones.firstWhere(
          (t) => t.hole == tone.hole && t.breath != tone.breath,
        );
        final gap = centsBetween(tone.frequencyHz, other.frequencyHz) / 100;
        expect(tone.bendStepsSemitones.last, closeTo(gap - 1, 0.01));
      }
    },
  );

  for (final b in _bends) {
    final tone = _tone(b.hole, b.breath);

    test('${tone.label} bend ${b.step + 1} is on target at ${b.note}', () {
      final depth = tone.bendStepsSemitones[b.step];

      final clean = _analyze(_play(b.hz), tone, depth);
      expect(clean!.cents, closeTo(0, 5));
      expect(clean.plainFeedback, contains('Right on target'));

      final noisy = _analyze(
        addNoise(_play(b.hz), amplitude: 0.03, seed: b.hole * 10 + b.step),
        tone,
        depth,
      );
      expect(noisy!.cents, closeTo(0, 12));
    });

    test('${tone.label} unbent is reported as short of ${b.note}', () {
      final depth = tone.bendStepsSemitones[b.step];
      final reading = _analyze(_play(tone.frequencyHz), tone, depth);
      expect(reading!.cents, closeTo((b.step + 1) * 100, 5));
      expect(reading.plainFeedback, contains('Still a fair way'));
    });
  }

  test('bending past the target reads as negative cents', () {
    final tone = _tone(3, Breath.draw);
    final reading = _analyze(_play(415.30), tone, tone.bendStepsSemitones[0]);
    expect(reading!.cents, closeTo(-200, 5));
  });
}
