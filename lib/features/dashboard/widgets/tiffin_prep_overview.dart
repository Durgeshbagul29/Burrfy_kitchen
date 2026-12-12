import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:burrfy_kitchen/core/routes/app_routes.dart';
import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/widgets/app_card.dart';
import 'package:burrfy_kitchen/features/tiffin/controllers/tiffin_controller.dart';
import 'package:burrfy_kitchen/features/tiffin/models/subscription_model.dart';

class TiffinPrepOverview extends StatelessWidget {
  const TiffinPrepOverview({super.key});

  @override
  Widget build(BuildContext context) {
    final tiffinCtrl = Get.find<TiffinController>();

    return AppSection(
      title: 'Today\'s Tiffin Prep',
      icon: Icons.soup_kitchen_rounded,
      trailing: TextButton(
        onPressed: () => Get.toNamed(Routes.tiffinPrep),
        child: const Text('Open Checklist'),
      ),
      child: Column(
        children: [
          for (var i = 0; i < MealType.values.length; i++) ...[
            _MealProgressRow(
              meal: MealType.values[i],
              controller: tiffinCtrl,
            ),
            if (i < MealType.values.length - 1)
              const SizedBox(height: AppSizes.sm + AppSizes.xs),
          ],
        ],
      ),
    );
  }
}

class _MealProgressRow extends StatelessWidget {
  const _MealProgressRow({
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
