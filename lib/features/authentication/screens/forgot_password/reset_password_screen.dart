import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:burrfy_kitchen/core/routes/app_routes.dart';
import 'package:burrfy_kitchen/core/utils/constants/app_text.dart';
import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/utils/helpers/responsive_helper.dart';
import 'package:burrfy_kitchen/core/widgets/app_button.dart';
import '../../controllers/forgot_password_controller.dart';

class ResetPasswordScreen extends StatelessWidget {
  const ResetPasswordScreen({super.key, this.email});

  final String? email;

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ForgotPasswordController>();
    final theme = Theme.of(context);
    final targetEmail =
        email ?? (Get.arguments as String?) ?? AppText.emailHint;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            onPressed: () => Get.offAllNamed(Routes.login),
            icon: const Icon(Icons.close_rounded),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: ContentContainer(
          maxWidth: AppSizes.authFormMaxWidth,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: AppSizes.imgLg,
                  height: AppSizes.imgLg,
                  decoration: BoxDecoration(
                    color: AppColors.success.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.mark_email_read_rounded,
                    size: AppSizes.iconLg + AppSizes.md,
                    color: AppColors.success,
                  ),
                ),
              ),
              const SizedBox(height: AppSizes.spaceBtwSections),
              Text(
                AppText.resetPasswordTitle,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSizes.sm),
              Text(
                targetEmail,
                style: theme.textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSizes.sm),
              Text(
                AppText.resetPasswordSubTitle,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSizes.spaceBtwSections),
              AppButton(
                label: AppText.done,
                expand: true,
                onPressed: () => Get.offAllNamed(Routes.login),
              ),
              const SizedBox(height: AppSizes.sm),
              Obx(
                () => AppButton(
                  label: AppText.resendEmail,
                  type: AppButtonType.text,
                  expand: true,
                  isLoading: controller.isLoading.value,
                  onPressed: () =>
                      controller.resendResetPasswordEmail(targetEmail),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
