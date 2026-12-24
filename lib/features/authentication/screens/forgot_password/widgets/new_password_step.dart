import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:burrfy_kitchen/core/utils/constants/app_text.dart';
import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/utils/validators/validators.dart';
import 'package:burrfy_kitchen/core/widgets/app_button.dart';
import '../../../controllers/forgot_password_controller.dart';

class NewPasswordStep extends StatelessWidget {
  const NewPasswordStep({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ForgotPasswordController>();
    final theme = Theme.of(context);

    return Form(
      key: controller.resetPasswordFormKey,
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
                Icons.verified_user_rounded,
                size: AppSizes.iconLg + AppSizes.md,
                color: AppColors.success,
              ),
            ),
          ),
          const SizedBox(height: AppSizes.spaceBtwSections),
          Text(
            AppText.newPasswordTitle,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSizes.sm),
          Text(
            AppText.newPasswordSubTitle,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: AppColors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSizes.spaceBtwSections),
          Text(
            AppText.newPassword,
            style: theme.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppSizes.sm),
          Obx(
            () => TextFormField(
              controller: controller.newPassword,
              autovalidateMode: controller.resetAutoValidateMode.value,
              obscureText: controller.hideNewPassword.value,
              textInputAction: TextInputAction.next,
              validator: AppValidators.password,
              decoration: InputDecoration(
                hintText: AppText.newPasswordHint,
                prefixIcon: const Icon(Icons.lock_outline_rounded),
                suffixIcon: IconButton(
                  onPressed: controller.toggleNewPasswordVisibility,
                  icon: Icon(
                    controller.hideNewPassword.value
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSizes.spaceBtwInputFields),
          Text(
            AppText.confirmPassword,
            style: theme.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppSizes.sm),
          Obx(
            () => TextFormField(
              controller: controller.confirmPassword,
              autovalidateMode: controller.resetAutoValidateMode.value,
              obscureText: controller.hideConfirmPassword.value,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => controller.submitNewPassword(),
              validator: controller.validateConfirmPassword,
              decoration: InputDecoration(
                hintText: AppText.confirmPasswordHint,
                prefixIcon: const Icon(Icons.lock_reset_rounded),
                suffixIcon: IconButton(
                  onPressed: controller.toggleConfirmPasswordVisibility,
                  icon: Icon(
                    controller.hideConfirmPassword.value
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSizes.spaceBtwSections),
          Obx(
            () => AppButton(
              label: AppText.resetPassword,
              expand: true,
              isLoading: controller.isLoading.value,
              onPressed: controller.submitNewPassword,
            ),
          ),
        ],
      ),
    );
  }
}
