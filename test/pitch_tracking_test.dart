import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:harmonica_coach/data/harp/harp_config.dart';
import 'package:harmonica_coach/data/models/app_settings.dart';
import 'package:harmonica_coach/services/pitch/pitch_analyzer.dart';

import 'support/synthetic_signal.dart';

/// Every pitch a C harp can make, lowest to highest, as published
/// equal-tempered frequencies (A4 = 440): C4 up to Db7.
const _published = [
  261.63, 277.18, 293.66, 311.13, 329.63, 349.23, 369.99, 392.00, 415.30, //
  440.00, 466.16, 493.88, 523.25, 554.37, 587.33, 622.25, 659.26, 698.46,
  739.99, 783.99, 830.61, 880.00, 932.33, 987.77, 1046.50, 1108.73, 1174.66,
  1244.51, 1318.51, 1396.91, 1479.98, 1567.98, 1661.22, 1760.00, 1864.66,
  1975.53, 2093.00, 2217.46,
];

/// Loudness of each overtone. Real reeds often have overtones louder than
/// the note itself, which is what tempts a detector into the wrong octave.
const _timbres = {
  'mellow': [1.0, 0.5, 0.25, 0.12],
  'bright': [0.6, 1.0, 0.8, 0.6, 0.4, 0.3],
  'weak fundamental': [0.25, 1.0, 0.5, 0.7, 0.2],
};

List<PitchFrame> _listen(PitchAlgorithm algorithm, List<double> samples) {
  final analyzer = PitchAnalyzer(algorithm);
  final bytes = toPcm16(samples);
  final frames = <PitchFrame>[];
  // Uneven pieces, some splitting a sample in half, as a phone may deliver.
  var start = 0;
  for (var size = 1501; start < bytes.length; size = size * 7 % 4099 + 1) {
    final end = math.min(start + size, bytes.length);
    frames.addAll(analyzer.add(bytes.sublist(start, end)));
    start = end;
  }
  return frames;
}

void main() {
  for (final algorithm in PitchAlgorithm.values) {
    group(algorithm.name, () {
      for (final MapEntry(key: name, value: harmonics) in _timbres.entries) {
        test(
          'names every harp pitch correctly, $name tone with breath noise',
          () {
            for (final hz in _published) {
              final frames = _listen(
                algorithm,
                addNoise(
                  generateGlide(
                    frequencyAt: (_) => hz,
                    seconds: 0.25,
                    harmonicAmplitudes: harmonics,
                  ),
                  amplitude: 0.03,
                ),
              );
              expect(frames.length, 9);
              for (final frame in frames) {
                expect(frame.frequencyHz, isNotNull, reason: '$hz Hz unheard');
                expect(
                  centsBetween(frame.frequencyHz!, hz),
                  closeTo(0, 12),
                  reason: '$hz Hz',
                );
              }
            }
          },
        );
      }

      test('follows a deep bend all the way down without jumping', () {
        // Hole 3 draw, plain to a step and a half down, in 0.6 seconds.
        double at(double t) =>
            493.88 * math.pow(2, -3 * (t / 0.6).clamp(0, 1) / 12).toDouble();
        final frames = _listen(
          algorithm,
          addNoise(generateGlide(frequencyAt: at, seconds: 1), amplitude: 0.03),
        );
        for (final frame in frames) {
          final middleOfWindow = frame.timeSeconds - 1024 / 44100;
          // Smoothing trails by up to one reading, about 12 cents here.
          expect(
            centsBetween(frame.frequencyHz!, at(middleOfWindow)),
            closeTo(0, 25),
            reason: 'at ${frame.timeSeconds.toStringAsFixed(2)} s',
          );
        }
        expect(centsBetween(frames.last.frequencyHz!, 415.30), closeTo(0, 5));
      });

      test('hears nothing in silence or breath noise', () {
        final quiet = _listen(algorithm, generateSilence(44100));
        final breath = _listen(
          algorithm,
          generateWhiteNoise(sampleCount: 44100, amplitude: 0.1),
        );
        expect(
          [...quiet, ...breath].map((f) => f.frequencyHz),
          everyElement(isNull),
        );
      });
    });
  }

  test('delivers over 40 readings a second, timed by the sound itself', () {
    final frames = _listen(PitchAlgorithm.hybrid, generateSilence(44100 * 2));
    expect(frames.length, greaterThan(80));
    expect(frames.last.timeSeconds, closeTo(2, 0.03));
  });

  test('analyses sound many times faster than it arrives', () {
    final samples = generateGlide(frequencyAt: (_) => 440, seconds: 3);
    final clock = Stopwatch()..start();
    _listen(PitchAlgorithm.hybrid, samples);
    printOnFailure('${clock.elapsedMilliseconds} ms for 3 s of sound');
    expect(clock.elapsedMilliseconds, lessThan(1000));
  });
}
