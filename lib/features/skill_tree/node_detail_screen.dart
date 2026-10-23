import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../app/providers.dart';
import '../../data/content/onboarding_tips.dart';
import '../../data/content/skill_nodes_content.dart';
import '../../data/models/content_item.dart';
import '../../data/models/skill_node_progress.dart';
import '../content/guided_filing_screen.dart';
import '../content/video_player_screen.dart';
import '../notes/add_note_sheet.dart';
import '../onboarding/tip_banner.dart';
import 'widgets/lesson_text.dart';
import 'widgets/status_chip.dart';

class NodeDetailScreen extends ConsumerWidget {
  const NodeDetailScreen({super.key, required this.nodeId});

  final String nodeId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final def = skillNodeById(nodeId);
    final progress = ref.watch(skillTreeProvider)[nodeId];
    final status = progress?.status ?? SkillNodeStatus.locked;
    final notes = ref.watch(notesForNodeProvider(nodeId));
    final videos = ref.watch(contentForNodeProvider(nodeId));
    final bodyStyle = Theme.of(context).textTheme.bodyLarge;

    return Scaffold(
      appBar: AppBar(title: Text(def.title)),
      body: status == SkillNodeStatus.locked
          ? _LockedBody(def: def)
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                TipBanner(nodeId: nodeId, message: onboardingTipFor(nodeId)),
                Row(
                  children: [
                    StatusChip(status: status),
                    const Spacer(),
                    if (status != SkillNodeStatus.completed)
                      FilledButton.icon(
                        onPressed: () => ref.read(skillTreeProvider.notifier).markCompleted(nodeId),
                        icon: const Icon(Icons.check),
                        label: const Text('Mark complete'),
                      )
                    else
                      OutlinedButton.icon(
                        onPressed: () => ref.read(skillTreeProvider.notifier).markIncomplete(nodeId),
                        icon: const Icon(Icons.undo),
                        label: const Text('Mark incomplete'),
                      ),
                  ],
                ),
                const SizedBox(height: 20),
                _Section(title: 'What it is', child: LessonText(def.whatItIs, style: bodyStyle)),
                _Section(title: 'Why it matters', child: LessonText(def.whyItMatters, style: bodyStyle)),
                _Section(title: 'How to practise', child: LessonText(def.howToPractise, style: bodyStyle)),
                _Section(title: 'Common mistakes', child: LessonText(def.commonMistakes, style: bodyStyle)),
                const Divider(height: 32),
                _VideosSection(nodeId: nodeId, videos: videos),
                const Divider(height: 32),
                Row(
                  children: [
                    Text('Practice notes', style: Theme.of(context).textTheme.titleMedium),
                    const Spacer(),
                    TextButton.icon(
                      onPressed: () => showAddNoteSheet(context, ref, nodeId),
                      icon: const Icon(Icons.add),
                      label: const Text('Add note'),
                    ),
                  ],
                ),
                if (notes.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 8),
                    child: Text('No notes yet for this node.'),
                  )
                else
                  ...notes.map(
                    (n) => ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: CircleAvatar(child: Text('${n.rating}')),
                      title: Text(n.text.isEmpty ? '(no text)' : n.text),
                      subtitle: Text(DateFormat.yMMMd().add_jm().format(n.timestamp)),
                    ),
                  ),
              ],
            ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 6),
          child,
        ],
      ),
    );
  }
}

/// Shows filed videos for this node as slots, not a blank page — an empty
/// "add a video for this" prompt rather than nothing (build brief, v0.2),
/// plus a gentle gap-driven nudge when there are none yet.
class _VideosSection extends StatelessWidget {
  const _VideosSection({required this.nodeId, required this.videos});

  final String nodeId;
  final List<ContentItem> videos;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text('Videos', style: Theme.of(context).textTheme.titleMedium),
            const Spacer(),
            TextButton.icon(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => GuidedFilingScreen(initialNodeId: nodeId)),
              ),
              icon: const Icon(Icons.add),
              label: const Text('Add a video'),
            ),
          ],
        ),
        if (videos.isEmpty)
          Card(
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            child: ListTile(
              leading: const Icon(Icons.video_library_outlined),
              title: const Text('No videos filed for this node yet'),
              subtitle: const Text('Tap "Add a video" to paste one you trust — nothing is added automatically.'),
            ),
          )
        else
          ...videos.map(
            (item) => Card(
              child: ListTile(
                leading: item.thumbnailUrl != null
                    ? Image.network(item.thumbnailUrl!, width: 56, errorBuilder: (_, _, _) => const Icon(Icons.movie))
                    : const Icon(Icons.movie),
                title: Text(item.title ?? '(no title fetched)'),
                subtitle: Text(item.channelName ?? item.level.name),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => VideoPlayerScreen(item: item)),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _LockedBody extends StatelessWidget {
  const _LockedBody({required this.def});

  final SkillNodeDef def;

  @override
  Widget build(BuildContext context) {
    final prereq = def.prerequisiteId != null ? skillNodeById(def.prerequisiteId!) : null;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.lock_outline, size: 48),
            const SizedBox(height: 16),
            Text(
              prereq == null
                  ? 'This node isn\'t unlocked yet.'
                  : 'Complete "${prereq.title}" first to unlock this node.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ],
        ),
      ),
    );
  }
}
