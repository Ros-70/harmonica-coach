import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../data/content/skill_nodes_content.dart';
import '../../data/models/skill_node_progress.dart';
import 'node_detail_screen.dart';
import 'widgets/status_chip.dart';

class SkillTreeScreen extends ConsumerWidget {
  const SkillTreeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progressById = ref.watch(skillTreeProvider);
    final ordered = [...skillNodes]..sort((a, b) => a.order.compareTo(b.order));

    return Scaffold(
      appBar: AppBar(title: const Text('Skill tree')),
      body: ListView.separated(
        padding: const EdgeInsets.all(12),
        itemCount: ordered.length,
        separatorBuilder: (_, _) => const SizedBox(height: 8),
        itemBuilder: (context, index) {
          final node = ordered[index];
          final status = progressById[node.id]?.status ?? SkillNodeStatus.locked;
          final locked = status == SkillNodeStatus.locked;
          return Card(
            child: ListTile(
              leading: CircleAvatar(child: Text('${node.order}')),
              title: Text(node.title),
              subtitle: Text(locked ? 'Locked' : _subtitleFor(node)),
              trailing: StatusChip(status: status),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => NodeDetailScreen(nodeId: node.id)),
              ),
            ),
          );
        },
      ),
    );
  }

  String _subtitleFor(SkillNodeDef node) {
    final firstSentence = node.whatItIs
        .split('. ')
        .first
        .replaceAllMapped(RegExp(r'\[\[(.*?)::.*?\]\]'), (m) => m.group(1)!);
    return '$firstSentence.';
  }
}
