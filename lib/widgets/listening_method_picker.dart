import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app/providers.dart';
import '../data/models/app_settings.dart';

String listeningMethodName(PitchAlgorithm method) => switch (method) {
  PitchAlgorithm.hybrid => 'Hybrid',
  PitchAlgorithm.yin => 'YIN',
  PitchAlgorithm.mpm => 'MPM',
};

/// The YIN / MPM / Hybrid choice (Advanced level).
class ListeningMethodPicker extends ConsumerWidget {
  const ListeningMethodPicker({super.key, this.onPicked});

  final VoidCallback? onPicked;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return RadioGroup<PitchAlgorithm>(
      groupValue: ref.watch(settingsProvider).pitchAlgorithm,
      onChanged: (method) {
        if (method == null) return;
        ref.read(settingsProvider.notifier).setPitchAlgorithm(method);
        onPicked?.call();
      },
      child: const Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          RadioListTile(
            title: Text('Hybrid (recommended)'),
            subtitle: Text(
              'Uses both methods below and settles any disagreement',
            ),
            value: PitchAlgorithm.hybrid,
          ),
          RadioListTile(
            title: Text('YIN'),
            subtitle: Text('Steady on long, held notes'),
            value: PitchAlgorithm.yin,
          ),
          RadioListTile(
            title: Text('MPM'),
            subtitle: Text('Quick to catch the start of a note'),
            value: PitchAlgorithm.mpm,
          ),
        ],
      ),
    );
  }
}
