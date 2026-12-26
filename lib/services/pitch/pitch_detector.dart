/// One detected pitch and how sure the detector is of it.
class PitchDetectionResult {
  const PitchDetectionResult({
    required this.frequencyHz,
    required this.clarity,
  });

  final double frequencyHz;

  /// 0 (noise) to 1 (perfectly repeating waveform). Both algorithms report
  /// on this same scale, so their results can be weighed against each other.
  final double clarity;
}

/// Finds the single musical pitch in a short window of sound.
abstract interface class PitchDetector {
  /// [samples] are mono, roughly -1.0..1.0. Returns null for silence,
  /// noise, or anything without one clear pitch.
  PitchDetectionResult? detectPitch(List<double> samples, double sampleRateHz);
}
