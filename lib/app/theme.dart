import 'package:flutter/material.dart';

/// A small, warm palette — nothing fancy, just a consistent light and dark
/// theme so the "theme: light/dark/system" setting has something real to
/// switch between.
const _seedColor = Color(0xFF8A5A3B); // a harmonica-cover-plate brass/brown

ThemeData buildLightTheme() => ThemeData(
  useMaterial3: true,
  colorScheme: ColorScheme.fromSeed(seedColor: _seedColor, brightness: Brightness.light),
);

ThemeData buildDarkTheme() => ThemeData(
  useMaterial3: true,
  colorScheme: ColorScheme.fromSeed(seedColor: _seedColor, brightness: Brightness.dark),
);
