import 'package:flutter/material.dart';

import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/widgets/app_card.dart';
import 'package:burrfy_kitchen/core/widgets/app_shimmer.dart';

/// Shimmer placeholder matching the vertical list layout of [ReviewCard].
class ReviewsShimmer extends StatelessWidget {
  const ReviewsShimmer({super.key, this.itemCount = 5});

  final int itemCount;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (int i = 0; i < itemCount; i++) ...[
          const _ReviewCardShimmer(),
          if (i < itemCount - 1) const SizedBox(height: AppSizes.sm),
        ],
      ],
    );
  }
}

class _ReviewCardShimmer extends StatelessWidget {
  const _ReviewCardShimmer();

  @override
  Widget build(BuildContext context) {
    return const AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AppShimmer(height: 36, width: 36, radius: 18),
              SizedBox(width: AppSizes.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppShimmer(height: 14, width: 120, radius: 6),
                    SizedBox(height: 5),
                    AppShimmer(height: 11, width: 84, radius: 4),
                  ],
                ),
              ),
              SizedBox(width: AppSizes.sm),
              AppShimmer(height: 24, width: 52, radius: 12),
            ],
          ),
          SizedBox(height: AppSizes.sm),
          AppShimmer(height: 22, width: 132, radius: 12),
          SizedBox(height: AppSizes.sm),
          AppShimmer(height: 13, width: double.infinity, radius: 6),
          SizedBox(height: 6),
          AppShimmer(height: 13, width: 210, radius: 6),
        ],
      ),
    );
  }
}
