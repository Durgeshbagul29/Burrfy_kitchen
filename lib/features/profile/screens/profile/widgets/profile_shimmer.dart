import 'package:flutter/material.dart';

import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/utils/helpers/responsive_helper.dart';
import 'package:burrfy_kitchen/core/widgets/app_shimmer.dart';

class ProfileShimmer extends StatelessWidget {
  const ProfileShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ContentContainer(
      maxWidth: AppSizes.imgXXl * 5,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppSizes.cardRadiusLg),
            child: Container(
              decoration: BoxDecoration(
                color: theme.cardColor,
                border: Border.all(color: theme.dividerColor),
                borderRadius: BorderRadius.circular(AppSizes.cardRadiusLg),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      const AspectRatio(
                        aspectRatio: 3 / 1,
                        child: AppShimmer(
                          height: double.infinity,
                          width: double.infinity,
                          radius: 0,
                        ),
                      ),
                      Positioned(
                        left: AppSizes.md + AppSizes.xs,
                        bottom: -(AppSizes.imgMd + AppSizes.sm) / 2,
                        child: Container(
                          width: AppSizes.imgMd + AppSizes.sm,
                          height: AppSizes.imgMd + AppSizes.sm,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: theme.cardColor,
                              width: AppSizes.xs,
                            ),
                          ),
                          child: const AppShimmer(
                            height: AppSizes.imgMd + AppSizes.sm,
                            width: AppSizes.imgMd + AppSizes.sm,
                            radius: (AppSizes.imgMd + AppSizes.sm) / 2,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const Padding(
                    padding: EdgeInsets.fromLTRB(
                      AppSizes.md + AppSizes.xs,
                      AppSizes.imgSm + AppSizes.xs,
                      AppSizes.md + AppSizes.xs,
                      AppSizes.md + AppSizes.xs,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              AppShimmer(height: 24, width: 200),
                              SizedBox(height: AppSizes.xs),
                              AppShimmer(height: 16, width: 120),
                            ],
                          ),
                        ),
                        AppShimmer(height: 36, width: 120, radius: 12),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSizes.md),
          const TwoColumnLayout(
            left: [
              AppShimmer(height: 240),
            ],
            right: [
              AppShimmer(height: 240),
            ],
          ),
        ],
      ),
    );
  }
}
