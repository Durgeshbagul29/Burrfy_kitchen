import 'dart:math' as math;

import 'package:flutter/material.dart';

class EarningsBar extends StatelessWidget {
  const EarningsBar({super.key, required this.ratio, required this.color});

  final double ratio;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final clamped = ratio.clamp(0.0, 1.0);
    final height = clamped > 0 ? math.max(6.0, clamped * 145) : 3.0;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      width: 7,
      height: height,
      decoration: BoxDecoration(
        color: clamped > 0 ? color : color.withValues(alpha: 0.18),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(3)),
      ),
    );
  }
}
