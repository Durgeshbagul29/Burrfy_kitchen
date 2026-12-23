import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/features/tiffin/controllers/tiffin_controller.dart';
import 'package:burrfy_kitchen/features/tiffin/models/subscription_enums.dart';

class MealProgressRow extends StatelessWidget {
  const MealProgressRow({
    super.key,
    required this.meal,
    required this.controller,
  });

  final MealType meal;
  final TiffinController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Obx(() {
      final list = controller.prepFor(meal);
      final total = list.fold<int>(0, (sum, s) => sum + s.quantity);
      final done = list
          .where((s) => controller.isPrepDone(meal, s.id))
          .fold<int>(0, (sum, s) => sum + s.quantity);
      final progress = total == 0 ? 0.0 : done / total;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(meal.icon, size: AppSizes.fontSizeLg, color: AppColors.primary),
              const SizedBox(width: AppSizes.sm),
              Expanded(
                child: Text(
                  meal.label,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                total == 0 ? 'No tiffins' : '$done / $total prepped',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: done == total && total > 0
                      ? AppColors.success
                      : AppColors.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.cardRadiusXs),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppSizes.cardRadiusXs),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: AppSizes.sm,
              backgroundColor: AppColors.primary.withValues(alpha: 0.12),
              valueColor: AlwaysStoppedAnimation<Color>(
                done == total && total > 0
                    ? AppColors.success
                    : AppColors.primary,
              ),
            ),
          ),
        ],
      );
    });
  }
}
