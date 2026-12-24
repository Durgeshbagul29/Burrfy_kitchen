import 'package:flutter/material.dart';

import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/widgets/app_card.dart';
import '../../../models/kitchen_schedule.dart';

class KitchenInfoScheduleCard extends StatelessWidget {
  const KitchenInfoScheduleCard({super.key, required this.schedules});

  final List<KitchenSchedule> schedules;

  static const _dayNames = <int, String>{
    1: 'Monday',
    2: 'Tuesday',
    3: 'Wednesday',
    4: 'Thursday',
    5: 'Friday',
    6: 'Saturday',
    7: 'Sunday',
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final loc = MaterialLocalizations.of(context);
    final todayIso = DateTime.now().weekday;

    return AppSection(
      title: 'Weekly Schedule',
      icon: Icons.access_time_rounded,
      child: Column(
        children: [
          for (var i = 0; i < schedules.length; i++) ...[
            if (i > 0) const Divider(height: AppSizes.sm + 4),
            _ScheduleDayRow(
              dayLabel: _dayNames[schedules[i].isoDay] ??
                  'Day ${schedules[i].day}',
              timeRange:
                  '${loc.formatTimeOfDay(schedules[i].openingTime)} – ${loc.formatTimeOfDay(schedules[i].closingTime)}',
              isToday: schedules[i].isoDay == todayIso,
              theme: theme,
            ),
          ],
        ],
      ),
    );
  }
}

class _ScheduleDayRow extends StatelessWidget {
  const _ScheduleDayRow({
    required this.dayLabel,
    required this.timeRange,
    required this.isToday,
    required this.theme,
  });

  final String dayLabel;
  final String timeRange;
  final bool isToday;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: isToday
          ? const EdgeInsets.symmetric(
              horizontal: AppSizes.sm,
              vertical: AppSizes.xs + 2,
            )
          : const EdgeInsets.symmetric(vertical: 2),
      decoration: isToday
          ? BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(AppSizes.cardRadiusSm),
            )
          : null,
      child: Row(
        children: [
          Expanded(
            child: Row(
              children: [
                Text(
                  dayLabel,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
                    color: isToday ? AppColors.primaryDark : null,
                  ),
                ),
                if (isToday) ...[
                  const SizedBox(width: 6),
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
          Text(
            timeRange,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: isToday ? AppColors.primaryDark : AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
