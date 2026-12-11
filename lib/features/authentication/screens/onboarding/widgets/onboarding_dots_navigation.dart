import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:burrfy_kitchen/core/utils/constants/app_constants.dart';
import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import '../../../controllers/onboarding_controller.dart';

class OnboardingDotsNavigation extends StatelessWidget {
  const OnboardingDotsNavigation({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = OnBoardingController.instance;

    return Positioned(
      bottom: AppSizes.navBarHeight + AppSizes.md,
      left: 0,
      right: 0,
      child: Obx(
        () => Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(OnBoardingController.pageCount, (index) {
            final isSelected = controller.currentIndex.value == index;
            return GestureDetector(
              onTap: () => controller.dotNavigationClick(index),
              child: AnimatedContainer(
                duration: AppConstants.shortDelay,
                margin: const EdgeInsets.symmetric(horizontal: AppSizes.xs),
                height: AppSizes.sm,
                width: isSelected ? AppSizes.lg : AppSizes.sm,
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.primary
                      : AppColors.textSecondary.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(AppSizes.borderRadiusLg),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}
