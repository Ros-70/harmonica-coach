import 'package:hive_ce/hive.dart';

part 'test_attempt.g.dart';

/// One scored target within a test attempt: the note (or, for a
/// bendable hole added in v1.0, the specific bend depth) the player was
/// asked to produce, and what was actually heard.
///
/// `breath` is stored as a plain string ('blow'/'draw') rather than
/// reusing the `Breath` enum from `harp_config.dart` — that enum is pure
/// domain logic with no Hive annotations, and duplicating a tiny string
/// here is simpler than turning a core, already-stable file into a Hive
/// type just for this.
@HiveType(typeId: 9)
class TestNoteResult {
  TestNoteResult({
    required this.hole,
    required this.breath,
    required this.bendSemitones,
    required this.heard,
    required this.cents,
    required this.correct,
  });

  @HiveField(0)
  int hole;

  @HiveField(1)
  String breath;

  /// 0 for a plain, unbent target. For a bend target (v1.0), the
  /// intended bend depth in semitones (1/2/3 — see
  /// `node_test_notes.dart`).
  @HiveField(2)
  double bendSemitones;

  /// Whether any note was heard at all during the attempt's listening
  /// window — false means the window was silent or too noisy to read,
  /// not that the wrong note was played.
  @HiveField(3)
  bool heard;

  /// Cents deviation from the target pitch: from the note's own pitch
  /// for a plain target, or from the *bent* target pitch for a bend
  /// target. 0 when nothing was heard.
  @HiveField(4)
  double cents;

  /// Whether this counted as a hit for scoring — see
  /// `test_scoring.dart`'s `scoreTarget`.
  @HiveField(5)
  bool correct;

  bool get isBend => bendSemitones > 0;
}

/// Bumped when a change makes older scores not comparable. Version 1
/// (app v1.0) aimed bend targets at half their real depth.
const currentTestScoringVersion = 2;

/// One completed, scored run through a short sequence of target notes
/// for one skill node — test mode's record, as opposed to Practice
/// mode's ungraded, unsaved attempts. Stored in the `testAttempts` Hive
/// box. Every attempt is kept (not just the latest) so both the test
/// history shown on a node's page and the adaptive "what to practise
/// next" rule (`scheduling_service.dart`) have real history to read.
@HiveType(typeId: 8)
class TestAttempt extends HiveObject {
  TestAttempt({
    required this.id,
    required this.nodeId,
    required this.timestamp,
    required this.results,
    this.scoringVersion = currentTestScoringVersion,
  });

  @HiveField(0)
  String id;

  @HiveField(1)
  String nodeId;

  @HiveField(2)
  DateTime timestamp;

  @HiveField(3)
  List<TestNoteResult> results;

  /// Records saved before this field existed read back as version 1.
  @HiveField(4, defaultValue: 1)
  int scoringVersion;

  /// True for bending tests saved by v1.0, whose targets were wrong. Kept
  /// in the history, but never used to suggest what to practise.
  bool get hasWrongBendTargets =>
      scoringVersion < 2 && results.any((r) => r.isBend);

  /// Fraction of targets played correctly, 0.0-1.0.
  double get accuracy => results.isEmpty
      ? 0
      : results.where((r) => r.correct).length / results.length;

  /// How steady the notes that were actually heard were, 0.0 (wildly
  /// off) to 1.0 (dead on), based on how far off pitch they averaged.
  /// Targets that weren't heard at all don't count toward this — a
  /// missed note already hurts [accuracy]; it shouldn't also drag down
  /// steadiness for the notes that *were* played.
  double get steadiness {
    final heard = results.where((r) => r.heard).toList();
    if (heard.isEmpty) return 0;
    final averageAbsCents =
        heard.map((r) => r.cents.abs()).reduce((a, b) => a + b) /
        heard.length;
    // Dead on pitch (0 cents off) scores 1.0; 60+ cents off on average
    // (further than "noticeably off" in Practice mode's own feedback
    // tiers) scores 0.0, with a straight line between.
    return (1 - (averageAbsCents / 60)).clamp(0.0, 1.0);
  }

  /// One combined 0-100 number for a simple display score. Weighted
  /// toward accuracy — playing the right note matters more than how
  /// steady a wrong one was.
  int get scorePercent => ((accuracy * 0.7 + steadiness * 0.3) * 100).round();
}
