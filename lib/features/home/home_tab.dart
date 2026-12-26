import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../data/harp/c_key_harp.dart';
import '../../data/harp/harp_config.dart';
import '../../data/models/app_settings.dart';
import '../../services/scheduling_service.dart';
import '../../widgets/action_row.dart';
import '../../widgets/level_selector.dart';
import '../bend_trainer/bend_trainer_screen.dart';
import '../free_play/free_play_screen.dart';
import '../practice/practice_mode_screen.dart';
import '../settings/settings_screen.dart';
import '../skill_tree/node_detail_screen.dart';
import 'home_shell.dart';

class HomeTab extends ConsumerWidget {
  const HomeTab({super.key, required this.onShow});

  final void Function(HomeSection section) onShow;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final suggestion = ref.watch(practiceSuggestionProvider);
    final level = ref.watch(settingsProvider).level;
    final hasTrainer = level >= PlayerLevel.intermediate;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Harmonica Coach'),
        actions: [
          IconButton(
            icon: const Icon(Icons.tune),
            tooltip: 'Settings',
            onPressed: () => _open(context, const SettingsScreen()),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          const LevelSelector(),
          const SizedBox(height: 16),
          if (suggestion != null)
            _NextUp(suggestion: suggestion, offerTrainer: hasTrainer),
          const SizedBox(height: 8),
          if (hasTrainer)
            ActionRow(
              icon: Icons.show_chart,
              title: 'Bend trainer',
              subtitle: 'Watch your pitch slide to the target',
              onTap: () => _open(context, const BendTrainerScreen()),
            ),
          if (level >= PlayerLevel.advanced)
            ActionRow(
              icon: Icons.graphic_eq,
              title: 'Free play',
              subtitle: 'Play anything and see it named',
              onTap: () => _open(context, const FreePlayScreen()),
            ),
          ActionRow(
            icon: Icons.mic_none,
            title: 'Practise a note',
            subtitle: 'Play any note and hear how close you were',
            onTap: () => hasTrainer
                ? _open(context, const PracticeModeScreen())
                : onShow(HomeSection.train),
          ),
          ActionRow(
            icon: Icons.menu_book_outlined,
            title: 'Lessons and tests',
            subtitle: 'Six topics, from first notes to improvising',
            onTap: () => onShow(HomeSection.lessons),
          ),
        ],
      ),
    );
  }
}

void _open(BuildContext context, Widget screen) =>
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));

class _NextUp extends StatelessWidget {
  const _NextUp({required this.suggestion, required this.offerTrainer});

  final PracticeSuggestion suggestion;
  final bool offerTrainer;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final useTrainer = offerTrainer && suggestion.nodeId == 'bending';
    final lesson = NodeDetailScreen(nodeId: suggestion.nodeId);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('What to practise next', style: muted),
            const SizedBox(height: 8),
            Text(
              suggestion.title,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(suggestion.message, style: muted),
            const SizedBox(height: 16),
            if (useTrainer) ...[
              FilledButton.icon(
                onPressed: () => _open(
                  context,
                  BendTrainerScreen(initialTarget: _bendToWorkOn),
                ),
                icon: const Icon(Icons.show_chart),
                label: const Text('Open bend trainer'),
              ),
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: () => _open(context, lesson),
                child: const Text('Open lesson'),
              ),
            ] else
              FilledButton(
                onPressed: () => _open(context, lesson),
                child: const Text('Open lesson'),
              ),
          ],
        ),
      ),
    );
  }

  HarpNote? get _bendToWorkOn {
    final weakest = suggestion.weakestBend;
    if (weakest == null) return null;
    return cKeyHarp.bends.firstWhere(
      (n) =>
          n.tone.hole == weakest.hole &&
          n.tone.breath.name == weakest.breath &&
          n.bendSemitones == weakest.bendSemitones,
    );
  }
}
