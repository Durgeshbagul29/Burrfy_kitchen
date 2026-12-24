import 'package:flutter/material.dart';

import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/utils/helpers/responsive_helper.dart';
import 'package:burrfy_kitchen/core/widgets/app_card.dart';
import 'package:burrfy_kitchen/core/widgets/app_shimmer.dart';

/// Shimmer placeholder matching the layout of [ProductCard] in a responsive grid.
class ItemsShimmer extends StatelessWidget {
  const ItemsShimmer({super.key, this.itemCount = 6});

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
      padding: EdgeInsets.all(10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppShimmer(
            height: 96,
            width: 96,
            radius: AppSizes.cardRadiusSm,
          ),
          SizedBox(width: AppSizes.sm + 4),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AppShimmer(height: 16, width: 140, radius: 6),
                          SizedBox(height: 4),
                          AppShimmer(height: 12, width: 88, radius: 6),
                        ],
                      ),
                    ),
                    SizedBox(width: 8),
                    AppShimmer(height: 22, width: 18, radius: 6),
                  ],
                ),
                SizedBox(height: 10),
                Row(
                  children: [
                    AppShimmer(height: 18, width: 68, radius: 6),
                    SizedBox(width: 6),
                    AppShimmer(height: 12, width: 42, radius: 4),
                  ],
                ),
                SizedBox(height: 10),
                Row(
                  children: [
                    AppShimmer(height: 18, width: 48, radius: 6),
                    SizedBox(width: 6),
                    AppShimmer(height: 14, width: 54, radius: 4),
                    Spacer(),
                    AppShimmer(height: 28, width: 48, radius: 14),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
