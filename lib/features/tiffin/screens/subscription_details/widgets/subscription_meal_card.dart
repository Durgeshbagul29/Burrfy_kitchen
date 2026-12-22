import 'package:flutter/material.dart';

import 'package:burrfy_kitchen/core/widgets/app_card.dart';
import 'package:burrfy_kitchen/core/widgets/app_status_badge.dart';
import '../../../models/subscription_enums.dart';
import '../../../models/subscription_model.dart';

class SubscriptionMealCard extends StatelessWidget {
  const SubscriptionMealCard({super.key, required this.subscription});

  final SubscriptionModel subscription;

  @override
  Widget build(BuildContext context) {
    final s = subscription;
    return AppSection(
      title: 'Meal Details',
      icon: Icons.restaurant_menu_rounded,
      child: Column(
        children: [
          InfoRow(label: 'Plan', value: s.planName, bold: true),
          InfoRow(
            label: 'Meals',
            value: s.meals.map((m) => m.label).join(', '),
          ),
          if (s.mealDetails.trim().isNotEmpty)
            InfoRow(label: 'Menu', value: s.mealDetails),
          InfoRow(
            label: 'Diet',
            valueWidget: AppStatusBadge(
              label: s.diet.label,
              color: s.diet.color,
            ),
          ),
          InfoRow(label: 'Tiffins per meal', value: '${s.quantity}'),
          InfoRow(
            label: 'Preferences',
            value: s.preferences.trim().isEmpty ? 'None' : s.preferences,
          ),
        ],
      ),
    );
  }
}
