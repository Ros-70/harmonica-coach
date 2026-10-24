import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../app/providers.dart';
import '../../data/content/skill_nodes_content.dart';
import '../../data/models/skill_node_progress.dart';
import 'widgets/timeline_stop.dart';

/// A horizontal roadmap, one stop per skill node, filled in as nodes are
/// completed. Tapping a stop shows date started, date completed and time
/// taken (per the build brief).
class TimelineScreen extends ConsumerWidget {
  const TimelineScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progressById = ref.watch(skillTreeProvider);
    final ordered = [...skillNodes]..sort((a, b) => a.order.compareTo(b.order));

    return Scaffold(
      appBar: AppBar(title: const Text('Progress timeline')),
      body: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final node in ordered)
              TimelineStop(
                order: node.order,
                title: node.title,
                status: progressById[node.id]?.status ?? SkillNodeStatus.locked,
                isLast: node.order == ordered.length,
                onTap: () =>
                    _showStopDetail(context, node, progressById[node.id]),
              ),
          ],
        ),
      ),
    );
  }

  void _showStopDetail(
    BuildContext context,
    SkillNodeDef node,
    SkillNodeProgress? progress,
  ) {
    final dateFormat = DateFormat.yMMMd();
    final started = progress?.dateStarted;
    final completed = progress?.dateCompleted;
    final timeTaken = progress?.timeTaken;

    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                node.title,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 12),
              _row(
                'Date started',
                started != null
                    ? dateFormat.format(started)
                    : 'Not started yet',
              ),
              _row(
                'Date completed',
                completed != null
                    ? dateFormat.format(completed)
                    : 'Not completed yet',
              ),
              _row(
                'Time taken',
                timeTaken != null ? _formatDuration(timeTaken) : '—',
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _row(String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      children: [
        Expanded(child: Text(label)),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
      ],
    ),
  );

  String _formatDuration(Duration d) {
    if (d.inDays >= 1) return '${d.inDays} day${d.inDays == 1 ? '' : 's'}';
    if (d.inHours >= 1) return '${d.inHours} hour${d.inHours == 1 ? '' : 's'}';
    return 'Less than an hour';
  }
}
