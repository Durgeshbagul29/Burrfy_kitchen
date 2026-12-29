import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import '../controllers/notifications_controller.dart';

/// Manual pagination controls for Notifications (`limit` & `offset` dropdowns).
class NotificationsPaginationFooter extends StatelessWidget {
  const NotificationsPaginationFooter({
    super.key,
    required this.controller,
  });

  final NotificationsController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final borderColor =
        isDark ? AppColors.darkBorder : AppColors.border;
    final surfaceColor = isDark ? AppColors.darkCard : Colors.white;

    return Obx(() {
      final total = controller.totalSize.value;
      final limit = controller.pageLimit.value;
      final current = controller.currentPage.value;
      final totalPages = controller.totalPages;
      final start = controller.rangeStart;
      final end = controller.rangeEnd;

      // Ensure current API limit is always present in dropdown items.
      final limitOptions = <int>{
        ...NotificationsController.availableLimits,
        if (limit > 0) limit,
      }.toList()
        ..sort();

      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSizes.md,
          vertical: AppSizes.sm + AppSizes.xs / 2,
        ),
        decoration: BoxDecoration(
          color: surfaceColor,
          border: Border(
            top: BorderSide(color: borderColor),
          ),
        ),
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSizes.md,
          runSpacing: AppSizes.sm,
          children: [
            // Showing range summary
            Text(
              total == 0 ? 'No results' : 'Showing $start–$end of $total',
              style: theme.textTheme.bodySmall?.copyWith(
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),

            // Per-page limit dropdown
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Per page:',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(width: AppSizes.xs),
                _DropdownBox<int>(
                  value: limit,
                  borderColor: borderColor,
                  items: [
                    for (final opt in limitOptions)
                      DropdownMenuItem<int>(
                        value: opt,
                        child: Text('$opt'),
                      ),
                  ],
                  onChanged: controller.isLoading.value
                      ? null
                      : (value) {
                          if (value != null) controller.changeLimit(value);
                        },
                ),
              ],
            ),

            // Page number dropdown + Prev/Next buttons
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: 'Previous page',
                  visualDensity: VisualDensity.compact,
                  onPressed: controller.canGoPrevious
                      ? controller.previousPage
                      : null,
                  icon: const Icon(Icons.chevron_left_rounded),
                ),
                _DropdownBox<int>(
                  value: current.clamp(1, totalPages),
                  borderColor: borderColor,
                  items: [
                    for (var p = 1; p <= totalPages; p++)
                      DropdownMenuItem<int>(
                        value: p,
                        child: Text('Page $p / $totalPages'),
                      ),
                  ],
                  onChanged: controller.isLoading.value || totalPages <= 1
                      ? null
                      : (value) {
                          if (value != null) controller.goToPage(value);
                        },
                ),
                IconButton(
                  tooltip: 'Next page',
                  visualDensity: VisualDensity.compact,
                  onPressed:
                      controller.canGoNext ? controller.nextPage : null,
                  icon: const Icon(Icons.chevron_right_rounded),
                ),
              ],
            ),
          ],
        ),
      );
    });
  }
}

class _DropdownBox<T> extends StatelessWidget {
  const _DropdownBox({
    required this.value,
    required this.items,
    required this.onChanged,
    required this.borderColor,
  });

  final T value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?>? onChanged;
  final Color borderColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      height: 36,
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.sm),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppSizes.borderRadiusMd),
        border: Border.all(color: borderColor),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          isDense: true,
          style: theme.textTheme.bodySmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
          icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 18),
          items: items,
          onChanged: onChanged,
        ),
      ),
    );
  }
}
