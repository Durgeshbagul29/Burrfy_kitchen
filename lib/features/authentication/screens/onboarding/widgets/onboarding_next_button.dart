import 'package:flutter/material.dart';

import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import '../../../controllers/onboarding_controller.dart';

class OnboardingNextButton extends StatelessWidget {
  const OnboardingNextButton({super.key});

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: AppSizes.buttonHeight / 2,
      backgroundColor: AppColors.primary,
      child: IconButton(
        onPressed: OnBoardingController.instance.nextPage,
        icon: const Icon(
          Icons.arrow_forward_ios_rounded,
          color: Colors.white,
          size: AppSizes.iconMd,
        ),
      ),
    );
  }
}
