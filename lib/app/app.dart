import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/app_settings.dart';
import '../features/home/home_shell.dart';
import 'color_palettes.dart';
import 'providers.dart';
import 'theme.dart';

class HarmonicaCoachApp extends ConsumerWidget {
  const HarmonicaCoachApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final seedColor = colorPaletteById(settings.colorPaletteId).seedColor;

    return MaterialApp(
      title: 'Harmonica Coach',
      debugShowCheckedModeBanner: false,
      theme: buildLightTheme(seedColor),
      darkTheme: buildDarkTheme(seedColor),
      themeMode: switch (settings.themeMode) {
        AppThemeMode.light => ThemeMode.light,
        AppThemeMode.dark => ThemeMode.dark,
        AppThemeMode.system => ThemeMode.system,
      },
      // Applies the user's font-size preference app-wide. (Bottom-edge
      // safe-area handling for the Android gesture/button bar is done
      // per-screen, not here — the bottom-nav shell already handles its
      // own via NavigationBar, and wrapping everything in one more
      // SafeArea here would double that padding and leave a gap below
      // it. See the SafeArea on each pushed screen's Scaffold body and
      // on each bottom sheet's content instead.)
      builder: (context, child) {
        final mediaQuery = MediaQuery.of(context);
        return MediaQuery(
          data: mediaQuery.copyWith(
            textScaler: TextScaler.linear(settings.fontScale),
          ),
          child: child!,
        );
      },
      home: const HomeShell(),
    );
  }
}
