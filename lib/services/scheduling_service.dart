import '../data/content/skill_nodes_content.dart';
import '../data/harp/harp_config.dart';
import '../data/models/skill_node_progress.dart';
import '../data/models/test_attempt.dart';

/// A plain-language "what to practise next" suggestion, shown on the home
/// screen. This is always on — unlike the optional reminder notification,
/// the user doesn't choose whether to see it, only whether they act on it
/// (see the build brief: suggestion-only, reminder-only, or both are all
/// valid ways to use scheduling).
class PracticeSuggestion {
  const PracticeSuggestion({
    required this.nodeId,
    required this.title,
    required this.message,
    this.weakestBend,
  });

  final String nodeId;
  final String title;
  final String message;

  /// The bend that went worst in the last test, if a bend did.
  final TestNoteResult? weakestBend;
}

/// v0.1-v0.3's rule, and still what's used until test history exists
/// anywhere: practise the earliest unlocked node (by tree order) that
/// isn't completed yet.
///
/// **v0.4's adaptive rule** (used once at least one test attempt exists
/// anywhere — see [suggestNextPractice]): a simple, explainable
/// spaced-repetition idea. For each unlocked, not-yet-completed node,
/// compute a "due score":
/// - A node never tested yet scores 100 (maximally due) — always worth
///   trying once before revisiting something already tested.
/// - A node with a test attempt scores `(100 - mostRecentScorePercent)
///   + 2 points per day since that attempt`, capped at 100. A weaker
///   recent score makes it more due; so does simple staleness — not
///   having touched it in a while — even if the last score was good.
///
/// The node with the highest due score is suggested, ties broken by
/// tree order. When that node has a recent test attempt with at least
/// one missed note, the single weakest one is named in the message, so
/// the nudge is concrete rather than generic.
PracticeSuggestion? suggestNextPractice(
  List<SkillNodeProgress> allProgress, {
  List<TestAttempt> allTestAttempts = const [],
}) {
  final byId = {for (final p in allProgress) p.nodeId: p};
  final ordered = [...skillNodes]..sort((a, b) => a.order.compareTo(b.order));

  final candidates = <SkillNodeDef>[];
  for (final node in ordered) {
    final status = byId[node.id]?.status ?? SkillNodeStatus.locked;
    // Nothing after a locked topic is reachable yet.
    if (status == SkillNodeStatus.locked) break;
    if (status == SkillNodeStatus.completed) continue;
    candidates.add(node);
  }

  if (candidates.isEmpty) {
    // Every node completed.
    return const PracticeSuggestion(
      nodeId: 'positions-improvisation',
      title: 'All topics complete',
      message:
          "You've completed every topic — nice work. Keep sharpening bending "
          'accuracy and positions/improvisation, or revisit your notes for '
          'whichever topic felt hardest.',
    );
  }

  final usableAttempts = allTestAttempts
      .where((a) => !a.hasWrongBendTargets)
      .toList();

  if (usableAttempts.isEmpty) {
    final node = candidates.first;
    return _suggestionFor(node, byId[node.id]!.status, null);
  }

  final latestAttemptByNode = <String, TestAttempt>{};
  for (final attempt in usableAttempts) {
    final current = latestAttemptByNode[attempt.nodeId];
    if (current == null || attempt.timestamp.isAfter(current.timestamp)) {
      latestAttemptByNode[attempt.nodeId] = attempt;
    }
  }

  SkillNodeDef bestNode = candidates.first;
  TestAttempt? bestLatest = latestAttemptByNode[bestNode.id];
  double bestDueScore = _dueScore(bestLatest);

  for (final node in candidates.skip(1)) {
    final latest = latestAttemptByNode[node.id];
    final dueScore = _dueScore(latest);
    if (dueScore > bestDueScore) {
      bestDueScore = dueScore;
      bestNode = node;
      bestLatest = latest;
    }
  }

  return _suggestionFor(bestNode, byId[bestNode.id]!.status, bestLatest);
}

double _dueScore(TestAttempt? latest) {
  if (latest == null) return 100;
  final daysSince = DateTime.now().difference(latest.timestamp).inHours / 24;
  return ((100 - latest.scorePercent) + daysSince * 2).clamp(0, 100);
}

PracticeSuggestion _suggestionFor(
  SkillNodeDef node,
  SkillNodeStatus status,
  TestAttempt? latestAttempt,
) {
  final weakest = latestAttempt == null ? null : _weakestNote(latestAttempt);

  final String message;
  if (weakest != null) {
    message =
        'Keep going with "${node.title}" — in your last test, '
        '${_label(weakest)} needed the most work.';
  } else if (status == SkillNodeStatus.inProgress) {
    message =
        'Keep going with "${node.title}" — you have notes logged but '
        "haven't marked it complete yet.";
  } else {
    message =
        'Next up: "${node.title}". Open it to read the lesson and get started.';
  }

  return PracticeSuggestion(
    nodeId: node.id,
    title: node.title,
    message: message,
    weakestBend: weakest != null && weakest.isBend ? weakest : null,
  );
}

/// The single weakest missed target from [attempt], for a concrete nudge
/// — "not heard at all" ranks worse than "heard, but off pitch", and
/// among those heard, the one furthest off pitch is named.
TestNoteResult? _weakestNote(TestAttempt attempt) {
  final incorrect = attempt.results.where((r) => !r.correct).toList();
  if (incorrect.isEmpty) return null;

  incorrect.sort((a, b) {
    if (a.heard != b.heard) return a.heard ? 1 : -1;
    return b.cents.abs().compareTo(a.cents.abs());
  });

  return incorrect.first;
}

String _label(TestNoteResult note) => note.isBend
    ? 'hole ${note.hole} ${note.breath}, bent ${bendStepLabel(note.bendSemitones)},'
    : 'hole ${note.hole} ${note.breath}';
