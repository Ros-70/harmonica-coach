import 'package:flutter/material.dart';

import '../../../data/models/skill_node_progress.dart';

String statusLabel(SkillNodeStatus status) => switch (status) {
  SkillNodeStatus.locked => 'Locked',
  SkillNodeStatus.available => 'Not started',
  SkillNodeStatus.inProgress => 'In progress',
  SkillNodeStatus.completed => 'Completed',
};

IconData statusIcon(SkillNodeStatus status) => switch (status) {
  SkillNodeStatus.locked => Icons.lock_outline,
  SkillNodeStatus.available => Icons.circle_outlined,
  SkillNodeStatus.inProgress => Icons.autorenew,
  SkillNodeStatus.completed => Icons.check_circle,
};

class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.status});

  final SkillNodeStatus status;

  @override
  Widget build(BuildContext context) => Chip(
    avatar: Icon(statusIcon(status), size: 18),
    label: Text(statusLabel(status)),
  );
}
