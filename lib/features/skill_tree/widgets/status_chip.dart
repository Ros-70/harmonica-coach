import 'package:flutter/material.dart';

import '../../../data/models/skill_node_progress.dart';

class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.status});

  final SkillNodeStatus status;

  @override
  Widget build(BuildContext context) {
    final (label, icon) = switch (status) {
      SkillNodeStatus.locked => ('Locked', Icons.lock_outline),
      SkillNodeStatus.available => ('Not started', Icons.circle_outlined),
      SkillNodeStatus.inProgress => ('In progress', Icons.autorenew),
      SkillNodeStatus.completed => ('Completed', Icons.check_circle),
    };
    return Chip(avatar: Icon(icon, size: 18), label: Text(label));
  }
}
