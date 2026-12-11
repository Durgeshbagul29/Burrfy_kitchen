import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:burrfy_kitchen/core/utils/constants/app_constants.dart';
import 'package:burrfy_kitchen/core/utils/constants/app_text.dart';
import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import '../../controllers/onboarding_controller.dart';
import 'widgets/onboarding_dots_navigation.dart';
import 'widgets/onboarding_next_button.dart';
import 'widgets/onboarding_page_view.dart';
import 'widgets/onboarding_skip_button.dart';
import 'widgets/onboarding_started_button.dart';

class OnBoardingScreen extends StatelessWidget {
  const OnBoardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<OnBoardingController>();

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSizes.defaultSpace),
          child: Stack(
            children: [
              PageView(
                controller: controller.pageController,
                onPageChanged: controller.updatePageIndicator,
                children: const [
                  OnboardingPageView(
                    icon: Icons.receipt_long_rounded,
                    badgeIcon: Icons.check_circle_rounded,
                    accentColor: AppColors.primary,
                    title: AppText.onboardingTitle1,
                    subTitle: AppText.onboardingSubTitle1,
                  ),
                  OnboardingPageView(
                    icon: Icons.lunch_dining_rounded,
                    badgeIcon: Icons.soup_kitchen_rounded,
                    accentColor: AppColors.secondary,
                    title: AppText.onboardingTitle2,
                    subTitle: AppText.onboardingSubTitle2,
                  ),
                  OnboardingPageView(
                    icon: Icons.notifications_active_rounded,
                    badgeIcon: Icons.bolt_rounded,
                    accentColor: AppColors.info,
                    title: AppText.onboardingTitle3,
                    subTitle: AppText.onboardingSubTitle3,
                  ),
                ],
              ),
              const OnboardingDotsNavigation(),
              Positioned(
                left: 0,
                right: 0,
                bottom: AppSizes.spaceBtwItems,
                child: Obx(() {
                  final isLast = controller.currentIndex.value ==
                      OnBoardingController.pageCount - 1;
                  return AnimatedSwitcher(
                    duration: AppConstants.shortDelay,
                    transitionBuilder: (child, animation) {
                      return FadeTransition(
                        opacity: animation,
                        child: SizeTransition(
                          sizeFactor: animation,
                          axis: Axis.horizontal,
                          child: child,
                        ),
                      );
                    },
                    child: isLast
                        ? const SizedBox(
                            key: ValueKey('started'),
                            width: double.infinity,
                            child: OnboardingStartedButton(),
                          )
                        : const Row(
                            key: ValueKey('skip-next'),
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              OnboardingSkipButton(),
                              OnboardingNextButton(),
                            ],
                          ),
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
