import 'package:flutter/material.dart';

import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/utils/helpers/responsive_helper.dart';
import 'package:burrfy_kitchen/core/widgets/app_card.dart';
import 'package:burrfy_kitchen/core/widgets/app_shimmer.dart';

/// Shimmer placeholder matching the layout of [TiffinPlanCard] in a responsive grid.
class TiffinPlansShimmer extends StatelessWidget {
  const TiffinPlansShimmer({super.key, this.count = 6});

  final int count;

  @override
  Widget build(BuildContext context) {
    return ResponsiveWrap(
      minItemWidth: AppSizes.imgLg * 3,
      maxColumns: 3,
      children: List.generate(count, (_) => const TiffinPlanCardShimmer()),
    );
  }
}

class TiffinPlanCardShimmer extends StatelessWidget {
  const TiffinPlanCardShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppShimmer(
            height: 140,
            width: double.infinity,
            radius: AppSizes.cardRadiusSm,
          ),
          SizedBox(height: AppSizes.sm + AppSizes.xs),
          Row(
            children: [
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: AppShimmer(height: 18, width: 150, radius: 6),
                ),
              ),
              SizedBox(width: AppSizes.sm),
              AppShimmer(height: 24, width: 82, radius: 20),
            ],
          ),
          SizedBox(height: AppSizes.sm),
          AppShimmer(height: 22, width: 84, radius: 6),
          SizedBox(height: AppSizes.sm),
          AppShimmer(height: 13, width: double.infinity, radius: 6),
          SizedBox(height: 6),
          AppShimmer(height: 13, width: 180, radius: 6),
          SizedBox(height: AppSizes.sm + 2),
          Row(
            children: [
              AppShimmer(height: 22, width: 92, radius: 16),
              SizedBox(width: AppSizes.xs),
              AppShimmer(height: 22, width: 84, radius: 16),
            ],
          ),
          SizedBox(height: AppSizes.md),
          Row(
            children: [
              Expanded(
                child: AppShimmer(
                  height: 36,
                  width: double.infinity,
                  radius: AppSizes.buttonRadius,
                ),
              ),
              SizedBox(width: AppSizes.sm),
              AppShimmer(
                height: 36,
                width: 88,
                radius: AppSizes.buttonRadius,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
