import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:burrfy_kitchen/core/routes/app_routes.dart';
import 'package:burrfy_kitchen/core/utils/constants/app_text.dart';
import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/utils/validators/validators.dart';
import 'package:burrfy_kitchen/core/widgets/app_button.dart';
import '../../../controllers/login_controller.dart';

class LoginForm extends StatelessWidget {
  const LoginForm({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<LoginController>();
    final theme = Theme.of(context);

    return Form(
      key: controller.loginFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            AppText.loginCardTitle,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSizes.xs),
          Text(
            AppText.loginCardSubtitle,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSizes.lg),

          // Email
          Text(
            AppText.emailLabel,
            style: theme.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppSizes.sm),
          Obx(
            () => TextFormField(
              controller: controller.email,
              autovalidateMode: controller.autoValidateMode.value,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              validator: AppValidators.email,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.email_outlined),
                hintText: AppText.emailHint,
              ),
            ),
          ),
          const SizedBox(height: AppSizes.spaceBtwInputFields),

          // Password
          Text(
            AppText.password,
            style: theme.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppSizes.sm),
          Obx(
            () => TextFormField(
              controller: controller.password,
              autovalidateMode: controller.autoValidateMode.value,
              obscureText: controller.hidePassword.value,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => controller.login(),
              validator: (v) => AppValidators.password(v),
              decoration: InputDecoration(
                hintText: AppText.passwordHint,
                prefixIcon: const Icon(Icons.lock_outline_rounded),
                suffixIcon: IconButton(
                  onPressed: () => controller.hidePassword.value =
                      !controller.hidePassword.value,
                  icon: Icon(
                    controller.hidePassword.value
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSizes.sm),

          // Remember me & Forgot Password
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              InkWell(
                borderRadius: BorderRadius.circular(AppSizes.borderRadiusMd),
                onTap: () =>
                    controller.rememberMe.value = !controller.rememberMe.value,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Obx(
                      () => Checkbox(
                        value: controller.rememberMe.value,
                        activeColor: AppColors.primary,
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        visualDensity: VisualDensity.compact,
                        onChanged: (value) =>
                            controller.rememberMe.value = value ?? false,
                      ),
                    ),
                    Text(
                      AppText.rememberMe,
                      style: theme.textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: () {
                  controller.clearFormErrors();
                  Get.toNamed(Routes.forgotPassword)?.then((_) {
                    controller.clearFormErrors();
                  });
                },
                child: Text(
                  AppText.forgetPassword,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.spaceBtwItems),

          // Primary Sign In Button
          Obx(
            () => AppButton(
              label: AppText.signIn,
              expand: true,
              isLoading: controller.isLoading.value,
              onPressed: controller.login,
            ),
          ),
          const SizedBox(height: AppSizes.sm),
          AppButton(
            label: AppText.useDemoCredentials,
            type: AppButtonType.text,
            expand: true,
            onPressed: controller.fillDemoCredentials,
          ),
          const SizedBox(height: AppSizes.lg),

          // Partner support footer
          Center(
            child: GestureDetector(
              onTap: controller.onPartnerSupportTap,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSizes.xs),
                child: Text.rich(
                  TextSpan(
                    text: AppText.needPartnerAccount,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
                      fontSize: AppSizes.fontSizeSm,
                    ),
                    children: [
                      TextSpan(
                        text: AppText.contactSupport,
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                          fontSize: AppSizes.fontSizeSm,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
