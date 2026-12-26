import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/color_palettes.dart';
import '../../app/providers.dart';
import '../../data/harp/c_key_harp.dart';
import '../../data/models/app_settings.dart';
import '../../widgets/level_selector.dart';
import '../care_guide/care_guide_screen.dart';
import '../help/help_screen.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);
    final notificationService = ref.read(notificationServiceProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: SafeArea(
        top: false,
        child: ListView(
          children: [
            const _SectionHeader('Level'),
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: LevelSelector(),
            ),
            const Divider(),
            const _SectionHeader('Harmonica'),
            ListTile(
              title: const Text('Harp key'),
              subtitle: Text(cKeyHarp.displayName),
              trailing: DropdownButton<String>(
                value: settings.harpKey,
                items: availableHarpConfigs
                    .map(
                      (c) => DropdownMenuItem(value: c.key, child: Text(c.key)),
                    )
                    .toList(),
                // Only "C" exists today, so this is disabled in effect, but
                // the control is wired up for when a second key is added.
                onChanged: availableHarpConfigs.length > 1 ? (_) {} : null,
              ),
            ),
            ListTile(
              title: const Text('Harmonica care guide'),
              subtitle: const Text(
                'Construction, holding, cleaning, storing, common issues',
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const CareGuideScreen()),
              ),
            ),
            const Divider(),
            const _SectionHeader('Appearance'),
            RadioGroup<AppThemeMode>(
              groupValue: settings.themeMode,
              onChanged: (mode) {
                if (mode != null) notifier.setThemeMode(mode);
              },
              child: Column(
                children: const [
                  RadioListTile(
                    title: Text('Light'),
                    value: AppThemeMode.light,
                  ),
                  RadioListTile(title: Text('Dark'), value: AppThemeMode.dark),
                  RadioListTile(
                    title: Text('Match system'),
                    value: AppThemeMode.system,
                  ),
                ],
              ),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: Text(
                'Color',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Wrap(
                spacing: 12,
                runSpacing: 12,
                children: colorPalettes.map((palette) {
                  final selected = palette.id == settings.colorPaletteId;
                  return InkWell(
                    onTap: () => notifier.setColorPalette(palette.id),
                    borderRadius: BorderRadius.circular(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: palette.seedColor,
                            shape: BoxShape.circle,
                            border: selected
                                ? Border.all(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurface,
                                    width: 3,
                                  )
                                : null,
                          ),
                          child: selected
                              ? const Icon(Icons.check, color: Colors.white)
                              : null,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          palette.name,
                          style: Theme.of(context).textTheme.labelSmall,
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
              child: Text(
                'Text size: ${(settings.fontScale * 100).round()}%',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Slider(
                value: settings.fontScale,
                min: 0.85,
                max: 1.3,
                divisions: 9,
                label: '${(settings.fontScale * 100).round()}%',
                onChanged: notifier.setFontScale,
              ),
            ),
            const Divider(),
            const _SectionHeader('Reminders'),
            SwitchListTile(
              title: const Text('Daily practice reminder'),
              subtitle: Text(
                settings.remindersEnabled
                    ? 'On — ${_formatTime(settings.reminderHour, settings.reminderMinute)} daily'
                    : 'Off — the "practise next" suggestion on Home is always shown either way',
              ),
              value: settings.remindersEnabled,
              onChanged: (value) async {
                if (value) {
                  final granted = await notificationService.requestPermission();
                  if (!granted) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Notification permission was not granted.',
                          ),
                        ),
                      );
                    }
                    return;
                  }
                  await notificationService.scheduleDailyReminder(
                    hour: settings.reminderHour,
                    minute: settings.reminderMinute,
                  );
                } else {
                  await notificationService.cancelReminder();
                }
                notifier.setRemindersEnabled(value);
              },
            ),
            ListTile(
              title: const Text('Reminder time'),
              subtitle: Text(
                _formatTime(settings.reminderHour, settings.reminderMinute),
              ),
              enabled: settings.remindersEnabled,
              trailing: const Icon(Icons.schedule),
              onTap: !settings.remindersEnabled
                  ? null
                  : () async {
                      final picked = await showTimePicker(
                        context: context,
                        initialTime: TimeOfDay(
                          hour: settings.reminderHour,
                          minute: settings.reminderMinute,
                        ),
                      );
                      if (picked != null) {
                        notifier.setReminderTime(picked.hour, picked.minute);
                        await notificationService.scheduleDailyReminder(
                          hour: picked.hour,
                          minute: picked.minute,
                        );
                      }
                    },
            ),
            const Divider(),
            const _SectionHeader('Practice feedback'),
            SwitchListTile(
              title: const Text('Show technical reading (cents)'),
              subtitle: const Text(
                'Plain-language feedback is always shown; this adds the precise number alongside it.',
              ),
              value: settings.showTechnicalFeedback,
              onChanged: notifier.setShowTechnicalFeedback,
            ),
            if (settings.level >= PlayerLevel.advanced) ...[
              const Divider(),
              const _SectionHeader('Listening method'),
              RadioGroup<PitchAlgorithm>(
                groupValue: settings.pitchAlgorithm,
                onChanged: (method) {
                  if (method != null) notifier.setPitchAlgorithm(method);
                },
                child: const Column(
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
              ),
            ],
            const Divider(),
            const _SectionHeader('Help'),
            ListTile(
              title: const Text('Help'),
              subtitle: const Text(
                'How each screen and mode works, permissions, troubleshooting',
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.of(context)
                  .push(MaterialPageRoute(builder: (_) => const HelpScreen())),
            ),
          ],
        ),
      ),
    );
  }

  String _formatTime(int hour, int minute) {
    final period = hour >= 12 ? 'PM' : 'AM';
    final displayHour = hour % 12 == 0 ? 12 : hour % 12;
    return '$displayHour:${minute.toString().padLeft(2, '0')} $period';
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Text(
        text,
        style: Theme.of(context).textTheme.labelLarge
            ?.copyWith(color: Theme.of(context).colorScheme.primary),
      ),
    );
  }
}
