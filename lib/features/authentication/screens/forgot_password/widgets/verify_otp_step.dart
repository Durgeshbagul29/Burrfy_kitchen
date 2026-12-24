import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:burrfy_kitchen/core/utils/constants/app_text.dart';
import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/widgets/app_button.dart';
import '../../../controllers/forgot_password_controller.dart';
import 'otp_pin_input.dart';

class VerifyOtpStep extends StatelessWidget {
  const VerifyOtpStep({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ForgotPasswordController>();
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: Container(
            width: AppSizes.imgLg,
            height: AppSizes.imgLg,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.mark_email_read_rounded,
              size: AppSizes.iconLg + AppSizes.md,
              color: AppColors.primary,
            ),
          ),
        ),
        const SizedBox(height: AppSizes.spaceBtwSections),
        Text(
          AppText.verifyOtpTitle,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppSizes.sm),
        Text(
          AppText.verifyOtpSubTitle,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: AppColors.textSecondary,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppSizes.xs),
        Obx(
          () => Text(
            controller.effectiveEmail,
            style: theme.textTheme.bodyLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(height: AppSizes.spaceBtwSections),
        Obx(
          () => OtpPinInput(
            key: controller.otpInputKey,
            length: ForgotPasswordController.otpLength,
            hasError: controller.otpError.value.isNotEmpty,
            enabled: !controller.isLoading.value,
            onChanged: controller.updateOtp,
            onCompleted: controller.verifyResetOtp,
          ),
        ),
        Obx(() {
          final error = controller.otpError.value;
          if (error.isEmpty) {
            return const SizedBox(height: AppSizes.spaceBtwSections);
          }
          return Padding(
            padding: const EdgeInsets.only(
              top: AppSizes.sm,
              bottom: AppSizes.lg,
            ),
            child: Text(
              error,
              style: theme.textTheme.bodySmall?.copyWith(
                color: AppColors.error,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
          );
        }),
        Obx(
          () => AppButton(
            label: AppText.verifyCode,
            expand: true,
            isLoading: controller.isLoading.value,
            onPressed: controller.verifyResetOtp,
          ),
        ),
        const SizedBox(height: AppSizes.lg),
        Obx(() {
          final seconds = controller.resendSeconds.value;
          return Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                AppText.didNotReceiveCode,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              if (seconds > 0)
                Text(
                  'Resend in ${seconds}s',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                )
              else
                GestureDetector(
                  onTap: controller.isLoading.value
                      ? null
                      : controller.resendResetPasswordEmail,
                  child: Text(
                    AppText.resendCode,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          );
        }),
      ],
    );
  }
}
