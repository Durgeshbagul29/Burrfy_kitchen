import 'package:flutter/material.dart';

import 'package:burrfy_kitchen/core/utils/constants/colors.dart';

class ModernTabItem extends StatelessWidget {
  const ModernTabItem({
    super.key,
    required this.icon,
    required this.label,
    required this.progress,
  });

  final IconData icon;
  final String label;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final inactiveColor = isDark ? Colors.white70 : AppColors.textSecondary;
    final fgColor = Color.lerp(inactiveColor, Colors.white, progress)!;
    final fontWeight = progress > 0.5 ? FontWeight.w700 : FontWeight.w600;

    return Tab(
      height: 40,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 17, color: fgColor),
            const SizedBox(width: 6),
            Text(
              label,
              maxLines: 1,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: fontWeight,
                letterSpacing: -0.1,
                color: fgColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
