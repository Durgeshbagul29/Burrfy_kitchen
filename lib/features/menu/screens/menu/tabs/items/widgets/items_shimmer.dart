import 'package:flutter/material.dart';

import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/utils/helpers/responsive_helper.dart';
import 'package:burrfy_kitchen/core/widgets/app_card.dart';
import 'package:burrfy_kitchen/core/widgets/app_shimmer.dart';

/// Shimmer placeholder matching the layout of [ProductCard] in a responsive grid.
class ItemsShimmer extends StatelessWidget {
  const ItemsShimmer({super.key, this.itemCount = 4});

  final int itemCount;

  @override
  Widget build(BuildContext context) {
    return ResponsiveWrap(
      minItemWidth: AppSizes.imgLg * 3,
      maxColumns: 3,
      children: List.generate(itemCount, (_) => const _ProductCardShimmer()),
    );
  }
}

class _ProductCardShimmer extends StatelessWidget {
  const _ProductCardShimmer();

  @override
  Widget build(BuildContext context) {
    return const AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 16 / 9,
            child: AppShimmer(
              height: double.infinity,
              width: double.infinity,
              radius: AppSizes.cardRadiusSm,
            ),
          ),
          SizedBox(height: AppSizes.sm + AppSizes.xs),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppShimmer(height: 18, width: 150, radius: 6),
                    SizedBox(height: 6),
                    AppShimmer(height: 12, width: 96, radius: 6),
                  ],
                ),
              ),
              SizedBox(width: AppSizes.xs),
              AppShimmer(height: 28, width: 48, radius: 14),
            ],
          ),
          SizedBox(height: AppSizes.sm),
          Row(
            children: [
              AppShimmer(height: 22, width: 80, radius: 6),
              SizedBox(width: AppSizes.sm),
              AppShimmer(height: 12, width: 46, radius: 4),
              SizedBox(width: AppSizes.sm),
              AppShimmer(height: 20, width: 62, radius: 12),
            ],
          ),
          SizedBox(height: AppSizes.sm),
          AppShimmer(height: 12, width: double.infinity, radius: 6),
          SizedBox(height: 6),
          AppShimmer(height: 12, width: 180, radius: 6),
          SizedBox(height: AppSizes.sm),
          Row(
            children: [
              AppShimmer(height: 22, width: 58, radius: 12),
              SizedBox(width: AppSizes.xs),
              AppShimmer(height: 22, width: 52, radius: 12),
              SizedBox(width: AppSizes.xs),
              AppShimmer(height: 22, width: 66, radius: 12),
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
              SizedBox(width: AppSizes.xs),
              AppShimmer(
                height: 36,
                width: 38,
                radius: AppSizes.buttonRadius,
              ),
              SizedBox(width: AppSizes.xs),
              AppShimmer(
                height: 36,
                width: 38,
                radius: AppSizes.buttonRadius,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
