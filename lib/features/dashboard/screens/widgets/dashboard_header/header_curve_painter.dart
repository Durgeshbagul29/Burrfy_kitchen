import 'package:flutter/material.dart';

import 'header_curve_path.dart';

class HeaderCurvePainter extends CustomPainter {
  HeaderCurvePainter({
    required this.topColor,
    required this.bottomColor,
    required this.accentColor,
  });

  final Color topColor;
  final Color bottomColor;
  final Color accentColor;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final curveStartX = w * 0.42;
    final curveEndX = w * 0.62;
    final lowerY = h - 4;
    final upperY = h - 56;

    final fillPath = buildHeaderFillPath(size);

    final gradientPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [topColor, bottomColor],
      ).createShader(Rect.fromLTWH(0, 0, w, h));

    canvas.drawPath(fillPath, gradientPaint);

    // Subtle sweeping orange accent line matching the bob World header curve
    final accentPath = Path()
      ..moveTo(0, lowerY)
      ..lineTo(curveStartX, lowerY)
      ..cubicTo(w * 0.52, lowerY, w * 0.56, upperY, curveEndX, upperY)
      ..lineTo(w, upperY);

    final strokePaint = Paint()
      ..color = accentColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.25
      ..strokeCap = StrokeCap.round;

    canvas.drawPath(accentPath, strokePaint);
  }

  @override
  bool shouldRepaint(covariant HeaderCurvePainter oldDelegate) {
    return oldDelegate.topColor != topColor ||
        oldDelegate.bottomColor != bottomColor ||
        oldDelegate.accentColor != accentColor;
  }
}
