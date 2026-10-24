import '../../data/harp/harp_config.dart';
import 'feedback_tiers.dart';
import 'yin_pitch_detector.dart';

/// One analysed moment of practice: what note was heard, how far off
/// pitch it was, and the plain-language description of that.
class PracticeReading {
  const PracticeReading({
    required this.detectedTone,
    required this.cents,
    required this.plainFeedback,
  });

  final HoleTone detectedTone;
  final double cents;
  final String plainFeedback;
}

/// Ties together the pitch detector, the harp config's frequency→hole
/// mapping, and plain-language feedback — the one place practice mode
/// (and, later, v1.0's bend-accuracy mode) goes to turn a raw audio
/// window into something to show the player.
class PracticeEngine {
  const PracticeEngine({
    this.detector = const YinPitchDetector(),
    required this.harpConfig,
  });

  final YinPitchDetector detector;
  final HarpConfig harpConfig;

  /// Analyses one window of audio. [target], when given, is the hole the
  /// player was asked to play — used only to break the rare exact pitch
  /// tie between hole 2 draw and hole 3 blow (see
  /// `HarpConfig.nearestTone`), never to fake a result.
  PracticeReading? analyze(
    List<double> samples,
    double sampleRateHz, {
    HoleTone? target,
  }) {
    final pitch = detector.detectPitch(samples, sampleRateHz);
    if (pitch == null) return null;

    final nearest = harpConfig.nearestTone(
      pitch.frequencyHz,
      preferWhenTied: target,
    );
    return PracticeReading(
      detectedTone: nearest.tone,
      cents: nearest.cents,
      plainFeedback: plainLanguageFeedback(nearest.cents),
    );
  }
}
