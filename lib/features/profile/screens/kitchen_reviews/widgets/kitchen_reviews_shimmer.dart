import 'package:flutter/material.dart';

import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/widgets/app_shimmer.dart';

class KitchenReviewsShimmer extends StatelessWidget {
  const KitchenReviewsShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const AppShimmer(
          width: double.infinity,
          height: 132,
          radius: AppSizes.cardRadiusMd,
        ),
        const SizedBox(height: AppSizes.md),
        Row(
          children: List.generate(
            4,
            (i) => Padding(
              padding: const EdgeInsets.only(right: AppSizes.sm),
              child: AppShimmer(
                width: 68,
                height: 34,
                radius: 99,
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSizes.md),
        for (var i = 0; i < 4; i++) ...[
          const AppShimmer(
            width: double.infinity,
            height: 158,
            radius: AppSizes.cardRadiusMd,
          ),
          const SizedBox(height: AppSizes.sm + AppSizes.xs),
        ],
      ],
    );
  }
}
