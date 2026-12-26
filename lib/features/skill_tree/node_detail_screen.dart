import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../data/content/node_test_notes.dart';
import '../../data/content/onboarding_tips.dart';
import '../../data/content/skill_nodes_content.dart';
import '../../data/models/app_settings.dart';
import '../../data/models/content_item.dart';
import '../../data/models/skill_node_progress.dart';
import '../../data/models/test_attempt.dart';
import '../../widgets/action_row.dart';
import '../bend_trainer/bend_trainer_screen.dart';
import '../content/guided_filing_screen.dart';
import '../content/widgets/video_item_tile.dart';
import '../notes/add_note_sheet.dart';
import '../notes/widgets/note_list_tile.dart';
import '../onboarding/tip_banner.dart';
import '../test_mode/test_mode_screen.dart';
import '../test_mode/widgets/test_history_tile.dart';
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
    final testAttempts = ref.watch(testAttemptsForNodeProvider(nodeId));
    final orientationCompleted =
        ref.watch(skillTreeProvider)['orientation']?.status ==
        SkillNodeStatus.completed;
    final bodyStyle = Theme.of(context).textTheme.bodyLarge;

    return Scaffold(
      appBar: AppBar(title: Text(def.title)),
      body: SafeArea(
        top: false,
        child: status == SkillNodeStatus.locked
            ? _LockedBody(def: def)
            : ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  TipBanner(nodeId: nodeId, message: onboardingTipFor(nodeId)),
                  SizedBox(
                    width: double.infinity,
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 12,
                      runSpacing: 8,
                      children: [
                        StatusChip(status: status),
                        if (status != SkillNodeStatus.completed)
                          FilledButton.icon(
                            onPressed: () => ref
                                .read(skillTreeProvider.notifier)
                                .markCompleted(nodeId),
                            icon: const Icon(Icons.check),
                            label: const Text('Mark complete'),
                          )
                        else
                          OutlinedButton.icon(
                            onPressed: () => ref
                                .read(skillTreeProvider.notifier)
                                .markIncomplete(nodeId),
                            icon: const Icon(Icons.undo),
                            label: const Text('Mark incomplete'),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  _Section(
                    title: 'What it is',
                    child: LessonText(def.whatItIs, style: bodyStyle),
                  ),
                  _Section(
                    title: 'Why it matters',
                    child: LessonText(def.whyItMatters, style: bodyStyle),
                  ),
                  _Section(
                    title: 'How to practise',
                    child: LessonText(def.howToPractise, style: bodyStyle),
                  ),
                  _Section(
                    title: 'Common mistakes',
                    child: LessonText(def.commonMistakes, style: bodyStyle),
                  ),
                  if (nodeId == 'bending' &&
                      ref.watch(settingsProvider).level >=
                          PlayerLevel.intermediate)
                    ActionRow(
                      icon: Icons.show_chart,
                      title: 'Bend trainer',
                      subtitle: 'Watch your pitch slide to the target',
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const BendTrainerScreen(),
                        ),
                      ),
                    ),
                  const Divider(height: 32),
                  _VideosSection(nodeId: nodeId, videos: videos),
                  if (nodeTestTargets.containsKey(nodeId)) ...[
                    const Divider(height: 32),
                    _TestSection(
                      nodeId: nodeId,
                      orientationCompleted: orientationCompleted,
                      attempts: testAttempts,
                    ),
                  ],
                  const Divider(height: 32),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Practice notes',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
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
                      child: Text('No notes yet for this topic.'),
                    )
                  else
                    ...notes.map((n) => NoteListTile(note: n)),
                ],
              ),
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
            Expanded(
              child: Text(
                'Videos',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            TextButton.icon(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => GuidedFilingScreen(initialNodeId: nodeId),
                ),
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
              title: const Text('No videos saved for this topic yet'),
              subtitle: const Text(
                'Tap "Add a video" to paste one you trust — nothing is added automatically.',
              ),
            ),
          )
        else
          ...videos.map((item) => VideoItemTile(item: item)),
      ],
    );
  }
}

/// Test mode (v0.4) for this node: either a note that it unlocks once
/// Orientation & Anatomy is completed (per the build brief), or the
/// "Take a test" entry point plus past attempts, newest first.
class _TestSection extends StatelessWidget {
  const _TestSection({
    required this.nodeId,
    required this.orientationCompleted,
    required this.attempts,
  });

  final String nodeId;
  final bool orientationCompleted;
  final List<TestAttempt> attempts;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Test mode',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            if (orientationCompleted)
              TextButton.icon(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => TestModeScreen(nodeId: nodeId),
                  ),
                ),
                icon: const Icon(Icons.quiz_outlined),
                label: const Text('Take a test'),
              ),
          ],
        ),
        if (!orientationCompleted)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 4),
            child: Text(
              'Complete "Orientation & Anatomy" first to unlock test mode — '
              'a short, scored version of practice, saved so you can see '
              'your progress over time.',
            ),
          )
        else if (attempts.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 4),
            child: Text("You haven't taken a test on this topic yet."),
          )
        else
          ...attempts.take(5).map((a) => TestHistoryTile(attempt: a)),
      ],
    );
  }
}

class _LockedBody extends StatelessWidget {
  const _LockedBody({required this.def});

  final SkillNodeDef def;

  @override
  Widget build(BuildContext context) {
    final prereq = def.prerequisiteId != null
        ? skillNodeById(def.prerequisiteId!)
        : null;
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
                  ? 'This topic isn\'t unlocked yet.'
                  : 'Complete "${prereq.title}" first to unlock this topic.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ],
        ),
      ),
    );
  }
}
