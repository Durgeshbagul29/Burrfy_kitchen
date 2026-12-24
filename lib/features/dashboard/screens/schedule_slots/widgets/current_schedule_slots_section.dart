import 'package:flutter/material.dart';

import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/widgets/app_card.dart';
import 'package:burrfy_kitchen/core/widgets/app_empty_state.dart';
import 'package:burrfy_kitchen/features/profile/models/kitchen_schedule.dart';
import 'day_schedule_row.dart';

class CurrentScheduleSlotsSection extends StatelessWidget {
  const CurrentScheduleSlotsSection({
    super.key,
    required this.totalCount,
    required this.groupedSchedules,
    required this.todayIso,
    required this.removingId,
    required this.busy,
    required this.formatRange,
    required this.onRemove,
  });

  final int totalCount;
  final List<MapEntry<int, List<KitchenSchedule>>> groupedSchedules;
  final int todayIso;
  final int? removingId;
  final bool busy;
  final String Function(KitchenSchedule slot) formatRange;
  final ValueChanged<KitchenSchedule> onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppSection(
      title: 'Current Schedule Slots',
      icon: Icons.access_time_rounded,
      trailing: Text(
        '$totalCount total',
        style: theme.textTheme.labelMedium?.copyWith(
          color: AppColors.textSecondary,
          fontWeight: FontWeight.w600,
        ),
      ),
      child: groupedSchedules.isEmpty
          ? const AppEmptyState(
              icon: Icons.calendar_today_outlined,
              title: 'No schedule slots yet',
              message:
                  'Your kitchen opening hours will appear here once added.',
            )
          : Column(
              children: [
                for (var i = 0; i < groupedSchedules.length; i++) ...[
                  if (i > 0)
                    Divider(
                      height: AppSizes.md,
                      color: theme.dividerColor,
                    ),
                  DayScheduleRow(
                    dayName: groupedSchedules[i].value.first.dayName,
                    slots: groupedSchedules[i].value,
                    isToday: groupedSchedules[i].key == todayIso,
                    removingId: removingId,
                    busy: busy,
                    formatRange: formatRange,
                    onRemove: onRemove,
                  ),
                ],
              ],
            ),
    );
  }
}
