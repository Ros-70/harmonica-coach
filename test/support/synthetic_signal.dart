import 'dart:math' as math;
import 'dart:typed_data';

/// Generates synthetic audio for testing [YinPitchDetector] without a
/// real microphone — the build brief's required proof, since this cloud
/// build environment has no microphone to test against.
///
/// Two signal shapes are generated:
/// - A pure sine wave (the simplest possible case).
/// - A "harmonic-rich" tone: a fundamental plus a few decaying harmonics,
///   loosely approximating the overtone structure of a vibrating reed
///   (a harmonica's actual sound source), specifically to exercise the
///   detector's defence against octave errors — a strong 2nd harmonic is
///   exactly the kind of content that tempts a naive pitch detector into
///   reporting double the true frequency.
///
/// Noise uses a fixed-seed PRNG so tests are deterministic.
List<double> generateSineWave({
  required double frequencyHz,
  required double sampleRateHz,
  required int sampleCount,
  double amplitude = 0.6,
}) {
  final samples = List<double>.filled(sampleCount, 0);
  for (var i = 0; i < sampleCount; i++) {
    samples[i] =
        amplitude * math.sin(2 * math.pi * frequencyHz * i / sampleRateHz);
  }
  return samples;
}

List<double> generateHarmonicRichTone({
  required double frequencyHz,
  required double sampleRateHz,
  required int sampleCount,
  List<double> harmonicAmplitudes = const [1.0, 0.5, 0.25, 0.12],
}) {
  final samples = List<double>.filled(sampleCount, 0);
  for (var i = 0; i < sampleCount; i++) {
    var value = 0.0;
    for (var h = 0; h < harmonicAmplitudes.length; h++) {
      final harmonicNumber = h + 1;
      value +=
          harmonicAmplitudes[h] *
          math.sin(
            2 * math.pi * frequencyHz * harmonicNumber * i / sampleRateHz,
          );
    }
    samples[i] = value;
  }
  // Normalise so the peak sits at a sensible amplitude regardless of how
  // many harmonics were summed, avoiding clipping-like extremes.
  final peak = samples.fold<double>(0, (max, s) => math.max(max, s.abs()));
  if (peak > 0) {
    final scale = 0.7 / peak;
    for (var i = 0; i < samples.length; i++) {
      samples[i] *= scale;
    }
  }
  return samples;
}

/// Adds deterministic pseudo-random white noise at [amplitude] (relative
/// to the -1..1 sample range) on top of an existing signal.
List<double> addNoise(
  List<double> samples, {
  double amplitude = 0.05,
  int seed = 42,
}) {
  final random = math.Random(seed);
  return [
    for (final s in samples) s + amplitude * (random.nextDouble() * 2 - 1),
  ];
}

List<double> generateSilence(int sampleCount) =>
    List<double>.filled(sampleCount, 0);

List<double> generateWhiteNoise({
  required int sampleCount,
  double amplitude = 0.1,
  int seed = 7,
}) {
  final random = math.Random(seed);
  return [
    for (var i = 0; i < sampleCount; i++)
      amplitude * (random.nextDouble() * 2 - 1),
  ];
}

/// A frequency [cents] away from [referenceHz] — used to build test
/// fixtures at a known offset from a target note.
double withCentsOffset(double referenceHz, double cents) {
  return referenceHz * math.exp(cents / 1200 * math.ln2);
}

/// 16-bit little-endian bytes, the form the microphone delivers.
Uint8List toPcm16(List<double> samples) {
  final data = ByteData(samples.length * 2);
  for (var i = 0; i < samples.length; i++) {
    data.setInt16(
      i * 2,
      (samples[i].clamp(-1.0, 1.0) * 32767).round(),
      Endian.little,
    );
  }
  return data.buffer.asUint8List();
}

/// A reed-like tone whose pitch follows [frequencyAt] (seconds to Hz).
List<double> generateGlide({
  required double Function(double seconds) frequencyAt,
  required double seconds,
  double sampleRateHz = 44100,
  List<double> harmonicAmplitudes = const [1.0, 0.5, 0.25, 0.12],
}) {
  final loudest = harmonicAmplitudes.reduce((a, b) => a + b);
  var phase = 0.0;
  return [
    for (var i = 0; i < seconds * sampleRateHz; i++)
      () {
        phase += 2 * math.pi * frequencyAt(i / sampleRateHz) / sampleRateHz;
        var value = 0.0;
        for (var h = 0; h < harmonicAmplitudes.length; h++) {
          value += harmonicAmplitudes[h] * math.sin(phase * (h + 1));
        }
        return 0.7 * value / loudest;
      }(),
  ];
}
