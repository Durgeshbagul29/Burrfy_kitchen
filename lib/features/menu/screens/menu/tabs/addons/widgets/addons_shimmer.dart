import 'package:flutter/material.dart';

import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/utils/helpers/responsive_helper.dart';
import 'package:burrfy_kitchen/core/widgets/app_card.dart';
import 'package:burrfy_kitchen/core/widgets/app_shimmer.dart';

/// Shimmer placeholder matching the layout of [AddonCard] in a responsive grid.
class AddonsShimmer extends StatelessWidget {
  const AddonsShimmer({super.key, this.itemCount = 6});

  final int itemCount;

  @override
  Widget build(BuildContext context) {
    return ResponsiveWrap(
      minItemWidth: AppSizes.imgLg * 2.5,
      maxColumns: 3,
      children: List.generate(itemCount, (_) => const _AddonCardShimmer()),
    );
  }
}

class _AddonCardShimmer extends StatelessWidget {
  const _AddonCardShimmer();

  @override
  Widget build(BuildContext context) {
    return const AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: AppShimmer(height: 18, width: 136, radius: 6),
                ),
              ),
              SizedBox(width: AppSizes.sm),
              AppShimmer(height: 28, width: 48, radius: 14),
            ],
          ),
          SizedBox(height: AppSizes.xs),
          Row(
            children: [
              AppShimmer(height: 22, width: 72, radius: 6),
              SizedBox(width: AppSizes.sm),
              AppShimmer(height: 22, width: 58, radius: 12),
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
                width: 92,
                radius: AppSizes.buttonRadius,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
