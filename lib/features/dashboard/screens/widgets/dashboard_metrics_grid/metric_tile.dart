import 'package:flutter/material.dart';

import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/widgets/app_card.dart';

class MetricTile extends StatelessWidget {
  const MetricTile({
    super.key,
    required this.label,
    required this.value,
    this.valueText,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String label;
  final int value;
  final String? valueText;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.borderRadiusXl,
        vertical: AppSizes.cardRadiusSm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Container(
                width: AppSizes.xl,
                height: AppSizes.xl,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppSizes.borderRadiusMd),
                ),
                child: Icon(icon, color: color, size: AppSizes.fontSizeLg),
              ),
              const SizedBox(width: AppSizes.sm),
              Expanded(
                child: Text(
                  valueText ?? '$value',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    height: 1.1,
                  ),
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                size: AppSizes.fontSizeLg,
                color: AppColors.textSecondary.withValues(alpha: 0.7),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.xs),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(
              color: AppColors.textSecondary,
              height: 1.2,
            ),
          ),
        ],
      ),
    );
  }
}
