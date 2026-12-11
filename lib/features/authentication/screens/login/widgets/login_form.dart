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

    return Form(
      key: controller.loginFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Obx(
            () => TextFormField(
              controller: controller.email,
              autovalidateMode: controller.autoValidateMode.value,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              validator: AppValidators.email,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.email_outlined),
                labelText: AppText.email,
                hintText: AppText.emailHint,
              ),
            ),
          ),
          const SizedBox(height: AppSizes.spaceBtwInputFields),
          Obx(
            () => TextFormField(
              controller: controller.password,
              autovalidateMode: controller.autoValidateMode.value,
              obscureText: controller.hidePassword.value,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => controller.login(),
              validator: (v) => AppValidators.password(v),
              decoration: InputDecoration(
                labelText: AppText.password,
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Obx(
                    () => Checkbox(
                      value: controller.rememberMe.value,
                      activeColor: AppColors.primary,
                      onChanged: (value) =>
                          controller.rememberMe.value = value ?? false,
                    ),
                  ),
                  GestureDetector(
                    onTap: () => controller.rememberMe.value =
                        !controller.rememberMe.value,
                    child: const Text(AppText.rememberMe),
                  ),
                ],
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
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.spaceBtwItems),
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
        ],
      ),
    );
  }
}
