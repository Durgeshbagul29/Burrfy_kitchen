import 'package:flutter/material.dart';

import 'package:burrfy_kitchen/core/utils/constants/app_text.dart';
import 'package:burrfy_kitchen/core/widgets/app_button.dart';
import '../../../controllers/onboarding_controller.dart';

class OnboardingStartedButton extends StatelessWidget {
  const OnboardingStartedButton({super.key});

  @override
  Widget build(BuildContext context) {
    return AppButton(
      label: AppText.getStarted,
      expand: true,
      icon: Icons.arrow_forward_rounded,
      onPressed: OnBoardingController.instance.nextPage,
    );
  }
}
