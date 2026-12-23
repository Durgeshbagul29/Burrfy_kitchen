import 'package:flutter/material.dart';

import 'package:burrfy_kitchen/core/utils/constants/colors.dart';

class KitchenWatermarkLayer extends StatelessWidget {
  const KitchenWatermarkLayer({super.key, required this.isDark});

  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final color = (isDark ? Colors.white : AppColors.primary).withValues(
      alpha: isDark ? 0.10 : 0.15,
    );
    final softColor = (isDark ? Colors.white : AppColors.primary).withValues(
      alpha: isDark ? 0.075 : 0.11,
    );

    return Stack(
      children: [
        Positioned(
          top: 4,
          left: 112,
          child: Transform.rotate(
            angle: -0.25,
            child: Icon(Icons.restaurant_rounded, size: 38, color: color),
          ),
        ),
        Positioned(
          top: 46,
          right: 64,
          child: Transform.rotate(
            angle: 0.18,
            child: Icon(Icons.soup_kitchen_rounded, size: 54, color: softColor),
          ),
        ),
        Positioned(
          top: 10,
          right: 128,
          child: Transform.rotate(
            angle: 0.22,
            child: Icon(Icons.ramen_dining_rounded, size: 30, color: softColor),
          ),
        ),
        Positioned(
          bottom: 42,
          left: 168,
          child: Transform.rotate(
            angle: -0.15,
            child: Icon(Icons.lunch_dining_rounded, size: 34, color: softColor),
          ),
        ),
        Positioned(
          bottom: 62,
          right: 12,
          child: Transform.rotate(
            angle: -0.2,
            child: Icon(Icons.bakery_dining_rounded, size: 32, color: color),
          ),
        ),
        Positioned(
          top: 66,
          left: 16,
          child: Transform.rotate(
            angle: 0.3,
            child: Icon(Icons.local_dining_rounded, size: 28, color: softColor),
          ),
        ),
      ],
    );
  }
}
