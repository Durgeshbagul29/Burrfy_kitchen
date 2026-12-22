import 'package:flutter/material.dart';

import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/utils/helpers/responsive_helper.dart';
import 'package:burrfy_kitchen/core/widgets/app_card.dart';
import 'package:burrfy_kitchen/core/widgets/app_shimmer.dart';

/// Shimmer placeholder matching the layout of [SubscriptionCard] in a responsive grid.
class TiffinShimmer extends StatelessWidget {
  const TiffinShimmer({super.key, this.count = 6});

  final int count;

  @override
  Widget build(BuildContext context) {
    return ResponsiveWrap(
      minItemWidth: AppSizes.imgLg * 3,
      maxColumns: 3,
      children: List.generate(count, (_) => const SubscriptionCardShimmer()),
    );
  }
}

class SubscriptionCardShimmer extends StatelessWidget {
  const SubscriptionCardShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final innerTint = theme.dividerColor.withValues(alpha: 0.25);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              AppShimmer(height: 20, width: 100, radius: 6),
              AppShimmer(height: 24, width: 82, radius: 20),
            ],
          ),
          const SizedBox(height: AppSizes.sm),
          const AppShimmer(height: 13, width: 135, radius: 6),
          const SizedBox(height: AppSizes.md),
          const Row(
            children: [
              AppShimmer(height: 36, width: 36, radius: 18),
              SizedBox(width: AppSizes.sm + 2),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppShimmer(height: 14, width: 140, radius: 6),
                    SizedBox(height: 6),
                    AppShimmer(height: 12, width: 110, radius: 6),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.md),
          Container(
            padding: const EdgeInsets.all(AppSizes.cardRadiusSm),
            decoration: BoxDecoration(
              color: innerTint,
              borderRadius: BorderRadius.circular(AppSizes.cardRadiusSm),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppShimmer(height: 15, width: 180, radius: 6),
                SizedBox(height: AppSizes.sm),
                AppShimmer(height: 13, width: 145, radius: 6),
                SizedBox(height: AppSizes.sm),
                Row(
                  children: [
                    AppShimmer(height: 22, width: 68, radius: 16),
                    SizedBox(width: AppSizes.xs),
                    AppShimmer(height: 22, width: 64, radius: 16),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSizes.md),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppShimmer(height: 11, width: 80, radius: 4),
                  SizedBox(height: 5),
                  AppShimmer(height: 20, width: 78, radius: 6),
                ],
              ),
              AppShimmer(height: 24, width: 72, radius: 20),
            ],
          ),
        ],
      ),
    );
  }
}
