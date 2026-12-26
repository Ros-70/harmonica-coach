import 'dart:math' as math;

import '../../data/harp/harp_config.dart';
import 'feedback_tiers.dart';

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
/// breath they're bending (the screen always shows it), so this measures directly against that known
/// target rather than searching the whole harp config.
class BendReading {
  const BendReading({required this.cents, required this.plainFeedback});

  /// How far off the *bend target* pitch the player was: 0 means right
  /// on the bend; positive means not bent far enough (still sharp of the
  /// target); negative means bent past it.
  final double cents;
  final String plainFeedback;
}

/// Turns a detected pitch into something to show the player: which hole
/// and breath it was, how far off, and what to do about it. Shared by
/// Practice mode, Test mode and the bend trainer.
class PracticeEngine {
  const PracticeEngine({required this.harpConfig});

  final HarpConfig harpConfig;

  /// [target], when given, is the hole the player was asked to play — used
  /// only to break the exact pitch tie between hole 2 draw and hole 3 blow
  /// (see `HarpConfig.nearestTone`), never to fake a result.
  PracticeReading readingFor(double frequencyHz, {HoleTone? target}) {
    final nearest = harpConfig.nearestTone(frequencyHz, preferWhenTied: target);
    return PracticeReading(
      detectedTone: nearest.tone,
      cents: nearest.cents,
      plainFeedback: plainLanguageFeedback(nearest.cents),
    );
  }

  /// Measures against one known bend: [baseTone]'s unbent pitch lowered by
  /// [bendSemitones].
  BendReading bendReadingFor(
    double frequencyHz, {
    required HoleTone baseTone,
    required double bendSemitones,
  }) {
    final targetHz = baseTone.frequencyHz * math.pow(2, -bendSemitones / 12);
    final cents = centsBetween(frequencyHz, targetHz);
    return BendReading(
      cents: cents,
      plainFeedback: plainLanguageBendFeedback(cents),
    );
  }
}
