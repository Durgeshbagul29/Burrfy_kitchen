import 'package:flutter/material.dart';

import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/utils/formatters/date_formatter.dart';
import 'package:burrfy_kitchen/core/widgets/app_card.dart';
import 'package:burrfy_kitchen/core/widgets/app_status_badge.dart';
import '../../../../../models/review_model.dart';

class ReviewCard extends StatelessWidget {
  const ReviewCard({
    super.key,
    required this.review,
    this.onFilterByFood,
  });

  final ReviewModel review;
  final VoidCallback? onFilterByFood;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final secondary =
        theme.textTheme.bodySmall?.copyWith(color: AppColors.textSecondary);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: AppColors.primary.withValues(alpha: 0.12),
                child: Text(
                  (review.customerName?.isNotEmpty == true
                          ? review.customerName![0]
                          : 'C')
                      .toUpperCase(),
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: AppSizes.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      review.customerName ?? 'Customer',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (review.createdAt != null)
                      Text(
                        DateFormatter.date(review.createdAt!),
                        style: secondary,
                      ),
                  ],
                ),
              ),
              AppStatusBadge(
                label: review.rating.toStringAsFixed(1),
                color: review.rating >= 4
                    ? AppColors.success
                    : review.rating >= 3
                        ? AppColors.warning
                        : AppColors.error,
                icon: Icons.star_rounded,
              ),
            ],
          ),
          if (review.foodName != null && review.foodName!.isNotEmpty) ...[
            const SizedBox(height: AppSizes.sm),
            InkWell(
              onTap: onFilterByFood,
              borderRadius: BorderRadius.circular(AppSizes.sm),
              splashFactory: NoSplash.splashFactory,
              splashColor: Colors.transparent,
              highlightColor: Colors.transparent,
              hoverColor: Colors.transparent,
              focusColor: Colors.transparent,
              overlayColor: const WidgetStatePropertyAll(Colors.transparent),
              child: AppStatusBadge(
                label: review.foodName!,
                color: AppColors.info,
                icon: Icons.restaurant_menu_rounded,
              ),
            ),
          ],
          if (review.comment != null && review.comment!.trim().isNotEmpty) ...[
            const SizedBox(height: AppSizes.sm),
            Text(
              review.comment!.trim(),
              style: theme.textTheme.bodyMedium,
            ),
          ],
        ],
      ),
    );
  }
}
