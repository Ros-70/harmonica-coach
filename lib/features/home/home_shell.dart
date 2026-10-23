import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../glossary/glossary_screen.dart';
import '../notes/notes_screen.dart';
import '../practice/practice_mode_screen.dart';
import '../settings/settings_screen.dart';
import '../skill_tree/node_detail_screen.dart';
import '../skill_tree/skill_tree_screen.dart';
import '../timeline/timeline_screen.dart';

/// The app's root navigation: a bottom nav bar across the five main
/// screens, with Glossary and Settings reachable from Home's app bar
/// (they're reference/config screens, not something you live in day to
/// day, so they don't need their own bottom-nav slot). Practice mode has
/// its own tab and is never locked — available from Orientation onward
/// per the build brief, and Orientation has no prerequisite.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  static const _tabs = [
    _HomeTab(),
    SkillTreeScreen(),
    TimelineScreen(),
    PracticeModeScreen(),
    NotesScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _index, children: _tabs),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.account_tree_outlined), selectedIcon: Icon(Icons.account_tree), label: 'Skill tree'),
          NavigationDestination(icon: Icon(Icons.timeline_outlined), selectedIcon: Icon(Icons.timeline), label: 'Timeline'),
          NavigationDestination(icon: Icon(Icons.mic_outlined), selectedIcon: Icon(Icons.mic), label: 'Practice'),
          NavigationDestination(icon: Icon(Icons.edit_note_outlined), selectedIcon: Icon(Icons.edit_note), label: 'Notes'),
        ],
      ),
    );
  }
}

class _HomeTab extends ConsumerWidget {
  const _HomeTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final suggestion = ref.watch(practiceSuggestionProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Harmonica Coach'),
        actions: [
          IconButton(
            icon: const Icon(Icons.menu_book_outlined),
            tooltip: 'Glossary',
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const GlossaryScreen())),
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            tooltip: 'Settings',
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SettingsScreen())),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (suggestion != null)
            Card(
              child: ListTile(
                leading: const Icon(Icons.north_east, size: 28),
                title: const Text('What to practise next'),
                subtitle: Text(suggestion.message),
                isThreeLine: true,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => NodeDetailScreen(nodeId: suggestion.nodeId)),
                ),
              ),
            ),
          const SizedBox(height: 8),
          Text(
            'Welcome. This app teaches 10-hole diatonic harmonica step by '
            'step, and — once you reach Practice mode — listens to you play '
            'and tells you how close you are. Everything stays on this '
            'phone; nothing is ever uploaded.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}
