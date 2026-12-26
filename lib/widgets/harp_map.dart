import 'package:flutter/material.dart';

import '../app/theme.dart';
import '../data/harp/harp_config.dart';

/// The harmonica as a picture: hole numbers across the middle, blow notes
/// above and draw notes below, with each hole's bends stacked outwards.
class HarpMap extends StatelessWidget {
  const HarpMap({
    super.key,
    required this.harp,
    this.playing = const {},
    this.showOverbends = false,
    this.target,
    this.onTap,
  });

  final HarpConfig harp;

  /// Lit up as sounding now.
  final Set<HarpNote> playing;

  /// Whether to include overblows (OB) and overdraws (OD).
  final bool showOverbends;

  /// Outlined as the note to aim for.
  final HarpNote? target;

  final void Function(HarpNote note)? onTap;

  static const _cellHeight = 36.0;
  static const _gap = 4.0;

  @override
  Widget build(BuildContext context) {
    final blowDepth = _deepest(Breath.blow);
    final drawDepth = _deepest(Breath.draw);
    return Column(
      children: [
        for (var row = blowDepth; row >= 0; row--)
          _row(context, Breath.blow, row),
        Row(
          children: [
            for (var hole = 1; hole <= 10; hole++)
              Expanded(
                child: Center(
                  child: Text(
                    '$hole',
                    semanticsLabel: 'Hole $hole',
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
          ],
        ),
        for (var row = 0; row <= drawDepth; row++)
          _row(context, Breath.draw, row),
      ],
    );
  }

  int _deepest(Breath breath) => harp.tones
      .where((t) => t.breath == breath)
      .map((t) => t.bendStepsSemitones.length)
      .reduce((a, b) => a > b ? a : b);

  /// [row] 0 is the plain note; 1 and up are its bends, shallowest first.
  Widget _row(BuildContext context, Breath breath, int row) {
    return Row(
      children: [
        for (var hole = 1; hole <= 10; hole++)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(_gap / 2),
              child: _cell(context, _noteAt(hole, breath, row)),
            ),
          ),
      ],
    );
  }

  HarpNote? _noteAt(int hole, Breath breath, int row) {
    final tone = harp.tones.firstWhere(
      (t) => t.hole == hole && t.breath == breath,
    );
    if (row == 0) return HarpNote(tone);
    // No hole has both a bend and an overbend on the same breath, so an
    // overbend can use the place next to its plain note.
    if (row == 1 && showOverbends && tone.overbendSemitones != null) {
      return HarpNote.overbend(tone);
    }
    if (row > tone.bendStepsSemitones.length) return null;
    return HarpNote(tone, tone.bendStepsSemitones[row - 1]);
  }

  Widget _cell(BuildContext context, HarpNote? note) {
    if (note == null) return const SizedBox(height: _cellHeight);

    final colors = Theme.of(context).colorScheme;
    final liveColors = LiveColors.of(context);
    final isPlaying = playing.contains(note);
    final isTarget = note == target;
    final tap = onTap == null ? null : () => onTap!(note);

    final text = note.isBend
        ? bendStepLabel(note.bendSemitones).replaceAll(' step', '')
        : note.isOverbend
        ? (note.tone.breath == Breath.blow ? 'OB' : 'OD')
        : (note.tone.breath == Breath.blow ? 'B' : 'D');

    return Semantics(
      button: tap != null,
      selected: isTarget,
      label: isPlaying ? '${note.label}, playing' : note.label,
      excludeSemantics: true,
      onTap: tap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: tap,
        child: Container(
          height: _cellHeight,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isPlaying
                ? liveColors.live
                : isTarget
                ? colors.primaryContainer
                : !note.isPlain
                ? null
                : colors.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(7),
            border: isTarget
                ? Border.all(color: colors.primary, width: 2)
                : !note.isPlain && !isPlaying
                ? Border.all(color: colors.outlineVariant)
                : null,
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              text,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: isPlaying
                    ? liveColors.onLive
                    : isTarget
                    ? colors.onPrimaryContainer
                    : note.isOverbend
                    ? colors.primary
                    : note.isBend
                    ? colors.onSurfaceVariant
                    : colors.onSurface,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
