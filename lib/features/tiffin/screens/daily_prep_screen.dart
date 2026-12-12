import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/utils/formatters/date_formatter.dart';
import 'package:burrfy_kitchen/core/utils/helpers/responsive_helper.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_empty_state.dart';
import '../../../core/widgets/app_loader.dart';
import '../../../core/widgets/app_status_badge.dart';
import '../controllers/tiffin_controller.dart';
import '../models/subscription_model.dart';

class DailyPrepScreen extends GetView<TiffinController> {
  const DailyPrepScreen({super.key});

  int _qty(List<SubscriptionModel> l, bool Function(SubscriptionModel) test) =>
      l.where(test).fold(0, (sum, s) => sum + s.quantity);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Daily Preparation')),
      body: SafeArea(
        top: false,
        child: Obx(() {
        if (controller.isLoading.value) return const AppLoader();
        final byMeal = {for (final m in MealType.values) m: controller.prepFor(m)};
        final all = byMeal.values.expand((e) => e).toList();
        if (all.isEmpty) {
          return const AppEmptyState(
              icon: Icons.soup_kitchen_outlined,
              title: 'Nothing to prepare today',
              message: 'Active subscriptions will appear here.');
        }
        return ContentContainer(
          maxWidth: AppSizes.imgXXl * 5,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(DateFormatter.weekdayDate(DateTime.now()),
                  style: theme.textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: AppSizes.xs),
              Text('Tick each tiffin once it has been prepared.',
                  style: theme.textTheme.bodyMedium
                      ?.copyWith(color: AppColors.textSecondary)),
              const SizedBox(height: AppSizes.md),
              for (final m in MealType.values)
                if (byMeal[m]!.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSizes.md),
                    child: _MealSection(
                        meal: m, list: byMeal[m]!, controller: controller, qty: _qty),
                  ),
            ],
          ),
        );
      }),
      ),
    );
  }
}

class _MealSection extends StatelessWidget {
  const _MealSection({
    required this.meal,
    required this.list,
    required this.controller,
    required this.qty,
  });

  final MealType meal;
  final List<SubscriptionModel> list;
  final TiffinController controller;
  final int Function(List<SubscriptionModel>, bool Function(SubscriptionModel)) qty;

  @override
  Widget build(BuildContext context) => Obx(() => _content(context));

  Widget _content(BuildContext context) {
    final theme = Theme.of(context);
    final total = qty(list, (_) => true);
    final done = list.where((s) => controller.isPrepDone(meal, s.id)).length;
    final stats = <(String, int, Color)>[
      ('Veg', qty(list, (s) => s.diet == DietType.veg), AppColors.success),
      ('Non-Veg', qty(list, (s) => s.diet == DietType.nonVeg), AppColors.error),
      ('Delivery', qty(list, (s) => s.fulfilment == FulfilmentType.delivery), AppColors.info),
      ('Pickup', qty(list, (s) => s.fulfilment == FulfilmentType.pickup), AppColors.warning),
    ];
    return AppSection(
      title: meal.label,
      icon: meal.icon,
      trailing: Text('$done/${list.length} done',
          style: theme.textTheme.labelLarge?.copyWith(
              color: done == list.length ? AppColors.success : AppColors.textSecondary,
              fontWeight: FontWeight.w700)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: AppSizes.sm,
            runSpacing: AppSizes.sm,
            children: [
              AppStatusBadge(label: 'Total tiffins: $total', color: AppColors.primary),
              for (final s in stats) AppStatusBadge(label: '${s.$1}: ${s.$2}', color: s.$3),
            ],
          ),
          const Divider(height: AppSizes.lg),
          for (final s in list)
            InkWell(
              borderRadius: BorderRadius.circular(AppSizes.cardRadiusSm),
              onTap: () => controller.togglePrep(meal, s.id),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                    vertical: AppSizes.cardRadiusXs),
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
                            Text('${s.customerName}  ·  ${s.id}',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w600,
                                    decoration: controller.isPrepDone(meal, s.id)
                                        ? TextDecoration.lineThrough
                                        : null)),
                            Text(
                                '${s.quantity} × ${s.planName}${s.preferences.isEmpty ? '' : ' · ${s.preferences}'}',
                                style: theme.textTheme.bodySmall
                                    ?.copyWith(color: AppColors.textSecondary)),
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
                            icon: s.fulfilment.icon),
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
