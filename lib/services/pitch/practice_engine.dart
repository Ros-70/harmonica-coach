import 'dart:math' as math;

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

/// One analysed moment of a *bend* attempt (v1.0): how far the pitch sat
/// from the specific bend depth being aimed for, in cents, plus the
/// matching plain-language coaching. Unlike [PracticeReading], there is
/// no "detected tone" lookup — the player already knows which hole and
/// breath they're bending (test mode or a future bend-practice screen
/// always shows it), so this measures directly against that known
/// target rather than searching the whole harp config.
class BendReading {
  const BendReading({required this.cents, required this.plainFeedback});

  /// How far off the *bend target* pitch the player was: 0 means right
  /// on the bend; positive means not bent far enough (still sharp of the
  /// target); negative means bent past it.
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

  /// Analyses one window of audio as a *bend* attempt (v1.0) — the same
  /// [detector] as [analyze], extended rather than replaced (per
  /// CLAUDE.md: "no second audio system"). [baseTone] is the bendable
  /// hole/breath the player is working on, and [bendSemitones] the
  /// specific standard depth being aimed for (see
  /// `HoleTone.bendStepsSemitones`); the target pitch is [baseTone]'s
  /// unbent frequency lowered by that many semitones (bends always lower
  /// pitch — see `HoleTone`'s doc comment).
  BendReading? analyzeBend(
    List<double> samples,
    double sampleRateHz, {
    required HoleTone baseTone,
    required double bendSemitones,
  }) {
    final pitch = detector.detectPitch(samples, sampleRateHz);
    if (pitch == null) return null;

    final targetFrequencyHz =
        baseTone.frequencyHz * math.pow(2, -bendSemitones / 12);
    final cents = centsBetween(pitch.frequencyHz, targetFrequencyHz);
    return BendReading(
      cents: cents,
      plainFeedback: plainLanguageBendFeedback(cents),
    );
  }
}
