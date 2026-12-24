import 'package:flutter/material.dart';

import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';

class SlotChipRow extends StatelessWidget {
  const SlotChipRow({
    super.key,
    required this.timeRange,
    required this.isToday,
    required this.canRemove,
    required this.isRemoving,
    this.onRemove,
  });

  final String timeRange;
  final bool isToday;
  final bool canRemove;
  final bool isRemoving;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.only(
        left: AppSizes.sm + 2,
        right: AppSizes.xs,
        top: AppSizes.xs,
        bottom: AppSizes.xs,
      ),
      decoration: BoxDecoration(
        color: isToday
            ? Colors.white.withValues(alpha: 0.75)
            : theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(AppSizes.cardRadiusSm),
        border: Border.all(
          color: isToday
              ? AppColors.primary.withValues(alpha: 0.25)
              : theme.dividerColor.withValues(alpha: 0.7),
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.schedule_rounded,
            size: 14,
            color: isToday ? AppColors.primaryDark : AppColors.textSecondary,
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              timeRange,
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: isToday ? AppColors.primaryDark : null,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (canRemove)
            Material(
              color: AppColors.error.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(AppSizes.cardRadiusXs),
              child: InkWell(
                onTap: isRemoving ? null : onRemove,
                borderRadius: BorderRadius.circular(AppSizes.cardRadiusXs),
                child: SizedBox(
                  width: 30,
                  height: 30,
                  child: Center(
                    child: isRemoving
                        ? const SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.error,
                            ),
                          )
                        : const Icon(
                            Icons.delete_outline_rounded,
                            color: AppColors.error,
                            size: 17,
                          ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
