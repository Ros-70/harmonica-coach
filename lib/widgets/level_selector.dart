import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app/providers.dart';
import '../data/models/app_settings.dart';

/// The Beginner / Intermediate / Advanced switch, with a line saying what
/// the chosen level shows.
class LevelSelector extends ConsumerWidget {
  const LevelSelector({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final level = ref.watch(settingsProvider).level;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: colors.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              for (final option in PlayerLevel.values)
                Expanded(
                  child: Semantics(
                    selected: option == level,
                    button: true,
                    child: Material(
                      color: option == level
                          ? colors.primary
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () => ref
                            .read(settingsProvider.notifier)
                            .setLevel(option),
                        child: Container(
                          height: 48,
                          alignment: Alignment.center,
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              levelName(option),
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: option == level
                                    ? colors.onPrimary
                                    : colors.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          switch (level) {
            PlayerLevel.beginner =>
              'Lessons, practice and tests, step by step.',
            PlayerLevel.intermediate =>
              'Everything in Beginner, plus the live bend trainer.',
            PlayerLevel.advanced =>
              'Everything in Intermediate, plus a choice of listening method '
                  'in Settings. Overblows, chords and octaves come next.',
          },
          style: theme.textTheme.bodyMedium?.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

String levelName(PlayerLevel level) => switch (level) {
  PlayerLevel.beginner => 'Beginner',
  PlayerLevel.intermediate => 'Intermediate',
  PlayerLevel.advanced => 'Advanced',
};
