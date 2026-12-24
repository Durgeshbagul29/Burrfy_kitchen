import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:burrfy_kitchen/core/utils/constants/app_text.dart';
import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/utils/helpers/responsive_helper.dart';
import '../../controllers/forgot_password_controller.dart';
import 'widgets/new_password_step.dart';
import 'widgets/reset_step_indicator.dart';
import 'widgets/verify_otp_step.dart';

class ResetPasswordScreen extends StatelessWidget {
  const ResetPasswordScreen({super.key, this.email});

  final String? email;

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ForgotPasswordController>();

    return Scaffold(
      appBar: AppBar(
        title: Obx(
          () => Text(
            controller.isOtpVerified.value
                ? AppText.newPasswordTitle
                : AppText.verifyOtpTitle,
          ),
        ),
        actions: [
          IconButton(
            onPressed: controller.returnToLogin,
            icon: const Icon(Icons.close_rounded),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          child: ContentContainer(
            maxWidth: AppSizes.authFormMaxWidth,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Obx(
                  () => ResetStepIndicator(
                    currentStep: controller.isOtpVerified.value ? 2 : 1,
                  ),
                ),
                const SizedBox(height: AppSizes.spaceBtwSections),
                Obx(
                  () => AnimatedSwitcher(
                    duration: const Duration(milliseconds: 250),
                    child: controller.isOtpVerified.value
                        ? const NewPasswordStep(key: ValueKey('password_step'))
                        : const VerifyOtpStep(key: ValueKey('otp_step')),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
