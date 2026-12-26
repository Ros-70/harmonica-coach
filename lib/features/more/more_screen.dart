import 'package:flutter/material.dart';

import '../../widgets/action_row.dart';
import '../care_guide/care_guide_screen.dart';
import '../content/video_library_screen.dart';
import '../glossary/glossary_screen.dart';
import '../help/help_screen.dart';
import '../notes/notes_screen.dart';
import '../settings/settings_screen.dart';

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    void open(Widget screen) =>
        Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));

    return Scaffold(
      appBar: AppBar(title: const Text('More')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          ActionRow(
            icon: Icons.edit_note,
            title: 'Practice notes',
            subtitle: "Everything you've written down",
            onTap: () => open(const NotesScreen()),
          ),
          ActionRow(
            icon: Icons.video_library_outlined,
            title: 'Video library',
            subtitle: "Every video you've saved, in one place",
            onTap: () => open(const VideoLibraryScreen()),
          ),
          ActionRow(
            icon: Icons.sort_by_alpha,
            title: 'Glossary',
            subtitle: 'Plain-language meanings of harmonica words',
            onTap: () => open(const GlossaryScreen()),
          ),
          ActionRow(
            icon: Icons.handyman_outlined,
            title: 'Harmonica care guide',
            subtitle: 'Holding, cleaning, storing and common problems',
            onTap: () => open(const CareGuideScreen()),
          ),
          ActionRow(
            icon: Icons.help_outline,
            title: 'Help',
            subtitle: 'How each screen works, and fixes for problems',
            onTap: () => open(const HelpScreen()),
          ),
          ActionRow(
            icon: Icons.tune,
            title: 'Settings',
            subtitle: 'Level, appearance, reminders and listening',
            onTap: () => open(const SettingsScreen()),
          ),
        ],
      ),
    );
  }
}
