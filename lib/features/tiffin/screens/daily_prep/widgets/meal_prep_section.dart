import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/widgets/app_card.dart';
import 'package:burrfy_kitchen/core/widgets/app_status_badge.dart';
import '../../../controllers/tiffin_controller.dart';
import '../../../models/subscription_enums.dart';
import '../../../models/subscription_model.dart';

class MealPrepSection extends StatelessWidget {
  const MealPrepSection({
    super.key,
    required this.meal,
    required this.list,
    required this.controller,
  });

  final MealType meal;
  final List<SubscriptionModel> list;
  final TiffinController controller;

  int _qty(List<SubscriptionModel> l, bool Function(SubscriptionModel) test) =>
      l.where(test).fold(0, (sum, s) => sum + s.quantity);

  @override
  Widget build(BuildContext context) => Obx(() => _content(context));

  Widget _content(BuildContext context) {
    final theme = Theme.of(context);
    final total = _qty(list, (_) => true);
    final done = list.where((s) => controller.isPrepDone(meal, s.id)).length;
    final stats = <(String, int, Color)>[
      ('Veg', _qty(list, (s) => s.diet == DietType.veg), AppColors.success),
      ('Non-Veg', _qty(list, (s) => s.diet == DietType.nonVeg), AppColors.error),
      ('Delivery', _qty(list, (s) => s.fulfilment == FulfilmentType.delivery), AppColors.info),
      ('Pickup', _qty(list, (s) => s.fulfilment == FulfilmentType.pickup), AppColors.warning),
    ];

    return AppSection(
      title: meal.label,
      icon: meal.icon,
      trailing: Text(
        '$done/${list.length} done',
        style: theme.textTheme.labelLarge?.copyWith(
          color: done == list.length ? AppColors.success : AppColors.textSecondary,
          fontWeight: FontWeight.w700,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: AppSizes.sm,
            runSpacing: AppSizes.sm,
            children: [
              AppStatusBadge(label: 'Total tiffins: $total', color: AppColors.primary),
              for (final s in stats)
                AppStatusBadge(label: '${s.$1}: ${s.$2}', color: s.$3),
            ],
          ),
          const Divider(height: AppSizes.lg),
          for (final s in list)
            InkWell(
              borderRadius: BorderRadius.circular(AppSizes.cardRadiusSm),
              onTap: () => controller.togglePrep(meal, s.id),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: AppSizes.cardRadiusXs,
                ),
                child: Row(
                  children: [
                    Checkbox(
                      value: controller.isPrepDone(meal, s.id),
                      activeColor: AppColors.success,
                      onChanged: (_) => controller.togglePrep(meal, s.id),
                    ),
                    Expanded(
                      child: Opacity(
                        opacity: controller.isPrepDone(meal, s.id) ? 0.5 : 1,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${s.customerName}  ·  #${s.id}',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                                decoration: controller.isPrepDone(meal, s.id)
                                    ? TextDecoration.lineThrough
                                    : null,
                              ),
                            ),
                            Text(
                              '${s.quantity} × ${s.planName}${s.preferences.isEmpty ? '' : ' · ${s.preferences}'}',
                              style: theme.textTheme.bodySmall
                                  ?.copyWith(color: AppColors.textSecondary),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSizes.sm),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        AppStatusBadge(label: s.diet.label, color: s.diet.color),
                        const SizedBox(height: AppSizes.xs),
                        AppStatusBadge(
                          label: s.fulfilment.label,
                          color: AppColors.textSecondary,
                          icon: s.fulfilment.icon,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
