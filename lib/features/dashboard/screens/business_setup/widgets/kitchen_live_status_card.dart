import 'package:flutter/material.dart';

import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/widgets/app_card.dart';

class KitchenLiveStatusCard extends StatelessWidget {
  const KitchenLiveStatusCard({
    super.key,
    required this.isActive,
    required this.isUpdating,
    required this.onToggle,
  });

  final bool isActive;
  final bool isUpdating;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final statusColor = isActive ? AppColors.success : AppColors.error;

    final cardColor = Color.alphaBlend(
      statusColor.withValues(alpha: 0.08),
      theme.cardColor,
    );

    return AppCard(
      color: cardColor,
      onTap: isUpdating ? null : onToggle,
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(AppSizes.cardRadiusSm),
            ),
            child: Icon(
              isActive
                  ? Icons.storefront_rounded
                  : Icons.store_mall_directory_outlined,
              color: statusColor,
            ),
          ),
          const SizedBox(width: AppSizes.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isActive ? 'Accepting Orders' : 'Temporarily Closed',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: statusColor,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  isActive
                      ? 'Customers can place new orders right now.'
                      : 'New orders are paused independently of your schedule.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSizes.sm),
          SizedBox(
            width: 56,
            height: 36,
            child: Center(
              child: isUpdating
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(strokeWidth: 2.2),
                    )
                  : Switch(
                      value: isActive,
                      thumbColor: const WidgetStatePropertyAll(Colors.white),
                      trackColor: WidgetStateProperty.resolveWith(
                        (states) => states.contains(WidgetState.selected)
                            ? AppColors.success
                            : AppColors.error.withValues(alpha: 0.45),
                      ),
                      trackOutlineColor:
                          const WidgetStatePropertyAll(Colors.transparent),
                      onChanged: (_) => onToggle(),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
