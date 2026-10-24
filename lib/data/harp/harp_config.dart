/// The harmonica's physical layout, as data rather than hard-coded logic.
///
/// Why data: a 10-hole diatonic harmonica in a different key (e.g. "A" or
/// "G") has the same *shape* — 10 holes, blow/draw, the same bend pattern —
/// but different concert pitches. Keeping the layout in a [HarpConfig]
/// object means a second harp key can be added later as one more config
/// entry, with no change to the lesson, practice, or listening-engine code
/// that reads it. Today there is exactly one config (C-key), chosen in
/// Settings — "config with one option", not a hardcoded constant.
library;

import 'dart:math' as math;

/// Which direction of air gives this note: breathing out (blow) or in
/// (draw). These are the only two ways to sound a note on a diatonic
/// harmonica (bends and overblows/overdraws change the pitch of one of
/// these two, they don't add a third direction).
enum Breath { blow, draw }

/// One playable note: a hole number plus a breath direction, e.g.
/// "hole 2, draw". `frequencyHz` is the *unbent* pitch, used only
/// internally by the listening engine to recognise what was played — it is
/// never shown to the player, who should always see "hole 2 draw", not
/// "G4" (see CLAUDE.md: harmonica is a transposing instrument, so concert
/// pitch names are actively misleading to a beginner).
class HoleTone {
  const HoleTone({
    required this.hole,
    required this.breath,
    required this.frequencyHz,
    this.bendStepsSemitones = const [],
  });

  final int hole;
  final Breath breath;
  final double frequencyHz;

  /// Standard bend depths available on this hole/breath, in semitones
  /// (0.5 = half step, 1.0 = whole step, 1.5 = a step and a half). Empty
  /// if this hole/breath has no standard bend. Bends always lower the
  /// pitch from its unbent value.
  ///
  /// Not used by v0.3 (single-note detection only) — stored now so v1.0's
  /// bend-accuracy detection can read it without redesigning this config.
  final List<double> bendStepsSemitones;

  /// A short label a beginner-facing screen can show, e.g. "Hole 2 draw".
  String get label => 'Hole $hole ${breath == Breath.blow ? "blow" : "draw"}';

  bool get isBendable => bendStepsSemitones.isNotEmpty;
}

/// The full set of playable notes for one harp key, plus lookup helpers
/// used by the listening engine.
class HarpConfig {
  const HarpConfig({
    required this.key,
    required this.displayName,
    required this.tones,
  });

  /// Short key code, e.g. "C".
  final String key;

  /// e.g. "C-key, 10-hole diatonic".
  final String displayName;

  final List<HoleTone> tones;

  /// Finds the tone whose unbent frequency is closest to [frequencyHz],
  /// and how far off [frequencyHz] is from that tone, in cents (100 cents
  /// = one semitone). A positive result means the input is sharp (higher)
  /// than the target; negative means flat (lower).
  ///
  /// On a real Richter-tuned harmonica, two holes are tuned to the exact
  /// same concert pitch — hole 2 draw and hole 3 blow are both G4 — so
  /// pitch alone can never tell them apart; that's a fact about the
  /// instrument, not a detection error. When [preferWhenTied] is given
  /// and it's one of the exactly-tied candidates, it wins the tie —
  /// practice mode always knows which hole it's listening for, so it
  /// passes its own target here rather than accepting an arbitrary pick.
  /// Leave it null for a genuinely blind lookup (ties then resolve to
  /// whichever tied tone is declared first in [tones]).
  ({HoleTone tone, double cents}) nearestTone(
    double frequencyHz, {
    HoleTone? preferWhenTied,
  }) {
    HoleTone best = tones.first;
    double bestAbsCents = double.infinity;
    double bestCents = 0;
    for (final tone in tones) {
      final cents = centsBetween(frequencyHz, tone.frequencyHz);
      final absCents = cents.abs();
      final isExactTie = absCents == bestAbsCents;
      final tiePrefersThis =
          isExactTie &&
          preferWhenTied != null &&
          tone.hole == preferWhenTied.hole &&
          tone.breath == preferWhenTied.breath;
      if (absCents < bestAbsCents || tiePrefersThis) {
        bestAbsCents = absCents;
        bestCents = cents;
        best = tone;
      }
    }
    return (tone: best, cents: bestCents);
  }
}

/// How many cents [frequencyHz] is above (positive) or below (negative)
/// [referenceHz]. 1200 cents = one octave, 100 cents = one semitone.
double centsBetween(double frequencyHz, double referenceHz) {
  return 1200 * (math.log(frequencyHz / referenceHz) / math.ln2);
}
