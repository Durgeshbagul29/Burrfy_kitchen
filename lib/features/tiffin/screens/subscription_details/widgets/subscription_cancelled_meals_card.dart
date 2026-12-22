import 'package:flutter/material.dart';

import 'package:burrfy_kitchen/core/utils/formatters/date_formatter.dart';
import 'package:burrfy_kitchen/core/widgets/app_card.dart';
import '../../../models/cancelled_meal_entry.dart';

class SubscriptionCancelledMealsCard extends StatelessWidget {
  const SubscriptionCancelledMealsCard({
    super.key,
    required this.cancelledMeals,
  });

  final List<CancelledMealEntry> cancelledMeals;

  @override
  Widget build(BuildContext context) {
    return AppSection(
      title: 'Cancelled Meals',
      icon: Icons.event_busy_rounded,
      child: Column(
        children: [
          for (final m in cancelledMeals)
            InfoRow(
              label: m.date != null ? DateFormatter.date(m.date!) : 'Cancelled',
              value: [
                m.mealType,
                if (m.reason != null && m.reason!.isNotEmpty) m.reason!,
              ].join(' · '),
            ),
        ],
      ),
    );
  }
}
