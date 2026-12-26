/// Pure scoring logic for one target within a test-mode attempt — kept
/// separate from the test screen's audio/async code so it can be unit
/// tested directly, with fabricated readings, the same way
/// `yin_pitch_detector_test.dart` tests pitch detection without a real
/// microphone.
library;

import 'dart:math' as math;

import '../../data/content/node_test_notes.dart';
import '../../data/models/test_attempt.dart';
import 'pitch_analyzer.dart';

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

/// How many readings in a row a bend must be held to count: half a second.
const bendHoldReadings = pitchFramesPerSecond ~/ 2;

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

  if (target.isBend) return _scoreBend(target, centsSamples);

  final averageCents =
      centsSamples.reduce((a, b) => a + b) / centsSamples.length;

  // For a plain note, also require that most of the window actually
  // matched the target hole/breath — a steady, in-tune reading of the
  // *wrong* note shouldn't count as a hit just because it happened to
  // land near some other hole's pitch.
  final holeOk =
      holeMatches.isNotEmpty &&
      holeMatches.where((m) => m).length * 2 >= holeMatches.length;

  final correct = holeOk && averageCents.abs() <= noteToleranceCents;

  return TestNoteResult(
    hole: target.tone.hole,
    breath: target.tone.breath.name,
    bendSemitones: target.bendSemitones,
    heard: true,
    cents: averageCents,
    correct: correct,
  );
}

/// Scores the best-held stretch of a bend attempt. A player always slides
/// into a bend from the unbent note, so averaging the whole window (as a
/// plain note does) would mark a well-landed bend as wrong.
TestNoteResult _scoreBend(TestTarget target, List<double> centsSamples) {
  final length = math.min(bendHoldReadings, centsSamples.length);
  var best = centsSamples.sublist(0, length);
  for (var i = 1; i + length <= centsSamples.length; i++) {
    final stretch = centsSamples.sublist(i, i + length);
    if (_missBy(stretch) < _missBy(best)) best = stretch;
  }
  return TestNoteResult(
    hole: target.tone.hole,
    breath: target.tone.breath.name,
    bendSemitones: target.bendSemitones,
    heard: true,
    cents: ([...best]..sort())[best.length ~/ 2],
    correct:
        best.length == bendHoldReadings &&
        _missBy(best) <= bendToleranceCents,
  );
}

/// How far off all but the worst tenth of [cents] were, so one stray
/// reading can't spoil a well-held bend.
double _missBy(List<double> cents) {
  final sorted = [for (final c in cents) c.abs()]..sort();
  return sorted[(sorted.length * 0.9).ceil() - 1];
}
