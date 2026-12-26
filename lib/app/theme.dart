import 'package:flutter/material.dart';

import 'color_palettes.dart';

/// Consistent shapes, spacing, type and colour across the whole app. The
/// accent comes from the palette chosen in Settings; the quiet blue-grey
/// surfaces behind it are the same for every palette.
const _cardRadius = 18.0;
const _buttonRadius = 14.0;

/// Colours for live sound, kept apart from the accent so "what you are
/// playing" never looks like "what you are aiming for".
class LiveColors extends ThemeExtension<LiveColors> {
  const LiveColors({required this.live, required this.onLive});

  final Color live;
  final Color onLive;

  static LiveColors of(BuildContext context) =>
      Theme.of(context).extension<LiveColors>()!;

  @override
  LiveColors copyWith({Color? live, Color? onLive}) =>
      LiveColors(live: live ?? this.live, onLive: onLive ?? this.onLive);

  @override
  LiveColors lerp(LiveColors? other, double t) => LiveColors(
    live: Color.lerp(live, other?.live, t)!,
    onLive: Color.lerp(onLive, other?.onLive, t)!,
  );
}

ThemeData buildLightTheme(ColorPalette palette) {
  final base = ColorScheme.fromSeed(seedColor: palette.seedColor);
  return _buildTheme(
    base.copyWith(
      surface: const Color(0xFFF4F6F7),
      onSurface: const Color(0xFF12181C),
      onSurfaceVariant: const Color(0xFF4A5760),
      surfaceContainerLow: Colors.white,
      surfaceContainer: Colors.white,
      surfaceContainerHigh: Colors.white,
      surfaceContainerHighest: const Color(0xFFE3E8EB),
      outline: const Color(0xFF6B7983),
      outlineVariant: const Color(0xFFCBD4D9),
      surfaceTint: Colors.transparent,
      secondaryContainer: const Color(0xFFE3E8EB),
      onSecondaryContainer: const Color(0xFF12181C),
    ),
    LiveColors(
      live: palette.warmLiveColor
          ? const Color(0xFF9A4F00)
          : const Color(0xFF0B6E8A),
      onLive: Colors.white,
    ),
  );
}

ThemeData buildDarkTheme(ColorPalette palette) {
  const ground = Color(0xFF101519);
  const raised = Color(0xFF27313A);
  final accent = palette.darkAccent;
  final base = ColorScheme.fromSeed(
    seedColor: palette.seedColor,
    brightness: Brightness.dark,
  );
  return _buildTheme(
    base.copyWith(
      surface: ground,
      onSurface: const Color(0xFFF1F4F5),
      onSurfaceVariant: const Color(0xFFA9B6BE),
      surfaceContainerLow: const Color(0xFF1A2127),
      surfaceContainer: const Color(0xFF1A2127),
      surfaceContainerHigh: const Color(0xFF1A2127),
      surfaceContainerHighest: raised,
      outline: const Color(0xFF7D8C96),
      outlineVariant: const Color(0xFF33404A),
      surfaceTint: Colors.transparent,
      primary: accent,
      onPrimary: ground,
      primaryContainer: Color.alphaBlend(accent.withValues(alpha: 0.2), ground),
      onPrimaryContainer: accent,
      secondaryContainer: raised,
      onSecondaryContainer: const Color(0xFFF1F4F5),
      error: const Color(0xFFFF9E8A),
      onError: ground,
    ),
    LiveColors(
      live: palette.warmLiveColor
          ? const Color(0xFFF0B451)
          : const Color(0xFF7FD3EA),
      onLive: ground,
    ),
  );
}

ThemeData _buildTheme(ColorScheme colorScheme, LiveColors liveColors) {
  return ThemeData(
    useMaterial3: true,
    fontFamily: 'Barlow',
    extensions: [liveColors],
    colorScheme: colorScheme,
    scaffoldBackgroundColor: colorScheme.surface,
    visualDensity: VisualDensity.comfortable,

    appBarTheme: AppBarTheme(
      backgroundColor: colorScheme.surface,
      foregroundColor: colorScheme.onSurface,
      centerTitle: false,
      elevation: 0,
      scrolledUnderElevation: 2,
      titleTextStyle: TextStyle(
        color: colorScheme.onSurface,
        fontFamily: 'Barlow',
        fontSize: 22,
        fontWeight: FontWeight.w600,
      ),
    ),

    cardTheme: CardThemeData(
      elevation: 0,
      color: colorScheme.surfaceContainerHigh,
      margin: const EdgeInsets.symmetric(vertical: 6),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(_cardRadius),
      ),
    ),

    chipTheme: ChipThemeData(
      backgroundColor: colorScheme.surfaceContainerHighest,
      labelStyle: TextStyle(
        fontFamily: 'Barlow',
        color: colorScheme.onSurfaceVariant,
        fontWeight: FontWeight.w600,
      ),
      side: BorderSide.none,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
    ),

    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(64, 48),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(_buttonRadius),
        ),
        textStyle: const TextStyle(
          fontFamily: 'Barlow',
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),

    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(64, 48),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        foregroundColor: colorScheme.onSurface,
        textStyle: const TextStyle(
          fontFamily: 'Barlow',
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(_buttonRadius),
        ),
        side: BorderSide(color: colorScheme.outlineVariant),
      ),
    ),

    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(_buttonRadius),
        ),
      ),
    ),

    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(_buttonRadius),
        borderSide: BorderSide.none,
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    ),

    listTileTheme: ListTileThemeData(
      iconColor: colorScheme.primary,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),

    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: colorScheme.surfaceContainer,
      indicatorColor: colorScheme.primaryContainer,
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          color: states.contains(WidgetState.selected)
              ? colorScheme.onPrimaryContainer
              : colorScheme.onSurfaceVariant,
        ),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => TextStyle(
          fontFamily: 'Barlow',
          fontSize: 12,
          fontWeight: states.contains(WidgetState.selected)
              ? FontWeight.w700
              : FontWeight.w500,
          color: states.contains(WidgetState.selected)
              ? colorScheme.primary
              : colorScheme.onSurfaceVariant,
        ),
      ),
    ),

    dividerTheme: DividerThemeData(color: colorScheme.outlineVariant),

    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(_buttonRadius),
      ),
    ),

    bottomSheetTheme: BottomSheetThemeData(
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      backgroundColor: colorScheme.surfaceContainerLow,
    ),

    sliderTheme: SliderThemeData(
      activeTrackColor: colorScheme.primary,
      thumbColor: colorScheme.primary,
    ),
  );
}
