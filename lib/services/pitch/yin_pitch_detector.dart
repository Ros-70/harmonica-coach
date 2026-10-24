import 'dart:math' as math;

/// The result of analysing one window of audio: the detected fundamental
/// frequency, and how clean that detection was (0 = perfectly periodic,
/// higher = noisier). Null (not this class) means "no pitch detected" —
/// see [YinPitchDetector.detectPitch].
class PitchDetectionResult {
  const PitchDetectionResult({
    required this.frequencyHz,
    required this.aperiodicity,
  });

  final double frequencyHz;

  /// The YIN "cumulative mean normalized difference" value at the chosen
  /// lag — effectively a confidence score, lower is more confident.
  final double aperiodicity;
}

/// A pure-Dart implementation of the YIN pitch-detection algorithm
/// (de Cheveigné & Kawahara, 2002), written and tested for this app
/// rather than taken from a package — per the build brief, Section 4
/// (v0.3): "a well-tested pure-Dart YIN or McLeod (MPM) implementation
/// you write and test yourself".
///
/// Why YIN: it works directly on the time-domain waveform (no FFT
/// needed), is well documented, and is a good fit for a single
/// fundamental frequency per window — exactly what's needed to recognise
/// one held harmonica note at a time. It is not designed for polyphonic
/// (multi-note) input, which this app never needs.
///
/// The frequency *search range* is deliberately narrowed to the
/// harmonica's actual playable range (see [minFrequencyHz]/
/// [maxFrequencyHz]) rather than left wide open. This is the main defence
/// against octave errors (YIN locking onto half or double the true
/// frequency): most octave-error candidates for a harmonica note fall
/// outside this narrowed range and are never considered in the first
/// place.
class YinPitchDetector {
  const YinPitchDetector({
    this.minFrequencyHz = 180,
    this.maxFrequencyHz = 2300,
    this.threshold = 0.12,
    this.silenceRmsThreshold = 0.01,
    this.maxAperiodicity = 0.4,
  });

  /// Below the lowest unbent note (hole 1 blow, ~261.6 Hz) with margin.
  final double minFrequencyHz;

  /// Above the highest unbent note (hole 10 blow, ~2093 Hz) with margin.
  final double maxFrequencyHz;

  /// YIN's absolute threshold for the cumulative mean normalized
  /// difference function — the standard default is 0.10-0.15.
  final double threshold;

  /// Root-mean-square amplitude below which a window is treated as
  /// silence/background noise, never as a note. This is the "noise gate"
  /// required by the build brief.
  final double silenceRmsThreshold;

  /// If no lag's cumulative mean normalized difference value is below
  /// this, the window is treated as having no clear pitch (e.g. white
  /// noise, or an unpitched breath sound) even if it isn't quiet enough
  /// to be caught by the silence gate above.
  final double maxAperiodicity;

  /// Analyses one window of mono audio samples (expected roughly in the
  /// range -1.0 to 1.0) sampled at [sampleRateHz], and returns the
  /// detected fundamental frequency, or null if the window is silent,
  /// too noisy, or otherwise has no clear single pitch.
  PitchDetectionResult? detectPitch(List<double> samples, double sampleRateHz) {
    if (_rootMeanSquare(samples) < silenceRmsThreshold) return null;

    final tauMin = (sampleRateHz / maxFrequencyHz).floor().clamp(
      1,
      samples.length - 1,
    );
    final tauMax = (sampleRateHz / minFrequencyHz).ceil();
    // Need enough samples for the difference function to compare a
    // window of length tauMax against itself shifted by tauMax.
    final usableLength = samples.length - tauMax;
    if (usableLength <= tauMin) return null;

    final diff = _differenceFunction(samples, tauMax, usableLength);
    final cmnd = _cumulativeMeanNormalizedDifference(diff);

    final chosen = _chooseLag(cmnd, tauMin, tauMax);
    if (chosen == null) return null;

    final refinedTau = _parabolicInterpolation(cmnd, chosen);
    if (refinedTau <= 0) return null;

    final frequency = sampleRateHz / refinedTau;
    return PitchDetectionResult(
      frequencyHz: frequency,
      aperiodicity: cmnd[chosen],
    );
  }

  double _rootMeanSquare(List<double> samples) {
    if (samples.isEmpty) return 0;
    var sumSquares = 0.0;
    for (final s in samples) {
      sumSquares += s * s;
    }
    return math.sqrt(sumSquares / samples.length);
  }

  /// d(tau) = sum_{j=0}^{usableLength-1} (x[j] - x[j+tau])^2, for
  /// tau = 0..tauMax.
  List<double> _differenceFunction(
    List<double> samples,
    int tauMax,
    int usableLength,
  ) {
    final d = List<double>.filled(tauMax + 1, 0);
    for (var tau = 0; tau <= tauMax; tau++) {
      var sum = 0.0;
      for (var j = 0; j < usableLength; j++) {
        final delta = samples[j] - samples[j + tau];
        sum += delta * delta;
      }
      d[tau] = sum;
    }
    return d;
  }

  /// YIN's step 2: d'(0) = 1; d'(tau) = d(tau) / ((1/tau) * running sum of
  /// d(1..tau)) for tau >= 1. This is what makes small, genuine dips in
  /// d(tau) comparable across different tau, independent of signal energy.
  List<double> _cumulativeMeanNormalizedDifference(List<double> d) {
    final cmnd = List<double>.filled(d.length, 1);
    var runningSum = 0.0;
    for (var tau = 1; tau < d.length; tau++) {
      runningSum += d[tau];
      cmnd[tau] = d[tau] * tau / runningSum;
    }
    return cmnd;
  }

  /// YIN's step 3 ("absolute threshold"): the smallest lag at or past
  /// [tauMin] whose value first drops below [threshold], walked forward
  /// to the following local minimum. Falls back to the global minimum
  /// lag in range if nothing drops below the threshold, but only when
  /// that minimum is still confident enough ([maxAperiodicity]).
  int? _chooseLag(List<double> cmnd, int tauMin, int tauMax) {
    final upperBound = math.min(tauMax, cmnd.length - 1);

    for (var tau = tauMin; tau <= upperBound; tau++) {
      if (cmnd[tau] < threshold) {
        var bestTau = tau;
        while (bestTau + 1 <= upperBound && cmnd[bestTau + 1] < cmnd[bestTau]) {
          bestTau++;
        }
        return bestTau;
      }
    }

    var globalMinTau = tauMin;
    for (var tau = tauMin + 1; tau <= upperBound; tau++) {
      if (cmnd[tau] < cmnd[globalMinTau]) globalMinTau = tau;
    }
    return cmnd[globalMinTau] < maxAperiodicity ? globalMinTau : null;
  }

  /// Refines an integer lag to sub-sample precision by fitting a parabola
  /// through the chosen point and its immediate neighbours — standard
  /// practice for YIN, and the difference between a noticeably noisy
  /// cents reading and a clean one.
  double _parabolicInterpolation(List<double> cmnd, int tau) {
    if (tau <= 0 || tau >= cmnd.length - 1) return tau.toDouble();
    final s0 = cmnd[tau - 1];
    final s1 = cmnd[tau];
    final s2 = cmnd[tau + 1];
    final denominator = 2 * (2 * s1 - s0 - s2);
    if (denominator == 0) return tau.toDouble();
    final shift = (s2 - s0) / denominator;
    return tau + shift;
  }
}
