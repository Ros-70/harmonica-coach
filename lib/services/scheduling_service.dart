import '../data/content/skill_nodes_content.dart';
import '../data/models/skill_node_progress.dart';

/// A plain-language "what to practise next" suggestion, shown on the home
/// screen. This is always on — unlike the optional reminder notification,
/// the user doesn't choose whether to see it, only whether they act on it
/// (see the build brief: suggestion-only, reminder-only, or both are all
/// valid ways to use scheduling).
///
/// The rule is deliberately simple for v0.1-v0.3: practise the earliest
/// node (by tree order) that isn't completed yet. v0.4's adaptive
/// scheduling will replace this with a rule that also weighs individual
/// note scores — this function is the single place that will change.
class PracticeSuggestion {
  const PracticeSuggestion({
    required this.nodeId,
    required this.title,
    required this.message,
  });

  final String nodeId;
  final String title;
  final String message;
}

PracticeSuggestion? suggestNextPractice(List<SkillNodeProgress> allProgress) {
  final byId = {for (final p in allProgress) p.nodeId: p};
  final ordered = [...skillNodes]..sort((a, b) => a.order.compareTo(b.order));

  for (final node in ordered) {
    final progress = byId[node.id];
    final status = progress?.status ?? SkillNodeStatus.locked;
    if (status == SkillNodeStatus.completed) continue;
    if (status == SkillNodeStatus.locked) {
      break; // nothing after this is reachable yet
    }
    return PracticeSuggestion(
      nodeId: node.id,
      title: node.title,
      message: status == SkillNodeStatus.inProgress
          ? 'Keep going with "${node.title}" — you have notes logged but haven\'t marked it complete yet.'
          : 'Next up: "${node.title}". Open it to read the lesson and get started.',
    );
  }

  // Every node completed.
  return const PracticeSuggestion(
    nodeId: 'positions-improvisation',
    title: 'All nodes complete',
    message:
        "You've completed every node — nice work. Keep sharpening bending "
        'accuracy and positions/improvisation, or revisit your notes for '
        'whichever node felt hardest.',
  );
}
