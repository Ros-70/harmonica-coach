import 'dart:math' as math;

import '../../data/harp/harp_config.dart';
import '../../data/models/app_settings.dart';
import 'mpm_pitch_detector.dart';
import 'pitch_detector.dart';
import 'yin_pitch_detector.dart';

/// Follows the pitch from one window of sound to the next, using the
/// listening method chosen in Settings.
///
/// Hybrid runs both methods. When they agree it blends them; when they
/// don't (usually one has slipped an octave) it throws out anything a
/// C harp cannot play, then trusts whichever continues the previous note.
class PitchTracker {
  PitchTracker(this.algorithm);

  final PitchAlgorithm algorithm;

  static const _yin = YinPitchDetector();
  static const _mpm = MpmPitchDetector();

  /// Just outside the lowest and highest notes of a C harp, overbends
  /// included.
  static const _lowestHz = 250.0;
  static const _highestHz = 2280.0;

  static const _agreementCents = 35.0;
  static const _continuationCents = 150.0;

  double? _previousHz;
  final List<double> _recent = [];

  /// The pitch now, or null when no clear note is sounding.
  double? next(List<double> samples, double sampleRateHz) {
    final raw = switch (algorithm) {
      PitchAlgorithm.yin =>
        _yin.detectPitch(samples, sampleRateHz)?.frequencyHz,
      PitchAlgorithm.mpm =>
        _mpm.detectPitch(samples, sampleRateHz)?.frequencyHz,
      PitchAlgorithm.hybrid => _combine(
        _yin.detectPitch(samples, sampleRateHz),
        _mpm.detectPitch(samples, sampleRateHz),
      ),
    };
    _previousHz = raw;
    if (raw == null) {
      _recent.clear();
      return null;
    }

    // The middle of the last three readings, so a single bad one is never
    // shown.
    _recent.add(raw);
    if (_recent.length > 3) _recent.removeAt(0);
    if (_recent.length < 3) return raw;
    return ([..._recent]..sort())[1];
  }

  double? _combine(PitchDetectionResult? a, PitchDetectionResult? b) {
    final candidates = [
      for (final r in [a, b])
        if (r != null &&
            r.frequencyHz >= _lowestHz &&
            r.frequencyHz <= _highestHz)
          r,
    ];
    if (candidates.isEmpty) return null;
    if (candidates.length == 1) return candidates.single.frequencyHz;

    final [first, second] = candidates;
    final gap = centsBetween(second.frequencyHz, first.frequencyHz);
    if (gap.abs() <= _agreementCents) {
      final share = second.clarity / (first.clarity + second.clarity);
      return first.frequencyHz * math.pow(2, gap * share / 1200);
    }

    final previous = _previousHz;
    if (previous != null) {
      final closest = candidates.reduce(
        (x, y) =>
            centsBetween(x.frequencyHz, previous).abs() <=
                centsBetween(y.frequencyHz, previous).abs()
            ? x
            : y,
      );
      if (centsBetween(closest.frequencyHz, previous).abs() <=
          _continuationCents) {
        return closest.frequencyHz;
      }
    }
    return first.clarity >= second.clarity
        ? first.frequencyHz
        : second.frequencyHz;
  }
}
