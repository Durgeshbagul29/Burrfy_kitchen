import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/utils/helpers/responsive_helper.dart';
import 'package:burrfy_kitchen/core/widgets/app_button.dart';
import 'package:burrfy_kitchen/core/widgets/app_empty_state.dart';
import '../../controllers/kitchen_reviews_controller.dart';
import 'widgets/kitchen_review_card.dart';
import 'widgets/kitchen_reviews_shimmer.dart';
import 'widgets/ratings_summary_card.dart';

class KitchenReviewsScreen extends GetView<KitchenReviewsController> {
  const KitchenReviewsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kitchen Reviews'),
        actions: [
          Obx(() => IconButton(
                tooltip: 'Refresh',
                onPressed: controller.isLoading.value
                    ? null
                    : () => controller.loadReviews(refresh: true),
                icon: const Icon(Icons.refresh_rounded),
              )),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Obx(() {
          if (controller.isLoading.value && controller.reviews.isEmpty) {
            return const SingleChildScrollView(
              padding: EdgeInsets.all(AppSizes.md),
              child: KitchenReviewsShimmer(),
            );
          }

          final error = controller.errorMessage.value;
          if (error != null && controller.reviews.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(AppSizes.lg),
                child: AppEmptyState(
                  icon: Icons.error_outline_rounded,
                  title: 'Could not load reviews',
                  message: error,
                  action: AppButton(
                    label: 'Retry',
                    icon: Icons.refresh_rounded,
                    onPressed: () => controller.loadReviews(refresh: true),
                  ),
                ),
              ),
            );
          }

          if (controller.reviews.isEmpty) {
            return RefreshIndicator(
              onRefresh: () => controller.loadReviews(refresh: true),
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(AppSizes.lg),
                children: const [
                  SizedBox(height: 80),
                  AppEmptyState(
                    icon: Icons.reviews_outlined,
                    title: 'No kitchen reviews yet',
                    message:
                        'Customer ratings and feedback for your dishes will appear here.',
                  ),
                ],
              ),
            );
          }

          final distribution = controller.ratingDistribution;
          final activeStar = controller.selectedStarFilter.value;
          final filtered = controller.filteredReviews;

          return RefreshIndicator(
            onRefresh: () => controller.loadReviews(refresh: true),
            child: ContentContainer(
              maxWidth: AppSizes.maxContentWidth,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  RatingsSummaryCard(
                    averageRating: controller.averageRating,
                    totalCount: controller.displayTotalCount,
                    loadedCount: controller.reviews.length,
                    distribution: distribution,
                  ),
                  const SizedBox(height: AppSizes.md),

                  // Star filter chips
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _FilterChipItem(
                          label: 'All (${controller.reviews.length})',
                          selected: activeStar == null,
                          onTap: () => controller.setStarFilter(null),
                        ),
                        for (var star = 5; star >= 1; star--) ...[
                          const SizedBox(width: AppSizes.sm),
                          _FilterChipItem(
                            label: '$star (${distribution[star] ?? 0})',
                            showStar: true,
                            selected: activeStar == star,
                            onTap: () => controller.setStarFilter(
                              activeStar == star ? null : star,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSizes.md),

                  // Section label
                  Row(
                    children: [
                      Text(
                        activeStar == null
                            ? 'Customer Reviews'
                            : '$activeStar-Star Reviews',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        'Showing ${filtered.length} of ${controller.displayTotalCount}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSizes.sm + AppSizes.xs),

                  if (filtered.isEmpty)
                    AppEmptyState(
                      icon: Icons.filter_list_off_rounded,
                      title: 'No $activeStar-star reviews',
                      message:
                          'Try selecting a different rating filter to view more feedback.',
                      action: AppButton(
                        label: 'Show All Reviews',
                        type: AppButtonType.outlined,
                        onPressed: () => controller.setStarFilter(null),
                      ),
                    )
                  else ...[
                    for (final review in filtered) ...[
                      KitchenReviewCard(review: review),
                      const SizedBox(height: AppSizes.sm + AppSizes.xs),
                    ],
                    if (controller.hasMore.value && activeStar == null) ...[
                      const SizedBox(height: AppSizes.xs),
                      AppButton(
                        label: 'Load More Reviews',
                        type: AppButtonType.outlined,
                        expand: true,
                        isLoading: controller.isLoadingMore.value,
                        onPressed: controller.loadMore,
                      ),
                    ],
                  ],
                  const SizedBox(height: AppSizes.md),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _FilterChipItem extends StatelessWidget {
  const _FilterChipItem({
    required this.label,
    required this.selected,
    required this.onTap,
    this.showStar = false,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final bool showStar;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final bgColor = selected
        ? AppColors.primary
        : (isDark ? AppColors.darkCard : AppColors.card);
    final fgColor = selected
        ? Colors.white
        : (isDark ? AppColors.darkText : AppColors.textPrimary);

    return Material(
      color: bgColor,
      borderRadius: BorderRadius.circular(99),
      child: InkWell(
        borderRadius: BorderRadius.circular(99),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSizes.sm + AppSizes.xs + 2,
            vertical: AppSizes.sm,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(99),
            border: Border.all(
              color: selected ? AppColors.primary : theme.dividerColor,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (showStar) ...[
                Icon(
                  Icons.star_rounded,
                  size: 14,
                  color: selected ? Colors.white : AppColors.warning,
                ),
                const SizedBox(width: 4),
              ],
              Text(
                label,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: fgColor,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
