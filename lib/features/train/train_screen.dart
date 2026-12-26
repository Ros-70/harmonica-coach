import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../data/models/app_settings.dart';
import '../../widgets/action_row.dart';
import '../bend_trainer/bend_trainer_screen.dart';
import '../free_play/free_play_screen.dart';
import '../practice/practice_mode_screen.dart';

/// Everything that listens to you play, for Intermediate and up. (Beginner
/// has only Practice mode, so its Train tab opens that directly.)
class TrainScreen extends ConsumerWidget {
  const TrainScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final advanced = ref.watch(settingsProvider).level >= PlayerLevel.advanced;
    void open(Widget screen) =>
        Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));

    return Scaffold(
      appBar: AppBar(title: const Text('Train')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          ActionRow(
            icon: Icons.show_chart,
            title: 'Bend trainer',
            subtitle: advanced
                ? 'Aim for any bend, overblow or overdraw'
                : 'See your pitch slide towards any draw or blow bend',
            onTap: () => open(const BendTrainerScreen()),
          ),
          if (advanced)
            ActionRow(
              icon: Icons.graphic_eq,
              title: 'Free play',
              subtitle: 'Play anything: notes, chords and octaves are named',
              onTap: () => open(const FreePlayScreen()),
            ),
          ActionRow(
            icon: Icons.mic_none,
            title: 'Practice mode',
            subtitle: 'Check a plain note, as often as you like',
            onTap: () => open(const PracticeModeScreen()),
          ),
        ],
      ),
    );
  }
}
