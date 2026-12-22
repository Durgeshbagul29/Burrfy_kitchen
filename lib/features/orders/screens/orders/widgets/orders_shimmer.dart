import 'package:flutter/material.dart';

import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/utils/helpers/responsive_helper.dart';
import 'package:burrfy_kitchen/core/widgets/app_card.dart';
import 'package:burrfy_kitchen/core/widgets/app_shimmer.dart';

/// Shimmer placeholder matching the layout of [OrderCard] in a responsive grid.
class OrdersShimmer extends StatelessWidget {
  const OrdersShimmer({super.key, this.count = 6});

  final int count;

  @override
  Widget build(BuildContext context) {
    return ResponsiveWrap(
      minItemWidth: AppSizes.imgLg * 3,
      maxColumns: 3,
      children: List.generate(count, (_) => const OrderCardShimmer()),
    );
  }
}

class OrderCardShimmer extends StatelessWidget {
  const OrderCardShimmer({super.key});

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
              AppShimmer(height: 24, width: 88, radius: 20),
            ],
          ),
          const SizedBox(height: AppSizes.sm),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              AppShimmer(height: 13, width: 130, radius: 6),
              AppShimmer(height: 20, width: 72, radius: 12),
            ],
          ),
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
                    AppShimmer(height: 12, width: 105, radius: 6),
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
              children: [
                _ShimmerItemRow(width: 140),
                SizedBox(height: AppSizes.sm),
                _ShimmerItemRow(width: 110),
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
                  AppShimmer(height: 11, width: 42, radius: 4),
                  SizedBox(height: 5),
                  AppShimmer(height: 20, width: 76, radius: 6),
                ],
              ),
              AppShimmer(height: 24, width: 92, radius: 20),
            ],
          ),
          const SizedBox(height: AppSizes.md),
          const AppShimmer(
            height: 38,
            width: double.infinity,
            radius: AppSizes.buttonRadius,
          ),
        ],
      ),
    );
  }
}

class _ShimmerItemRow extends StatelessWidget {
  const _ShimmerItemRow({required this.width});

  final double width;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const AppShimmer(height: 20, width: 28, radius: 6),
        const SizedBox(width: AppSizes.sm),
        Expanded(
          child: Align(
            alignment: Alignment.centerLeft,
            child: AppShimmer(height: 13, width: width, radius: 6),
          ),
        ),
        const SizedBox(width: AppSizes.sm),
        const AppShimmer(height: 13, width: 48, radius: 6),
      ],
    );
  }
}
