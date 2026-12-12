import 'package:flutter/material.dart';

import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';

class AppFilterBar extends StatelessWidget {
  const AppFilterBar({
    super.key,
    required this.labels,
    required this.selectedIndex,
    required this.onSelected,
    this.counts,
  });

  final List<String> labels;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final List<int>? counts;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (var i = 0; i < labels.length; i++)
            Padding(
              padding: const EdgeInsets.only(right: AppSizes.sm),
              child: _pill(theme, i),
            ),
        ],
      ),
    );
  }

  Widget _pill(ThemeData theme, int i) {
    final selected = i == selectedIndex;
    final fg = selected ? Colors.white : theme.textTheme.bodyMedium?.color;
    return InkWell(
      borderRadius: BorderRadius.circular(AppSizes.lg),
      onTap: () => onSelected(i),
      child: Container(
        padding: const EdgeInsets.symmetric(
            horizontal: AppSizes.borderRadiusXl, vertical: AppSizes.sm),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : theme.cardColor,
          borderRadius: BorderRadius.circular(AppSizes.lg),
          border: Border.all(
              color: selected ? AppColors.primary : theme.dividerColor),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(labels[i],
                style: theme.textTheme.labelLarge
                    ?.copyWith(color: fg, fontWeight: FontWeight.w600)),
            if (counts != null) ...[
              const SizedBox(width: AppSizes.cardRadiusXs),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.cardRadiusXs, vertical: AppSizes.xs / 4),
                decoration: BoxDecoration(
                  color: selected
                      ? Colors.white.withValues(alpha: 0.25)
                      : AppColors.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppSizes.cardRadiusSm),
                ),
                child: Text('${counts![i]}',
                    style: theme.textTheme.labelSmall?.copyWith(
                        color: selected ? Colors.white : AppColors.primary,
                        fontWeight: FontWeight.w700)),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
