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
    this.overbendSemitones,
  });

  final int hole;
  final Breath breath;
  final double frequencyHz;

  /// Standard bend depths available on this hole/breath, in semitones
  /// (1 = half step, 2 = whole step, 3 = a step and a half — a semitone
  /// *is* a half step). Empty if this hole/breath has no standard bend.
  /// Bends always lower the pitch from its unbent value.
  final List<double> bendStepsSemitones;

  /// How far *up* this note jumps when overblown (blow) or overdrawn
  /// (draw), in semitones, or null if it has no useful overbend. It lands
  /// one semitone above the hole's other note.
  final double? overbendSemitones;

  /// A short label a beginner-facing screen can show, e.g. "Hole 2 draw".
  String get label => 'Hole $hole ${breath == Breath.blow ? "blow" : "draw"}';

  bool get isBendable => bendStepsSemitones.isNotEmpty;
}

/// "½ step", "1 step" or "1½ step" for a bend of that many semitones.
String bendStepLabel(double semitones) => switch (semitones) {
  1 => '½ step',
  2 => '1 step',
  _ => '1½ step',
};

/// Anything a player can aim for: a plain note, that note bent down, or an
/// overbend (overblow or overdraw), which jumps up instead.
class HarpNote {
  const HarpNote(this.tone, [this.bendSemitones = 0]);

  HarpNote.overbend(this.tone) : bendSemitones = -tone.overbendSemitones!;

  final HoleTone tone;

  /// How far *below* the plain note this sounds. Negative for an overbend,
  /// which sounds above it.
  final double bendSemitones;

  bool get isBend => bendSemitones > 0;
  bool get isOverbend => bendSemitones < 0;
  bool get isPlain => bendSemitones == 0;
  double get frequencyHz => tone.frequencyHz * math.pow(2, -bendSemitones / 12);

  /// e.g. "3 draw".
  String get holeLabel => '${tone.hole} ${tone.breath.name}';

  /// e.g. "3D", as in harmonica tab.
  String get shortLabel =>
      '${tone.hole}${tone.breath == Breath.blow ? 'B' : 'D'}';

  /// e.g. "3 draw", "3 draw, 1 step" or "6 overblow".
  String get label {
    if (isBend) return '$holeLabel, ${bendStepLabel(bendSemitones)}';
    if (isOverbend) return '${tone.hole} over${tone.breath.name}';
    return holeLabel;
  }

  @override
  bool operator ==(Object other) =>
      other is HarpNote &&
      other.tone.hole == tone.hole &&
      other.tone.breath == tone.breath &&
      other.bendSemitones == bendSemitones;

  @override
  int get hashCode => Object.hash(tone.hole, tone.breath, bendSemitones);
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

  /// Every plain note and every standard bend.
  List<HarpNote> get notes => [
    for (final tone in tones) ...[
      HarpNote(tone),
      for (final depth in tone.bendStepsSemitones) HarpNote(tone, depth),
    ],
  ];

  List<HarpNote> get bends => notes.where((n) => n.isBend).toList();

  List<HarpNote> get overbends => [
    for (final tone in tones)
      if (tone.overbendSemitones != null) HarpNote.overbend(tone),
  ];

  /// The note or bend closest to [frequencyHz]. Hole 2 draw and hole 3 blow
  /// are the same pitch, so [preferBreath] picks between them.
  HarpNote nearestNote(
    double frequencyHz, {
    required Breath preferBreath,
    bool includeOverbends = false,
  }) {
    double distance(HarpNote n) =>
        centsBetween(frequencyHz, n.frequencyHz).abs();
    return [...notes, if (includeOverbends) ...overbends].reduce((best, n) {
      final difference = distance(n) - distance(best);
      if (difference.abs() < 0.01) {
        return n.tone.breath == preferBreath ? n : best;
      }
      return difference < 0 ? n : best;
    });
  }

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
