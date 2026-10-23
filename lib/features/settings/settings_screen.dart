import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../data/harp/c_key_harp.dart';
import '../../data/models/app_settings.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);
    final notificationService = ref.read(notificationServiceProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          const _SectionHeader('Harmonica'),
          ListTile(
            title: const Text('Harp key'),
            subtitle: Text(cKeyHarp.displayName),
            trailing: DropdownButton<String>(
              value: settings.harpKey,
              items: availableHarpConfigs
                  .map((c) => DropdownMenuItem(value: c.key, child: Text(c.key)))
                  .toList(),
              // Only "C" exists today, so this is disabled in effect, but
              // the control is wired up for when a second key is added.
              onChanged: availableHarpConfigs.length > 1 ? (_) {} : null,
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
                RadioListTile(title: Text('Light'), value: AppThemeMode.light),
                RadioListTile(title: Text('Dark'), value: AppThemeMode.dark),
                RadioListTile(title: Text('Match system'), value: AppThemeMode.system),
              ],
            ),
          ),
          const Divider(),
          const _SectionHeader('Reminders'),
          SwitchListTile(
            title: const Text('Daily practice reminder'),
            subtitle: Text(settings.remindersEnabled
                ? 'On — ${_formatTime(settings.reminderHour, settings.reminderMinute)} daily'
                : 'Off — the "practise next" suggestion on Home is always shown either way'),
            value: settings.remindersEnabled,
            onChanged: (value) async {
              if (value) {
                final granted = await notificationService.requestPermission();
                if (!granted) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Notification permission was not granted.')),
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
            subtitle: Text(_formatTime(settings.reminderHour, settings.reminderMinute)),
            enabled: settings.remindersEnabled,
            trailing: const Icon(Icons.schedule),
            onTap: !settings.remindersEnabled
                ? null
                : () async {
                    final picked = await showTimePicker(
                      context: context,
                      initialTime: TimeOfDay(hour: settings.reminderHour, minute: settings.reminderMinute),
                    );
                    if (picked != null) {
                      notifier.setReminderTime(picked.hour, picked.minute);
                      await notificationService.scheduleDailyReminder(hour: picked.hour, minute: picked.minute);
                    }
                  },
          ),
          const Divider(),
          const _SectionHeader('Practice feedback'),
          SwitchListTile(
            title: const Text('Show technical reading (cents)'),
            subtitle: const Text('Plain-language feedback is always shown; this adds the precise number alongside it.'),
            value: settings.showTechnicalFeedback,
            onChanged: notifier.setShowTechnicalFeedback,
          ),
        ],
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
      child: Text(text, style: Theme.of(context).textTheme.labelLarge?.copyWith(color: Theme.of(context).colorScheme.primary)),
    );
  }
}
