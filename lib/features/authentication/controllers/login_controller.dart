import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:burrfy_kitchen/core/routes/app_routes.dart';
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

      if (rememberMe.value) {
        _savedEmail = email.text.trim();
        _savedPassword = password.text.trim();
      } else {
        _savedEmail = '';
        _savedPassword = '';
      }

      AppLoaders.successSnackBar(
        title: 'Welcome back!',
        message: 'Signed in as ${email.text.trim()}',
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
