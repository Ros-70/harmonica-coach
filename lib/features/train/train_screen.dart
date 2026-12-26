import 'package:flutter/material.dart';

import '../../widgets/action_row.dart';
import '../bend_trainer/bend_trainer_screen.dart';
import '../practice/practice_mode_screen.dart';

/// Everything that listens to you play, for Intermediate and up. (Beginner
/// has only Practice mode, so its Train tab opens that directly.)
class TrainScreen extends StatelessWidget {
  const TrainScreen({super.key});

  @override
  Widget build(BuildContext context) {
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
            subtitle: 'See your pitch slide towards any draw or blow bend',
            onTap: () => open(const BendTrainerScreen()),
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
