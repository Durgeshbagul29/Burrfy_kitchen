import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:burrfy_kitchen/core/network/api_exceptions.dart';
import 'package:burrfy_kitchen/core/routes/app_routes.dart';
import 'package:burrfy_kitchen/core/utils/constants/app_text.dart';
import 'package:burrfy_kitchen/core/utils/popups/loaders.dart';
import 'package:burrfy_kitchen/core/utils/validators/validators.dart';
import 'package:burrfy_kitchen/features/authentication/models/reset_password_request.dart';
import '../../../core/repositories/auth_repository.dart';
import '../screens/forgot_password/widgets/otp_pin_input.dart';

class ForgotPasswordController extends GetxController {
  static ForgotPasswordController get instance =>
      Get.find<ForgotPasswordController>();

  static const int otpLength = 4;
  static const int _resendCooldownSeconds = 60;

  final email = TextEditingController();
  final newPassword = TextEditingController();
  final confirmPassword = TextEditingController();

  final forgotPasswordFormKey = GlobalKey<FormState>();
  final resetPasswordFormKey = GlobalKey<FormState>();
  final otpInputKey = GlobalKey<OtpPinInputState>();

  final isLoading = false.obs;
  final autoValidateMode = AutovalidateMode.disabled.obs;
  final resetAutoValidateMode = AutovalidateMode.disabled.obs;

  final targetEmail = ''.obs;
  final otp = ''.obs;
  final otpError = ''.obs;
  final isOtpVerified = false.obs;
  final hideNewPassword = true.obs;
  final hideConfirmPassword = true.obs;
  final resendSeconds = 0.obs;

  Timer? _resendTimer;

  String get effectiveEmail {
    if (targetEmail.value.isNotEmpty) return targetEmail.value;
    final arg = (Get.arguments as String? ?? '').trim();
    if (arg.isNotEmpty) return arg;
    return email.text.trim();
  }

  void prepareResetFlow(String emailAddress) {
    targetEmail.value = emailAddress;
    otp.value = '';
    otpError.value = '';
    isOtpVerified.value = false;
    resetAutoValidateMode.value = AutovalidateMode.disabled;
    newPassword.clear();
    confirmPassword.clear();
    hideNewPassword.value = true;
    hideConfirmPassword.value = true;
    _startResendTimer();
  }

  void updateOtp(String value) {
    otp.value = value;
    if (otpError.value.isNotEmpty) {
      otpError.value = '';
    }
  }

  void toggleNewPasswordVisibility() {
    hideNewPassword.value = !hideNewPassword.value;
  }

  void toggleConfirmPasswordVisibility() {
    hideConfirmPassword.value = !hideConfirmPassword.value;
  }

  String? validateConfirmPassword(String? value) {
    final baseError = AppValidators.password(value);
    if (baseError != null) return baseError;
    if (value != newPassword.text) {
      return AppText.passwordsDoNotMatch;
    }
    return null;
  }

  void _startResendTimer() {
    _resendTimer?.cancel();
    resendSeconds.value = _resendCooldownSeconds;
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (resendSeconds.value <= 1) {
        resendSeconds.value = 0;
        timer.cancel();
      } else {
        resendSeconds.value -= 1;
      }
    });
  }

  Future<void> sendResetPasswordEmail() async {
    autoValidateMode.value = AutovalidateMode.onUserInteraction;
    if (!(forgotPasswordFormKey.currentState?.validate() ?? false)) return;

    final emailAddress = email.text.trim();
    isLoading.value = true;
    try {
      await Get.find<AuthRepository>().forgotPassword(emailAddress);
      prepareResetFlow(emailAddress);
      AppLoaders.successSnackBar(
        title: 'Code Sent',
        message: '4-digit verification code sent to $emailAddress',
      );
      Get.toNamed(Routes.resetPassword, arguments: emailAddress);
    } on ApiException catch (e) {
      AppLoaders.errorSnackBar(
        title: 'Request Failed',
        message: e.message,
      );
    } catch (_) {
      AppLoaders.errorSnackBar(
        title: 'Request Failed',
        message: 'Could not send verification code. Please try again.',
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> resendResetPasswordEmail() async {
    final emailAddress = effectiveEmail;
    if (emailAddress.isEmpty || resendSeconds.value > 0 || isLoading.value) {
      return;
    }

    otpInputKey.currentState?.clear();
    isLoading.value = true;
    try {
      await Get.find<AuthRepository>().forgotPassword(emailAddress);
      otpError.value = '';
      _startResendTimer();
      AppLoaders.successSnackBar(
        title: 'Code Resent',
        message: 'A new 4-digit code has been sent to $emailAddress',
      );
    } on ApiException catch (e) {
      AppLoaders.errorSnackBar(
        title: 'Request Failed',
        message: e.message,
      );
    } catch (_) {
      AppLoaders.errorSnackBar(
        title: 'Request Failed',
        message: 'Could not resend code. Please try again.',
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> verifyResetOtp([String? codeOverride]) async {
    final code = (codeOverride ?? otp.value).trim();
    if (code.length != otpLength || !RegExp(r'^\d{4}$').hasMatch(code)) {
      otpError.value = AppText.invalidOtpMessage;
      return;
    }

    otp.value = code;
    otpError.value = '';
    isLoading.value = true;
    try {
      await Get.find<AuthRepository>().verifyResetToken(
        effectiveEmail,
        code,
      );
      isOtpVerified.value = true;
      resetAutoValidateMode.value = AutovalidateMode.disabled;
      AppLoaders.successSnackBar(
        title: 'Code Verified',
        message: 'Please create a new password for your account.',
      );
    } on ApiException catch (e) {
      otpError.value = e.message;
      AppLoaders.errorSnackBar(
        title: 'Verification Failed',
        message: e.message,
      );
    } catch (_) {
      const msg = 'Invalid or expired code. Please try again.';
      otpError.value = msg;
      AppLoaders.errorSnackBar(
        title: 'Verification Failed',
        message: msg,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> submitNewPassword() async {
    resetAutoValidateMode.value = AutovalidateMode.onUserInteraction;
    if (!(resetPasswordFormKey.currentState?.validate() ?? false)) return;

    isLoading.value = true;
    try {
      await Get.find<AuthRepository>().resetPassword(
        ResetPasswordRequest(
          email: effectiveEmail,
          resetToken: otp.value.trim(),
          password: newPassword.text.trim(),
          confirmPassword: confirmPassword.text.trim(),
        ),
      );
      AppLoaders.successSnackBar(
        title: 'Password Reset',
        message: 'Your password has been reset successfully. Please sign in.',
      );
      returnToLogin();
    } on ApiException catch (e) {
      AppLoaders.errorSnackBar(title: 'Reset Failed', message: e.message);
    } catch (_) {
      AppLoaders.errorSnackBar(
        title: 'Reset Failed',
        message: 'Could not reset password. Please try again.',
      );
    } finally {
      isLoading.value = false;
    }
  }

  void returnToLogin() {
    var foundLogin = false;
    Get.until((route) {
      if (route.settings.name == Routes.login) {
        foundLogin = true;
        return true;
      }
      return route.isFirst;
    });
    if (!foundLogin) {
      Get.offAllNamed(Routes.login);
    }
  }

  @override
  void onClose() {
    _resendTimer?.cancel();
    email.dispose();
    newPassword.dispose();
    confirmPassword.dispose();
    super.onClose();
  }
}
