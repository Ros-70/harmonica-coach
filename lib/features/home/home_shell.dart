import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../data/models/app_settings.dart';
import '../more/more_screen.dart';
import '../practice/practice_mode_screen.dart';
import '../skill_tree/skill_tree_screen.dart';
import '../timeline/timeline_screen.dart';
import '../train/train_screen.dart';
import 'home_tab.dart';

enum HomeSection { home, lessons, train, progress, more }

/// The app's root navigation. The same five sections at every level; what
/// "Train" offers grows with the level.
class HomeShell extends ConsumerStatefulWidget {
  const HomeShell({super.key});

  @override
  ConsumerState<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends ConsumerState<HomeShell> {
  HomeSection _section = HomeSection.home;

  void _show(HomeSection section) => setState(() => _section = section);

  @override
  Widget build(BuildContext context) {
    final level = ref.watch(settingsProvider).level;

    return Scaffold(
      body: IndexedStack(
        index: _section.index,
        children: [
          HomeTab(onShow: _show),
          const SkillTreeScreen(),
          level >= PlayerLevel.intermediate
              ? const TrainScreen()
              : const PracticeModeScreen(),
          const TimelineScreen(),
          const MoreScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _section.index,
        onDestinationSelected: (i) => _show(HomeSection.values[i]),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            selectedIcon: Icon(Icons.menu_book),
            label: 'Lessons',
          ),
          NavigationDestination(
            icon: Icon(Icons.mic_none),
            selectedIcon: Icon(Icons.mic),
            label: 'Train',
          ),
          NavigationDestination(icon: Icon(Icons.timeline), label: 'Progress'),
          NavigationDestination(icon: Icon(Icons.menu), label: 'More'),
        ],
      ),
    );
  }
}
