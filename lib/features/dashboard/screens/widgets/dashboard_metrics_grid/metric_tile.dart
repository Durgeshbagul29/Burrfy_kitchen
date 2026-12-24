import 'package:flutter/material.dart';

import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';

class MetricTile extends StatelessWidget {
  const MetricTile({
    super.key,
    required this.label,
    required this.value,
    this.valueText,
    required this.icon,
    required this.color,
    required this.onTap,
    this.compact = false,
  });

  final String label;
  final int value;
  final String? valueText;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final surfaceColor = color.withValues(alpha: isDark ? 0.14 : 0.08);
    final borderColor = color.withValues(alpha: isDark ? 0.28 : 0.18);
    final iconBg = color.withValues(alpha: isDark ? 0.22 : 0.15);
    final textPrimary =
        theme.textTheme.bodyLarge?.color ?? (isDark ? Colors.white : Colors.black87);
    final textSecondary =
        isDark ? Colors.white70 : textPrimary.withValues(alpha: 0.65);

    final radius = BorderRadius.circular(AppSizes.borderRadiusLg);

    return Material(
      color: surfaceColor,
      borderRadius: radius,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        splashColor: color.withValues(alpha: 0.16),
        highlightColor: color.withValues(alpha: 0.08),
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: compact ? AppSizes.sm + 2 : AppSizes.sm + AppSizes.xs,
            vertical: compact ? AppSizes.sm + 2 : AppSizes.sm + AppSizes.xs,
          ),
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(color: borderColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    width: compact ? 30 : 34,
                    height: compact ? 30 : 34,
                    decoration: BoxDecoration(
                      color: iconBg,
                      borderRadius: BorderRadius.circular(AppSizes.borderRadiusMd),
                    ),
                    child: Icon(
                      icon,
                      color: color,
                      size: compact ? 17 : 19,
                    ),
                  ),
                  Icon(
                    Icons.arrow_forward_rounded,
                    size: 14,
                    color: color.withValues(alpha: 0.75),
                  ),
                ],
              ),
              const SizedBox(height: AppSizes.sm + 2),
              Text(
                valueText ?? '$value',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  fontSize: compact ? 22 : 24,
                  height: 1.05,
                  color: textPrimary,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              const SizedBox(height: AppSizes.xs / 2),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: textSecondary,
                  fontWeight: FontWeight.w600,
                  fontSize: compact ? 11.5 : 12.5,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: AppSizes.sm),
              Container(
                height: 3,
                width: 24,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: value > 0 || valueText != null ? 0.85 : 0.35),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
