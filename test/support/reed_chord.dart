import 'dart:math' as math;

/// Several reeds sounding together, each with its own small tuning error,
/// loudness, tone colour and breath wobble, as real reeds have.
List<double> generateReedChord(
  List<double> frequenciesHz, {
  required double seconds,
  required math.Random random,
  double sampleRateHz = 44100,
}) {
  final total = List<double>.filled((seconds * sampleRateHz).round(), 0);
  double between(double a, double b) => a + (b - a) * random.nextDouble();

  final vibratoPhase = between(0, 6.28);
  for (final nominal in frequenciesHz) {
    final hz = nominal * math.pow(2, between(-12, 6) / 1200);
    final loudness = between(0.55, 1);
    final brightness = between(0.65, 0.95);
    for (var overtone = 1; overtone <= 14; overtone++) {
      if (hz * overtone > sampleRateHz / 4) break;
      final level =
          loudness * math.pow(brightness, overtone - 1) * between(0.6, 1.4);
      final wobble = [
        for (var i = 0; i < seconds * 12 + 3; i++)
          1 + 0.08 * (between(-1, 1) + between(-1, 1)),
      ];
      final start = between(0, 6.28);
      var phase = 0.0;
      for (var i = 0; i < total.length; i++) {
        final t = i / sampleRateHz;
        phase +=
            2 *
            math.pi *
            hz /
            sampleRateHz *
            (1 + 0.002 * math.sin(2 * math.pi * 5 * t + vibratoPhase));
        final w = t * 12, k = w.floor();
        total[i] +=
            level *
            (wobble[k] + (wobble[k + 1] - wobble[k]) * (w - k)) *
            math.sin(phase * overtone + start);
      }
    }
  }
  final peak = total.fold(0.0, (a, b) => math.max(a, b.abs()));
  return [
    for (final (i, v) in total.indexed)
      0.5 * v / peak * math.min(1, i / (0.04 * sampleRateHz)) +
          0.005 * between(-1, 1),
  ];
}
