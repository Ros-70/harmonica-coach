import 'package:flutter/material.dart';

/// One selectable color theme. The app's whole color scheme is derived
/// from [seedColor] via Material 3's `ColorScheme.fromSeed` (see
/// `theme.dart`), so picking a palette here is a single-color choice,
/// not a full theme to design.
class ColorPalette {
  const ColorPalette({
    required this.id,
    required this.name,
    required this.seedColor,
    Color? darkAccent,
    this.warmLiveColor = false,
  }) : darkAccent = darkAccent ?? seedColor;

  /// Stored in `AppSettings.colorPaletteId` — a stable id, not an index,
  /// so palettes can be reordered or added without remapping old values.
  final String id;

  final String name;
  final Color seedColor;

  /// The accent on dark backgrounds, where a deep [seedColor] would be too
  /// dim to read.
  final Color darkAccent;

  /// Whether the player's own live pitch is drawn in amber instead of blue,
  /// for palettes whose accent is itself bluish.
  final bool warmLiveColor;
}

/// The original warm brass/brown (a harmonica cover-plate color) plus a
/// handful of softer, pastel-leaning options for anyone who'd rather have
/// a lighter look.
const List<ColorPalette> colorPalettes = [
  ColorPalette(
    id: 'brass',
    name: 'Brass',
    seedColor: Color(0xFF8A5A3B),
    darkAccent: Color(0xFFF0B451),
  ),
  ColorPalette(id: 'lavender', name: 'Lavender', seedColor: Color(0xFFB39DDB)),
  ColorPalette(
    id: 'sky',
    name: 'Sky',
    seedColor: Color(0xFFA7D8E8),
    warmLiveColor: true,
  ),
  ColorPalette(
    id: 'mint',
    name: 'Mint',
    seedColor: Color(0xFFA8D8B9),
    warmLiveColor: true,
  ),
  ColorPalette(id: 'peach', name: 'Peach', seedColor: Color(0xFFFFC9A9)),
  ColorPalette(id: 'blush', name: 'Blush', seedColor: Color(0xFFF4A9B8)),
];

ColorPalette colorPaletteById(String id) {
  return colorPalettes.firstWhere(
    (p) => p.id == id,
    orElse: () => colorPalettes.first,
  );
}
