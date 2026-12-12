import 'package:flutter/material.dart';

import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/utils/formatters/date_formatter.dart';

class TimelineItem {
  const TimelineItem(this.title, this.time);
  final String title;
  final DateTime time;
}

class AppTimeline extends StatelessWidget {
  const AppTimeline({super.key, required this.items});

  final List<TimelineItem> items;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        for (var i = 0; i < items.length; i++)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: AppSizes.md + AppSizes.xs,
                  child: Column(
                    children: [
                      Container(
                        width: AppSizes.sm + AppSizes.xs,
                        height: AppSizes.sm + AppSizes.xs,
                        margin: const EdgeInsets.only(top: AppSizes.xs),
                        decoration: BoxDecoration(
                          color: i == items.length - 1
                              ? AppColors.success
                              : AppColors.textSecondary,
                          shape: BoxShape.circle,
                        ),
                      ),
                      if (i != items.length - 1)
                        Expanded(
                            child: Container(
                                width: AppSizes.cardElevation,
                                color: theme.dividerColor)),
                    ],
                  ),
                ),
                const SizedBox(width: AppSizes.cardRadiusSm),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                        bottom: i == items.length - 1 ? 0 : AppSizes.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(items[i].title,
                            style: theme.textTheme.bodyMedium
                                ?.copyWith(fontWeight: FontWeight.w600)),
                        Text(DateFormatter.dateTime(items[i].time),
                            style: theme.textTheme.bodySmall
                                ?.copyWith(color: AppColors.textSecondary)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
