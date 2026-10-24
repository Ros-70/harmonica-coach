import 'package:flutter_test/flutter_test.dart';
import 'package:harmonica_coach/data/harp/c_key_harp.dart';
import 'package:harmonica_coach/data/harp/harp_config.dart';
import 'package:harmonica_coach/services/pitch/yin_pitch_detector.dart';

import 'support/synthetic_signal.dart';

const double _sampleRateHz = 44100;
const int _sampleCount = 4096; // ~93ms — one detection window
const _detector = YinPitchDetector();

void main() {
  group('noise gate', () {
    test('silence is never reported as a note', () {
      final result = _detector.detectPitch(
        generateSilence(_sampleCount),
        _sampleRateHz,
      );
      expect(result, isNull);
    });

    test('plain background white noise is never reported as a note', () {
      final result = _detector.detectPitch(
        generateWhiteNoise(sampleCount: _sampleCount, amplitude: 0.1),
        _sampleRateHz,
      );
      expect(result, isNull);
    });

    test('very quiet tone below the noise gate is not reported', () {
      final quiet = generateSineWave(
        frequencyHz: 440,
        sampleRateHz: _sampleRateHz,
        sampleCount: _sampleCount,
        amplitude: 0.001,
      );
      expect(_detector.detectPitch(quiet, _sampleRateHz), isNull);
    });
  });

  group('all 20 harmonica notes, every required cents offset, with and without noise', () {
    // Required by the build brief: all 20 notes (10 holes x blow/draw),
    // offsets of +/-10, +/-25 and +/-45 cents, with and without added
    // noise, asserting correct hole/breath and cents within tolerance.
    const centsOffsets = [-45, -25, -10, 0, 10, 25, 45];

    for (final tone in cKeyHarp.tones) {
      for (final offset in centsOffsets) {
        final targetFrequency = withCentsOffset(
          tone.frequencyHz,
          offset.toDouble(),
        );

        test(
          'hole ${tone.hole} ${tone.breath.name}, ${offset >= 0 ? "+" : ""}$offset cents, clean signal',
          () {
            final signal = generateHarmonicRichTone(
              frequencyHz: targetFrequency,
              sampleRateHz: _sampleRateHz,
              sampleCount: _sampleCount,
            );
            final result = _detector.detectPitch(signal, _sampleRateHz);
            expect(
              result,
              isNotNull,
              reason: 'expected a pitch to be detected for a clean tone',
            );

            // Mirrors real practice-mode usage: it always knows which hole
            // it's listening for (the player picked a target), so it's
            // never guessing blind — see HarpConfig.nearestTone's doc
            // comment re: hole 2 draw / hole 3 blow sharing a pitch.
            final nearest = cKeyHarp.nearestTone(
              result!.frequencyHz,
              preferWhenTied: tone,
            );
            expect(nearest.tone.hole, tone.hole, reason: 'wrong hole detected');
            expect(
              nearest.tone.breath,
              tone.breath,
              reason: 'wrong breath direction detected',
            );
            expect(
              nearest.cents,
              closeTo(offset.toDouble(), 5),
              reason: 'cents reading too far from the true offset',
            );
          },
        );

        test(
          'hole ${tone.hole} ${tone.breath.name}, ${offset >= 0 ? "+" : ""}$offset cents, with background noise',
          () {
            final signal = addNoise(
              generateHarmonicRichTone(
                frequencyHz: targetFrequency,
                sampleRateHz: _sampleRateHz,
                sampleCount: _sampleCount,
              ),
              amplitude: 0.03,
              seed: tone.hole * 10 + offset,
            );
            final result = _detector.detectPitch(signal, _sampleRateHz);
            expect(
              result,
              isNotNull,
              reason: 'expected a pitch to be detected even with modest background noise',
            );

            final nearest = cKeyHarp.nearestTone(
              result!.frequencyHz,
              preferWhenTied: tone,
            );
            expect(nearest.tone.hole, tone.hole, reason: 'wrong hole detected');
            expect(
              nearest.tone.breath,
              tone.breath,
              reason: 'wrong breath direction detected',
            );
            expect(
              nearest.cents,
              closeTo(offset.toDouble(), 12),
              reason: 'cents reading too far from the true offset',
            );
          },
        );
      }
    }
  });

  group('pure sine input (simplest possible case) sanity checks', () {
    test('hole 4 blow (C5), exactly on pitch', () {
      final tone = cKeyHarp.tones.firstWhere(
        (t) => t.hole == 4 && t.breath == Breath.blow,
      );
      final signal = generateSineWave(
        frequencyHz: tone.frequencyHz,
        sampleRateHz: _sampleRateHz,
        sampleCount: _sampleCount,
      );
      final result = _detector.detectPitch(signal, _sampleRateHz);
      expect(result, isNotNull);
      expect(result!.frequencyHz, closeTo(tone.frequencyHz, 1));
    });
  });
}
