import 'dart:math' as math;

import 'package:flutter/material.dart';

/// A semicircular dial showing how far off pitch the player is, in
/// cents, as a live needle — a visual complement to the plain-language
/// text verdict, so there's something smooth and continuous to watch
/// while practice mode is listening, rather than only flickering text.
///
/// [cents] is clamped to [-maxCents, maxCents] for the needle position;
/// null means "nothing detected right now" and centers the needle.
class CentsGauge extends StatelessWidget {
  const CentsGauge({
    super.key,
    required this.cents,
    this.maxCents = 50,
    this.inTuneCents = 10,
    this.size = 220,
  });

  final double? cents;
  final double maxCents;

  /// Half-width of the coloured "in tune" band.
  final double inTuneCents;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return SizedBox(
      width: size,
      height: size / 2 + 32,
      child: CustomPaint(
        painter: _CentsGaugePainter(
          cents: cents,
          maxCents: maxCents,
          inTuneCents: inTuneCents,
          trackColor: colors.surfaceContainerHighest,
          centerColor: colors.primary,
          offColor: colors.error,
          needleColor: colors.onSurface,
        ),
      ),
    );
  }
}

class _CentsGaugePainter extends CustomPainter {
  _CentsGaugePainter({
    required this.cents,
    required this.maxCents,
    required this.inTuneCents,
    required this.trackColor,
    required this.centerColor,
    required this.offColor,
    required this.needleColor,
  });

  final double? cents;
  final double maxCents;
  final double inTuneCents;
  final Color trackColor;
  final Color centerColor;
  final Color offColor;
  final Color needleColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height);
    final radius = math.min(size.width / 2, size.height) - 12;

    // The arc sweeps 180 degrees, from "flat" (left, -maxCents) through
    // "in tune" (top center) to "sharp" (right, +maxCents).
    const startAngle = math.pi; // pointing left
    const sweepAngle = math.pi; // half circle

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepAngle,
      false,
      trackPaint,
    );

    // A narrower, colored "in tune" band in the middle of the arc.
    final bandPaint = Paint()
      ..color = centerColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round;
    final bandSweep = sweepAngle * inTuneCents / maxCents;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle + sweepAngle / 2 - bandSweep / 2,
      bandSweep,
      false,
      bandPaint,
    );

    // The needle.
    final clamped = (cents ?? 0).clamp(-maxCents, maxCents);
    final fraction = (clamped + maxCents) / (2 * maxCents); // 0..1
    final needleAngle = startAngle + sweepAngle * fraction;
    final needleEnd = Offset(
      center.dx + (radius - 6) * math.cos(needleAngle),
      center.dy + (radius - 6) * math.sin(needleAngle),
    );
    final needlePaint = Paint()
      ..color = cents == null ? needleColor.withValues(alpha: 0.3) : needleColor
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(center, needleEnd, needlePaint);
    canvas.drawCircle(center, 6, Paint()..color = needlePaint.color);

    // Flat/sharp labels at the ends.
    _drawLabel(
      canvas,
      'flat',
      Offset(center.dx - radius, center.dy - 4),
      needleColor,
    );
    _drawLabel(
      canvas,
      'sharp',
      Offset(center.dx + radius, center.dy - 4),
      needleColor,
      alignRight: true,
    );
  }

  void _drawLabel(
    Canvas canvas,
    String text,
    Offset anchor,
    Color color, {
    bool alignRight = false,
  }) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontFamily: 'Barlow',
          color: color.withValues(alpha: 0.75),
          fontSize: 13,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final offset = alignRight
        ? Offset(anchor.dx - painter.width, anchor.dy)
        : anchor;
    painter.paint(canvas, offset);
  }

  @override
  bool shouldRepaint(covariant _CentsGaugePainter oldDelegate) =>
      oldDelegate.cents != cents ||
      oldDelegate.maxCents != maxCents ||
      oldDelegate.inTuneCents != inTuneCents;
}
