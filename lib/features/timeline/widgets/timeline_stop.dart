import 'package:flutter/material.dart';

import '../../../data/models/skill_node_progress.dart';

class TimelineStop extends StatelessWidget {
  const TimelineStop({
    super.key,
    required this.order,
    required this.title,
    required this.status,
    required this.isLast,
    required this.onTap,
  });

  final int order;
  final String title;
  final SkillNodeStatus status;
  final bool isLast;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final (fillColor, icon) = switch (status) {
      SkillNodeStatus.completed => (colors.primary, Icons.check),
      SkillNodeStatus.inProgress => (colors.tertiary, Icons.autorenew),
      SkillNodeStatus.available => (
        colors.surfaceContainerHighest,
        Icons.circle_outlined,
      ),
      SkillNodeStatus.locked => (
        colors.surfaceContainerHighest,
        Icons.lock_outline,
      ),
    };
    final onFillColor =
        status == SkillNodeStatus.available || status == SkillNodeStatus.locked
        ? colors.onSurfaceVariant
        : colors.onPrimary;

    return InkWell(
      onTap: onTap,
      child: SizedBox(
        width: 96,
        child: Column(
          children: [
            Row(
              children: [
                Expanded(child: _connectorLine(order == 1, colors)),
                CircleAvatar(
                  radius: 22,
                  backgroundColor: fillColor,
                  child: Icon(icon, color: onFillColor),
                ),
                Expanded(child: _connectorLine(isLast, colors)),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              title,
              textAlign: TextAlign.center,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelSmall,
            ),
          ],
        ),
      ),
    );
  }

  Widget _connectorLine(bool hidden, ColorScheme colors) {
    return hidden
        ? const SizedBox(height: 2)
        : Container(height: 2, color: colors.outlineVariant);
  }
}
