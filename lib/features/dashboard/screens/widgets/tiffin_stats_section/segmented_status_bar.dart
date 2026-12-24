import 'package:flutter/material.dart';

import 'package:burrfy_kitchen/core/utils/constants/colors.dart';

class SegmentedStatusBar extends StatelessWidget {
  const SegmentedStatusBar({
    super.key,
    required this.active,
    required this.newRequests,
    required this.paused,
    required this.expired,
    required this.isDark,
  });

  final int active;
  final int newRequests;
  final int paused;
  final int expired;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final sum = active + newRequests + paused + expired;
    if (sum == 0) {
      return Container(
        height: 7,
        decoration: BoxDecoration(
          color: (isDark ? Colors.white : Colors.black).withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(999),
        ),
      );
    }

    final segments = <(int, Color)>[
      (active, AppColors.success),
      (newRequests, AppColors.primary),
      (paused, AppColors.warning),
      (expired, AppColors.textSecondary.withValues(alpha: 0.55)),
    ].where((s) => s.$1 > 0).toList();

    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: SizedBox(
        height: 7,
        child: Row(
          children: [
            for (var i = 0; i < segments.length; i++) ...[
              if (i > 0) const SizedBox(width: 2),
              Expanded(
                flex: segments[i].$1,
                child: ColoredBox(color: segments[i].$2),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
