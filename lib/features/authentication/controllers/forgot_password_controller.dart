import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:burrfy_kitchen/core/network/api_exceptions.dart';
import 'package:burrfy_kitchen/core/routes/app_routes.dart';
import 'package:burrfy_kitchen/core/utils/popups/loaders.dart';
import '../models/auth_models.dart';
import '../repositories/auth_repository.dart';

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
      await Get.find<AuthRepository>().forgotPassword(targetEmail);
      AppLoaders.successSnackBar(
        title: 'Email Sent',
        message: 'Password reset link sent to $targetEmail',
      );
      Get.toNamed(Routes.resetPassword, arguments: targetEmail);
    } on ApiException catch (e) {
      AppLoaders.errorSnackBar(
        title: 'Request Failed',
        message: e.message,
      );
    } catch (_) {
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
      await Get.find<AuthRepository>().forgotPassword(targetEmail);
      AppLoaders.successSnackBar(
        title: 'Email Resent',
        message: 'Password reset link resent to $targetEmail',
      );
    } on ApiException catch (e) {
      AppLoaders.errorSnackBar(
        title: 'Request Failed',
        message: e.message,
      );
    } catch (_) {
      AppLoaders.errorSnackBar(
        title: 'Request Failed',
        message: 'Could not resend email. Please try again.',
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> verifyResetOtp(String targetEmail, String otp) async {
    isLoading.value = true;
    try {
      await Get.find<AuthRepository>().verifyResetToken(targetEmail, otp);
      return true;
    } on ApiException catch (e) {
      AppLoaders.errorSnackBar(title: 'Verification Failed', message: e.message);
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> submitNewPassword({
    required String targetEmail,
    required String otp,
    required String newPassword,
    required String confirmPassword,
  }) async {
    isLoading.value = true;
    try {
      await Get.find<AuthRepository>().resetPassword(
        ResetPasswordRequest(
          email: targetEmail,
          resetToken: otp,
          password: newPassword,
          confirmPassword: confirmPassword,
        ),
      );
      AppLoaders.successSnackBar(
        title: 'Password Reset',
        message: 'Your password has been reset successfully.',
      );
      return true;
    } on ApiException catch (e) {
      AppLoaders.errorSnackBar(title: 'Reset Failed', message: e.message);
      return false;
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
