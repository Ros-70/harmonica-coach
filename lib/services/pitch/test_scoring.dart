/// Pure scoring logic for one target within a test-mode attempt — kept
/// separate from the test screen's audio/async code so it can be unit
/// tested directly, with fabricated readings, the same way
/// `yin_pitch_detector_test.dart` tests pitch detection without a real
/// microphone.
library;

import '../../data/content/node_test_notes.dart';
import '../../data/models/test_attempt.dart';

/// How far off pitch (in cents) a plain, unbent note can be and still
/// count as a hit. Wider than Practice mode's "right in the pocket"
/// tier (10 cents) — test mode is pass/fail, not a vibe, and a strict
/// threshold there would make almost every real attempt "wrong" even
/// when it sounded fine.
const noteToleranceCents = 25.0;

/// Bending precisely is harder than a plain note (see the Bending
/// lesson's own "common mistakes": it often takes weeks of practice) —
/// a bend target gets a little more leeway.
const bendToleranceCents = 35.0;

/// Builds one [TestNoteResult] from the raw per-window readings
/// collected while the player attempted [target].
///
/// [centsSamples] is every cents reading collected during the listening
/// window (already relative to the right thing — the plain note's own
/// pitch, or the bend's target pitch — by whichever caller built this
/// list). [holeMatches] records, for a *plain* note only, whether each
/// reading's detected hole/breath matched the target; it's ignored for
/// a bend target, since a bend is measured directly against a known
/// target rather than by searching for the nearest hole (see
/// `PracticeEngine.analyzeBend`).
TestNoteResult scoreTarget(
  TestTarget target, {
  required List<double> centsSamples,
  List<bool> holeMatches = const [],
}) {
  if (centsSamples.isEmpty) {
    return TestNoteResult(
      hole: target.tone.hole,
      breath: target.tone.breath.name,
      bendSemitones: target.bendSemitones,
      heard: false,
      cents: 0,
      correct: false,
    );
  }

  final averageCents =
      centsSamples.reduce((a, b) => a + b) / centsSamples.length;
  final tolerance = target.isBend ? bendToleranceCents : noteToleranceCents;

  // For a plain note, also require that most of the window actually
  // matched the target hole/breath — a steady, in-tune reading of the
  // *wrong* note shouldn't count as a hit just because it happened to
  // land near some other hole's pitch.
  final holeOk =
      target.isBend ||
      (holeMatches.isNotEmpty &&
          holeMatches.where((m) => m).length * 2 >= holeMatches.length);

  final correct = holeOk && averageCents.abs() <= tolerance;

  return TestNoteResult(
    hole: target.tone.hole,
    breath: target.tone.breath.name,
    bendSemitones: target.bendSemitones,
    heard: true,
    cents: averageCents,
    correct: correct,
  );
}
