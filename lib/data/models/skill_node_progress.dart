import 'package:hive_ce/hive.dart';

part 'skill_node_progress.g.dart';

/// Where the player is on one skill-tree node.
///
/// `locked` nodes aren't attempted yet because their prerequisite isn't
/// done; `available` means they can be started; `inProgress` means at
/// least one practice note has been logged against them; `completed`
/// means the player marked the node done (shown on the progress timeline).
@HiveType(typeId: 1)
enum SkillNodeStatus {
  @HiveField(0)
  locked,
  @HiveField(1)
  available,
  @HiveField(2)
  inProgress,
  @HiveField(3)
  completed,
}

/// Progress on one skill-tree node, stored one per node in the
/// `skillNodeProgress` Hive box, keyed by the node's id (see
/// `skill_nodes_content.dart` for the list of node ids).
@HiveType(typeId: 2)
class SkillNodeProgress extends HiveObject {
  SkillNodeProgress({
    required this.nodeId,
    this.status = SkillNodeStatus.locked,
    this.dateStarted,
    this.dateCompleted,
  });

  @HiveField(0)
  String nodeId;

  @HiveField(1)
  SkillNodeStatus status;

  @HiveField(2)
  DateTime? dateStarted;

  @HiveField(3)
  DateTime? dateCompleted;

  /// How long the node took from first start to completion, or null if
  /// either date is missing. Shown on the timeline when a stop is tapped.
  Duration? get timeTaken {
    if (dateStarted == null || dateCompleted == null) return null;
    return dateCompleted!.difference(dateStarted!);
  }
}
