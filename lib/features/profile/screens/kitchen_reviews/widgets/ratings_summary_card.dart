import 'package:flutter/material.dart';

import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/widgets/app_card.dart';

class RatingsSummaryCard extends StatelessWidget {
  const RatingsSummaryCard({
    super.key,
    required this.averageRating,
    required this.totalCount,
    required this.loadedCount,
    required this.distribution,
  });

  final double averageRating;
  final int totalCount;
  final int loadedCount;
  final Map<int, int> distribution;

  Color _barColor(int star) {
    if (star >= 4) return AppColors.success;
    if (star == 3) return AppColors.warning;
    return AppColors.error;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final denominator = loadedCount > 0 ? loadedCount : 1;

    return AppCard(
      padding: const EdgeInsets.all(AppSizes.md + AppSizes.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Left: average score hero
          SizedBox(
            width: 112,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  averageRating > 0 ? averageRating.toStringAsFixed(1) : '0.0',
                  style: theme.textTheme.displaySmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    height: 1.0,
                    color: isDark ? AppColors.darkText : AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: AppSizes.sm),
                _StarRow(rating: averageRating, size: 16),
                const SizedBox(height: AppSizes.xs + 2),
                Text(
                  '$totalCount ${totalCount == 1 ? 'review' : 'reviews'}',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 1,
            height: 98,
            margin: const EdgeInsets.symmetric(horizontal: AppSizes.md),
            color: theme.dividerColor,
          ),
          // Right: star breakdown bars
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var star = 5; star >= 1; star--) ...[
                  _DistributionBar(
                    star: star,
                    count: distribution[star] ?? 0,
                    ratio: (distribution[star] ?? 0) / denominator,
                    color: _barColor(star),
                  ),
                  if (star > 1) const SizedBox(height: 6),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StarRow extends StatelessWidget {
  const _StarRow({required this.rating, required this.size});

  final double rating;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (index) {
        final starNum = index + 1;
        final IconData icon;
        if (rating >= starNum) {
          icon = Icons.star_rounded;
        } else if (rating >= starNum - 0.5) {
          icon = Icons.star_half_rounded;
        } else {
          icon = Icons.star_outline_rounded;
        }
        return Icon(
          icon,
          size: size,
          color: AppColors.warning,
        );
      }),
    );
  }
}

class _DistributionBar extends StatelessWidget {
  const _DistributionBar({
    required this.star,
    required this.count,
    required this.ratio,
    required this.color,
  });

  final int star;
  final int count;
  final double ratio;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        SizedBox(
          width: 12,
          child: Text(
            '$star',
            style: theme.textTheme.labelSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(width: 2),
        const Icon(Icons.star_rounded, size: 12, color: AppColors.warning),
        const SizedBox(width: AppSizes.sm),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value: ratio.clamp(0.0, 1.0),
              minHeight: 7,
              backgroundColor: theme.dividerColor.withValues(alpha: 0.45),
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
        ),
        const SizedBox(width: AppSizes.sm),
        SizedBox(
          width: 22,
          child: Text(
            '$count',
            textAlign: TextAlign.end,
            style: theme.textTheme.labelSmall?.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
