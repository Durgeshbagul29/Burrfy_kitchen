import 'package:flutter/material.dart';

Path buildHeaderFillPath(Size size) {
  final w = size.width;
  final h = size.height;

  final curveStartX = w * 0.42;
  final curveEndX = w * 0.62;
  final lowerY = h - 4;
  final upperY = h - 56;

  return Path()
    ..moveTo(0, 0)
    ..lineTo(w, 0)
    ..lineTo(w, upperY)
    ..lineTo(curveEndX, upperY)
    ..cubicTo(w * 0.56, upperY, w * 0.52, lowerY, curveStartX, lowerY)
    ..lineTo(0, lowerY)
    ..close();
}
