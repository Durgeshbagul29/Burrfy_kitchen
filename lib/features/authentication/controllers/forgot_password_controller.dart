import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:burrfy_kitchen/core/routes/app_routes.dart';
import 'package:burrfy_kitchen/core/utils/constants/app_constants.dart';
import 'package:burrfy_kitchen/core/utils/popups/loaders.dart';

class ForgotPasswordController extends GetxController {
  static ForgotPasswordController get instance =>
      Get.find<ForgotPasswordController>();

  final email = TextEditingController();
  final isLoading = false.obs;
  final autoValidateMode = AutovalidateMode.disabled.obs;
  final forgotPasswordFormKey = GlobalKey<FormState>();

  Future<void> sendResetPasswordEmail() async {
    autoValidateMode.value = AutovalidateMode.onUserInteraction;
    if (!(forgotPasswordFormKey.currentState?.validate() ?? false)) return;

    final targetEmail = email.text.trim();
    isLoading.value = true;
    try {
      await Future<void>.delayed(AppConstants.mockDelay);
      AppLoaders.successSnackBar(
        title: 'Email Sent',
        message: 'Password reset link sent to $targetEmail',
      );
      Get.toNamed(Routes.resetPassword, arguments: targetEmail);
    } catch (e) {
      AppLoaders.errorSnackBar(
        title: 'Request Failed',
        message: 'Could not send reset email. Please try again.',
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> resendResetPasswordEmail(String targetEmail) async {
    isLoading.value = true;
    try {
      await Future<void>.delayed(AppConstants.mockDelay);
      AppLoaders.successSnackBar(
        title: 'Email Resent',
        message: 'Password reset link resent to $targetEmail',
      );
    } catch (e) {
      AppLoaders.errorSnackBar(
        title: 'Request Failed',
        message: 'Could not resend email. Please try again.',
      );
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    email.dispose();
    super.onClose();
  }
}
