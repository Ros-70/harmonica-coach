import 'package:flutter/material.dart';

/// A representative icon per skill node, purely cosmetic — makes the
/// skill tree and timeline easier to scan at a glance than a row of
/// identical numbered circles.
IconData skillNodeIcon(String nodeId) {
  switch (nodeId) {
    case 'orientation':
      return Icons.explore_outlined;
    case 'clean-single-notes':
      return Icons.filter_center_focus;
    case 'simple-melodies':
      return Icons.queue_music_outlined;
    case 'tongue-blocking':
      return Icons.compare_arrows;
    case 'bending':
      return Icons.show_chart;
    case 'positions-improvisation':
      return Icons.auto_awesome_outlined;
    default:
      return Icons.music_note_outlined;
  }
}
