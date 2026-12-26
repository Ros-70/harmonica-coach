import 'package:flutter/material.dart';

import '../../../app/theme.dart';
import '../../../data/harp/harp_config.dart';
import '../../../services/pitch/test_scoring.dart';
import '../bend_session.dart';

/// The player's pitch over the last few seconds, between the plain note
/// and the target: below it for a bend, above it for an overbend.
class BendChart extends StatelessWidget {
  const BendChart({super.key, required this.session, required this.now});

  final BendSession session;

  /// The moment at the right-hand edge, in the session's own seconds.
  final ValueNotifier<double> now;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final target = session.target;
    return Semantics(
      label:
          'Your pitch, moving from plain ${target.holeLabel} to the target, '
          '${target.label}',
      child: Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: SizedBox(
            height: 160,
            width: double.infinity,
            child: CustomPaint(
              painter: _BendChartPainter(
                session: session,
                now: now,
                line: colors.outlineVariant,
                label: colors.onSurfaceVariant,
                target: colors.primary,
                band: colors.primaryContainer,
                live: LiveColors.of(context).live,
                textScaler: MediaQuery.textScalerOf(context),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BendChartPainter extends CustomPainter {
  _BendChartPainter({
    required this.session,
    required this.now,
    required this.line,
    required this.label,
    required this.target,
    required this.band,
    required this.live,
    required this.textScaler,
  }) : super(repaint: now);

  final BendSession session;
  final ValueNotifier<double> now;
  final Color line;
  final Color label;
  final Color target;
  final Color band;
  final Color live;
  final TextScaler textScaler;

  static const _shownSeconds = 4.0;
  static const _marginCents = 50.0;

  @override
  void paint(Canvas canvas, Size size) {
    final targetCents = session.target.bendSemitones * 100;
    final steps = session.target.isOverbend
        ? [session.target.bendSemitones, 0.0]
        : [0.0, ...session.target.tone.bendStepsSemitones];
    final highest = steps.first * 100;
    final lowest = steps.last * 100;

    final labels = [
      for (final step in steps)
        TextPainter(
          textDirection: TextDirection.ltr,
          textScaler: textScaler,
          text: TextSpan(
            text: step == 0
                ? 'Plain'
                : step < 0
                ? 'Target'
                : bendStepLabel(step),
            style: TextStyle(
              fontFamily: 'Barlow',
              fontSize: 13,
              fontWeight: step * 100 == targetCents
                  ? FontWeight.w700
                  : FontWeight.w500,
              color: step * 100 == targetCents ? target : label,
            ),
          ),
        )..layout(),
    ];
    final labelWidth = labels
        .map((l) => l.width)
        .reduce((a, b) => a > b ? a : b);
    final right = size.width - labelWidth - 10;

    double y(double centsBelowPlain) =>
        (centsBelowPlain - highest + _marginCents) /
        (lowest - highest + 2 * _marginCents) *
        size.height;

    canvas.drawRRect(
      RRect.fromLTRBR(
        0,
        y(targetCents - bendToleranceCents),
        right,
        y(targetCents + bendToleranceCents),
        const Radius.circular(4),
      ),
      Paint()..color = band,
    );
    for (final (i, step) in steps.indexed) {
      final isTarget = step * 100 == targetCents;
      canvas.drawLine(
        Offset(0, y(step * 100)),
        Offset(right, y(step * 100)),
        Paint()
          ..color = isTarget ? target : line
          ..strokeWidth = isTarget ? 2 : 1,
      );
      labels[i].paint(
        canvas,
        Offset(
          size.width - labels[i].width,
          y(step * 100) - labels[i].height / 2,
        ),
      );
    }

    final dotX = right - 10;
    double x(double time) => dotX - (now.value - time) / _shownSeconds * dotX;

    canvas.save();
    canvas.clipRect(Rect.fromLTRB(0, 0, right, size.height));
    final path = Path();
    Offset? previous;
    for (final point in session.points) {
      final below = point.centsBelowPlain;
      if (below == null) {
        previous = null;
        continue;
      }
      final here = Offset(x(point.timeSeconds), y(below));
      previous == null
          ? path.moveTo(here.dx, here.dy)
          : path.lineTo(here.dx, here.dy);
      previous = here;
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = live
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.5
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    if (previous != null) {
      canvas.drawCircle(previous, 7, Paint()..color = live);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_BendChartPainter old) => true;
}
