
import 'dart:math';

import 'package:bg_progress_indicator/bg_progress_indicator.dart';
import 'package:flutter/rendering.dart';

/// ------------------------------------------------------------
/// CirclePainter
/// ------------------------------------------------------------
/// Responsible for drawing background circle and progress arc.
class CirclePainter extends CustomPainter {
  final double progress;
  final double percentage;
  final double min;
  final double max;

  final Color backgroundColor;
  final List<Color>? backgroundGradient;

  final Color progressColor;
  final List<Color>? gradientColors;
  final List<IndicatorRangeColor>? rangeColors;

  final double strokeWidth;
  final double startAngle;
  final bool clockwise;
  final StrokeCap strokeCap;

  CirclePainter({
    required this.progress,
    required this.percentage,
    required this.min,
    required this.max,
    required this.backgroundColor,
    required this.progressColor,
    required this.strokeWidth,
    required this.startAngle,
    required this.clockwise,
    required this.strokeCap,
    this.backgroundGradient,
    this.gradientColors,
    this.rangeColors,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = (size.width / 2) - strokeWidth / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    /// Draw background circle
    final backgroundPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    if (backgroundGradient != null && backgroundGradient!.length > 1) {
      backgroundPaint.shader =
          SweepGradient(colors: backgroundGradient!).createShader(rect);
    } else {
      backgroundPaint.color = backgroundColor;
    }

    canvas.drawCircle(center, radius, backgroundPaint);

    /// Draw progress arc
    final progressPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = strokeCap;

    if (rangeColors != null && rangeColors!.isNotEmpty) {
      final matched = rangeColors!.firstWhere(
        (range) =>
            percentage >= range.start && percentage <= range.end,
        orElse: () => rangeColors!.last,
      );
      progressPaint.color = matched.color;
    } else if (gradientColors != null && gradientColors!.length > 1) {
      progressPaint.shader =
          SweepGradient(colors: gradientColors!).createShader(rect);
    } else {
      progressPaint.color = progressColor;
    }

    final startRadians = startAngle * pi / 180;
    final sweepAngle =
        (clockwise ? 1 : -1) * 2 * pi * progress;

    canvas.drawArc(rect, startRadians, sweepAngle, false, progressPaint);
  }

  @override
  bool shouldRepaint(covariant CirclePainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.percentage != percentage;
}
