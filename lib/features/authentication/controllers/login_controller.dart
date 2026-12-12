import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:burrfy_kitchen/core/layout/navigation_controller.dart';
import 'package:burrfy_kitchen/core/routes/app_routes.dart';
import 'package:burrfy_kitchen/core/services/auth_session_service.dart';
import 'package:burrfy_kitchen/core/services/local_storage_service.dart';
import 'package:burrfy_kitchen/core/utils/constants/app_constants.dart';
import 'package:burrfy_kitchen/core/utils/popups/loaders.dart';

class LoginController extends GetxController {
  static LoginController get instance => Get.find<LoginController>();

  final hidePassword = true.obs;
  final rememberMe = true.obs;
  final isLoading = false.obs;
  final autoValidateMode = AutovalidateMode.disabled.obs;

  final email = TextEditingController();
  final password = TextEditingController();
  final loginFormKey = GlobalKey<FormState>();

  String _savedEmail = 'spicegarden@burrfy.com';
  String _savedPassword = 'Password@123';

  @override
  void onInit() {
    super.onInit();
    email.text = _savedEmail;
    password.text = _savedPassword;
  }

  void clearFormErrors() {
    autoValidateMode.value = AutovalidateMode.disabled;
    final currentEmail = email.text;
    final currentPassword = password.text;
    loginFormKey.currentState?.reset();
    email.text = currentEmail.isNotEmpty ? currentEmail : _savedEmail;
    password.text =
        currentPassword.isNotEmpty ? currentPassword : _savedPassword;
  }

  void fillDemoCredentials() {
    email.text = 'spicegarden@burrfy.com';
    password.text = 'Password@123';
    autoValidateMode.value = AutovalidateMode.disabled;
  }

  void onPartnerSupportTap() {
    AppLoaders.infoSnackBar(
      title: 'Partner Onboarding',
      message: 'Contact partners@burrfykitchen.com to register your kitchen.',
    );
  }

  Future<void> login() async {
    autoValidateMode.value = AutovalidateMode.onUserInteraction;
    if (!(loginFormKey.currentState?.validate() ?? false)) return;

    isLoading.value = true;
    try {
      await Future<void>.delayed(AppConstants.mockDelay);

      final trimmedEmail = email.text.trim();
      if (rememberMe.value) {
        _savedEmail = trimmedEmail;
        _savedPassword = password.text.trim();
      } else {
        _savedEmail = '';
        _savedPassword = '';
      }

      if (Get.isRegistered<LocalStorageService>()) {
        final localStorage = Get.find<LocalStorageService>();
        await localStorage.init();
        await localStorage.setOnboardingCompleted(true);
      }

      if (Get.isRegistered<AuthSessionService>()) {
        final sessionService = Get.find<AuthSessionService>();
        final sessionDuration = rememberMe.value
            ? const Duration(days: 30)
            : const Duration(days: 1);
        final token =
            'burrfy_session_${DateTime.now().toUtc().millisecondsSinceEpoch}';
        await sessionService.saveSession(
          token: token,
          expiresAt: DateTime.now().toUtc().add(sessionDuration),
          email: trimmedEmail,
        );
      }

      if (Get.isRegistered<NavigationController>()) {
        Get.find<NavigationController>().resetToDashboard();
      }
      AppLoaders.successSnackBar(
        title: 'Welcome back!',
        message: 'Signed in as $trimmedEmail',
      );
      Get.offAllNamed(Routes.shell);
    } catch (e) {
      AppLoaders.errorSnackBar(
        title: 'Sign in failed',
        message: 'Please check your credentials and try again.',
      );
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    email.dispose();
    password.dispose();
    super.onClose();
  }
}
