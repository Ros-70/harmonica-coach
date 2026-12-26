import 'dart:math' as math;

import 'pitch_detector.dart';

/// The McLeod Pitch Method (McLeod & Wyvill, 2005): compares the sound with
/// delayed copies of itself and picks the first delay that matches almost
/// as well as the best one. It tends to settle faster than YIN when a note
/// starts, while YIN is a little steadier on a held note.
class MpmPitchDetector implements PitchDetector {
  const MpmPitchDetector({
    this.minFrequencyHz = 180,
    this.maxFrequencyHz = 2300,
    this.peakThreshold = 0.9,
    this.silenceRmsThreshold = 0.01,
    this.minClarity = 0.6,
  });

  final double minFrequencyHz;
  final double maxFrequencyHz;

  /// A peak must reach this share of the highest peak to be chosen. Taking
  /// the *first* such peak is what avoids reporting an octave too low.
  final double peakThreshold;

  final double silenceRmsThreshold;
  final double minClarity;

  @override
  PitchDetectionResult? detectPitch(List<double> samples, double sampleRateHz) {
    final maxLag = (sampleRateHz / minFrequencyHz).ceil();
    if (samples.length < maxLag * 2) return null;

    var energy = 0.0;
    for (final s in samples) {
      energy += s * s;
    }
    if (math.sqrt(energy / samples.length) < silenceRmsThreshold) return null;

    final similarity = _normalisedSquareDifference(samples, maxLag, energy);
    final peaks = _peaks(similarity);
    if (peaks.isEmpty) return null;

    final highest = peaks.map((p) => p.height).reduce(math.max);
    if (highest < minClarity) return null;
    final chosen = peaks.firstWhere((p) => p.height >= highest * peakThreshold);

    final frequencyHz = sampleRateHz / chosen.lag;
    if (frequencyHz > maxFrequencyHz) return null;
    return PitchDetectionResult(
      frequencyHz: frequencyHz,
      clarity: chosen.height.clamp(0.0, 1.0),
    );
  }

  /// 1 where the sound matches itself perfectly at that delay, -1 where it
  /// is exactly upside down.
  List<double> _normalisedSquareDifference(
    List<double> x,
    int maxLag,
    double energy,
  ) {
    final result = List<double>.filled(maxLag + 1, 0);
    var energySum = 2 * energy;
    for (var lag = 0; lag <= maxLag; lag++) {
      var correlation = 0.0;
      for (var i = 0; i + lag < x.length; i++) {
        correlation += x[i] * x[i + lag];
      }
      result[lag] = energySum > 0 ? 2 * correlation / energySum : 0;
      final head = x[x.length - 1 - lag];
      energySum -= x[lag] * x[lag] + head * head;
    }
    return result;
  }

  /// The highest point of each positive hump after the first dip below
  /// zero, refined between samples with a parabola.
  List<({double lag, double height})> _peaks(List<double> y) {
    final peaks = <({double lag, double height})>[];
    var i = 1;
    while (i < y.length && y[i] > 0) {
      i++;
    }
    while (i < y.length - 1) {
      while (i < y.length - 1 && y[i] <= 0) {
        i++;
      }
      var best = i;
      while (i < y.length - 1 && y[i] > 0) {
        if (y[i] > y[best]) best = i;
        i++;
      }
      // A hump cut off by the end of the range has no real peak.
      if (best > 0 && best < y.length - 1 && y[best] >= y[best + 1]) {
        final a = y[best - 1], b = y[best], c = y[best + 1];
        final curve = a - 2 * b + c;
        final shift = curve == 0 ? 0.0 : 0.5 * (a - c) / curve;
        peaks.add((lag: best + shift, height: b - 0.25 * (a - c) * shift));
      }
    }
    return peaks;
  }
}
