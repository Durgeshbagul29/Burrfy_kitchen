import 'package:flutter/material.dart';

import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/features/profile/models/kitchen_schedule.dart';
import 'slot_chip_row.dart';

class DayScheduleRow extends StatelessWidget {
  const DayScheduleRow({
    super.key,
    required this.dayName,
    required this.slots,
    required this.isToday,
    required this.removingId,
    required this.busy,
    required this.formatRange,
    required this.onRemove,
  });

  final String dayName;
  final List<KitchenSchedule> slots;
  final bool isToday;
  final int? removingId;
  final bool busy;
  final String Function(KitchenSchedule slot) formatRange;
  final ValueChanged<KitchenSchedule> onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.sm,
        vertical: AppSizes.sm,
      ),
      decoration: isToday
          ? BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(AppSizes.cardRadiusSm),
            )
          : null,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 112,
            child: Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    dayName,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: isToday ? FontWeight.w700 : FontWeight.w600,
                      color: isToday ? AppColors.primaryDark : null,
                    ),
                  ),
                  if (isToday) ...[
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Text(
                        'Today',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 10,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(width: AppSizes.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < slots.length; i++) ...[
                  if (i > 0) const SizedBox(height: AppSizes.xs + 2),
                  SlotChipRow(
                    timeRange: formatRange(slots[i]),
                    isToday: isToday,
                    canRemove: slots[i].id != null,
                    isRemoving: removingId != null && removingId == slots[i].id,
                    onRemove: busy || slots[i].id == null
                        ? null
                        : () => onRemove(slots[i]),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
