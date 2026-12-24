import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:burrfy_kitchen/core/utils/constants/app_text.dart';
import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/utils/helpers/responsive_helper.dart';
import 'package:burrfy_kitchen/core/utils/validators/validators.dart';
import 'package:burrfy_kitchen/core/widgets/app_button.dart';
import '../../controllers/forgot_password_controller.dart';

class ForgotPasswordScreen extends StatelessWidget {
  const ForgotPasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ForgotPasswordController>();
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text(AppText.forgetPasswordTitle)),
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
                    color: AppColors.primary.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.lock_reset_rounded,
                    size: AppSizes.iconLg + AppSizes.md,
                    color: AppColors.primary,
                  ),
                ),
              ),
              const SizedBox(height: AppSizes.spaceBtwSections),
              Text(
                AppText.forgetPasswordTitle,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppSizes.xs),
              Text(
                AppText.forgetPasswordSubTitle,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: AppSizes.spaceBtwSections),
              Obx(
                () => Form(
                  key: controller.forgotPasswordFormKey,
                  child: TextFormField(
                    controller: controller.email,
                    autovalidateMode: controller.autoValidateMode.value,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.done,
                    onFieldSubmitted: (_) => controller.sendResetPasswordEmail(),
                    validator: AppValidators.email,
                    decoration: const InputDecoration(
                      labelText: AppText.email,
                      hintText: AppText.emailHint,
                      prefixIcon: Icon(Icons.email_outlined),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSizes.spaceBtwItems),
              Obx(
                () => AppButton(
                  label: AppText.sendCode,
                  expand: true,
                  isLoading: controller.isLoading.value,
                  onPressed: controller.sendResetPasswordEmail,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
