/// Which notes each skill node's test (v0.4) covers — the candidate pool
/// test mode picks a short, shuffled sequence from each time, rather than
/// one fixed list repeated identically on every attempt.
///
/// Chosen to match each node's actual lesson content (see
/// `skill_nodes_content.dart`), not arbitrarily:
/// - Clean Single Notes / Tongue-Blocking: the easiest single-note range
///   (holes 2-6), where the lessons say to start.
/// - Simple Melodies: holes 3-6, the range the lesson's named starter
///   tunes ("Mary Had a Little Lamb", "Oh Susanna") actually use.
/// - Bending: every standard bend target from the build brief (v1.0).
/// - Positions & Improvisation: holes 1-4 draw, the second-position
///   ("cross harp") range the lesson's practice tip names.
///
/// Orientation has no entry — it has no notes to test; test mode is
/// unlocked once it's completed, but doesn't test its own content.
library;

import '../harp/c_key_harp.dart';
import '../harp/harp_config.dart';

/// One target a test asks the player to play: a plain note
/// ([bendSemitones] 0), or — added in v1.0 — a specific bend depth on a
/// bendable hole, using the same detection engine as a plain note (see
/// `PracticeEngine.analyzeBend`).
class TestTarget {
  const TestTarget({required this.tone, this.bendSemitones = 0});

  final HoleTone tone;
  final double bendSemitones;

  bool get isBend => bendSemitones > 0;

  /// A beginner-facing label, e.g. "Hole 3 draw" or "Hole 3 draw, bent a
  /// half step".
  String get label => isBend
      ? '${tone.label}, bent ${_bendStepLabel(bendSemitones)}'
      : tone.label;
}

String _bendStepLabel(double semitones) {
  if (semitones <= 1) return 'a half step';
  if (semitones <= 2) return 'a whole step';
  return 'a step and a half';
}

final Map<String, List<TestTarget>> nodeTestTargets = {
  'clean-single-notes': [
    for (final t in cKeyHarp.tones.where((t) => t.hole >= 2 && t.hole <= 6))
      TestTarget(tone: t),
  ],
  'simple-melodies': [
    for (final t in cKeyHarp.tones.where((t) => t.hole >= 3 && t.hole <= 6))
      TestTarget(tone: t),
  ],
  // Pitch detection can tell *which note* sounded, not *which embouchure*
  // produced it — pucker and tongue-blocking make the same pitch. This
  // test honestly re-uses the single-note range rather than pretending
  // to verify the tongue-blocking technique itself; it's still a useful
  // check that notes stay clean while learning the new mouth shape.
  'tongue-blocking': [
    for (final t in cKeyHarp.tones.where((t) => t.hole >= 2 && t.hole <= 6))
      TestTarget(tone: t),
  ],
  'bending': [
    for (final t in cKeyHarp.tones.where((t) => t.isBendable))
      for (final depth in t.bendStepsSemitones)
        TestTarget(tone: t, bendSemitones: depth),
  ],
  'positions-improvisation': [
    for (final t in cKeyHarp.tones.where(
      (t) => t.breath == Breath.draw && t.hole >= 1 && t.hole <= 4,
    ))
      TestTarget(tone: t),
  ],
};

/// How many targets one test attempt asks for — short on purpose (build
/// brief: "short sequences"), and never more than the node's whole pool.
const testSequenceLength = 5;
