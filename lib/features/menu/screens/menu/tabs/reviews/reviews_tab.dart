import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/utils/helpers/responsive_helper.dart';
import 'package:burrfy_kitchen/core/widgets/app_button.dart';
import 'package:burrfy_kitchen/core/widgets/app_empty_state.dart';
import '../../../../controllers/menu_controller.dart';
import '../../widgets/menu_pagination_footer.dart';
import 'widgets/review_card.dart';
import 'widgets/reviews_shimmer.dart';

class ReviewsTab extends StatelessWidget {
  const ReviewsTab({
    super.key,
    required this.controller,
    required this.scrollController,
  });

  final KitchenMenuController controller;
  final ScrollController scrollController;

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final pad = ResponsiveHelper.isMobile(context) ? AppSizes.md : AppSizes.lg;

    return RefreshIndicator(
      onRefresh: () => c.loadReviews(refresh: true),
      child: SingleChildScrollView(
        controller: scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.all(pad),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppSizes.maxContentWidth,
            ),
            child: Obx(() {
              final foodId = c.selectedReviewFoodId.value;
              if (c.isReviewsLoading.value) {
                return const ReviewsShimmer();
              }
              final error = c.reviewsError.value;
              if (error != null && c.reviews.isEmpty) {
                return AppEmptyState(
                  icon: Icons.error_outline_rounded,
                  title: 'Could not load reviews',
                  message: error,
                  action: AppButton(
                    label: 'Retry',
                    icon: Icons.refresh_rounded,
                    onPressed: () => c.loadReviews(refresh: true),
                  ),
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (foodId != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSizes.sm),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: InputChip(
                          label: Text('Filtered by Food #$foodId'),
                          onDeleted: c.clearReviewFoodFilter,
                        ),
                      ),
                    ),
                  if (c.reviews.isEmpty)
                    const AppEmptyState(
                      icon: Icons.reviews_outlined,
                      title: 'No reviews yet',
                      message: 'Customer food reviews will appear here.',
                    )
                  else ...[
                    for (final r in c.reviews) ...[
                      ReviewCard(
                        review: r,
                        onFilterByFood: r.foodId != null
                            ? () => c.loadReviews(
                                  refresh: true,
                                  foodId: r.foodId,
                                )
                            : null,
                      ),
                      const SizedBox(height: AppSizes.sm),
                    ],
                    const SizedBox(height: AppSizes.sm),
                    MenuPaginationFooter(
                      isLoadingMore: c.isReviewsLoadingMore.value,
                      hasMore: c.hasMoreReviews.value,
                      count: c.reviews.length,
                      total: c.totalReviews.value,
                      noun: 'review',
                      onLoadMore: c.loadMoreReviews,
                    ),
                  ],
                  const SizedBox(height: AppSizes.xl),
                ],
              );
            }),
          ),
        ),
      ),
    );
  }
}
