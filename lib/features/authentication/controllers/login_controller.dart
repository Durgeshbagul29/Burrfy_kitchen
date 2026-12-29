import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:burrfy_kitchen/core/layout/navigation_controller.dart';
import 'package:burrfy_kitchen/core/network/api_exceptions.dart';
import 'package:burrfy_kitchen/core/routes/app_routes.dart';
import 'package:burrfy_kitchen/core/services/local_storage_service.dart';
import 'package:burrfy_kitchen/core/services/push_notification_service.dart';
import 'package:burrfy_kitchen/core/utils/popups/loaders.dart';
import 'package:burrfy_kitchen/features/authentication/models/login_request.dart';
import '../../../core/repositories/auth_repository.dart';

class LoginController extends GetxController {
  static LoginController get instance => Get.find<LoginController>();

  final hidePassword = true.obs;
  final rememberMe = true.obs;
  final isLoading = false.obs;
  final autoValidateMode = AutovalidateMode.disabled.obs;

  final email = TextEditingController();
  final password = TextEditingController();
  final loginFormKey = GlobalKey<FormState>();

  String _savedEmail = '';

  void clearFormErrors() {
    autoValidateMode.value = AutovalidateMode.disabled;
    final currentEmail = email.text;
    final currentPassword = password.text;
    loginFormKey.currentState?.reset();
    email.text = currentEmail.isNotEmpty ? currentEmail : _savedEmail;
    password.text = currentPassword;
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
      final trimmedEmail = email.text.trim();
      final trimmedPassword = password.text.trim();

      if (Get.isRegistered<LocalStorageService>()) {
        final localStorage = Get.find<LocalStorageService>();
        await localStorage.init();
      }

      final sessionDuration = rememberMe.value
          ? const Duration(days: 30)
          : const Duration(days: 1);
      final pushService = PushNotificationService();
      final device = await pushService.getDeviceIdentity();
      final fcmToken = await pushService.getAndCacheFcmToken();

      final authRepo = Get.find<AuthRepository>();
      final loginResponse = await authRepo.login(
        LoginRequest(
          email: trimmedEmail,
          password: trimmedPassword,
          deviceId: device.deviceId,
          deviceName: device.deviceName,
          fcmToken: fcmToken,
        ),
        fallbackSessionDuration: sessionDuration,
      );

      // Fetch full kitchen profile, modules, settings, and image base_urls.
      String? zoneWiseTopic = loginResponse.zoneWiseTopic;
      try {
        final me = await authRepo.fetchAndSaveMe();
        if (me.restaurant?.zoneWiseTopic != null &&
            me.restaurant!.zoneWiseTopic!.trim().isNotEmpty) {
          zoneWiseTopic = me.restaurant!.zoneWiseTopic!.trim();
        }
      } catch (_) {
        // Keep login flow resilient if /kitchen/me fails transiently.
      }

      _savedEmail = rememberMe.value ? trimmedEmail : '';

      if (Get.isRegistered<LocalStorageService>()) {
        await Get.find<LocalStorageService>().setOnboardingCompleted(true);
      }

      if (Get.isRegistered<NavigationController>()) {
        Get.find<NavigationController>().resetToDashboard();
      }
      AppLoaders.successSnackBar(
        title: 'Welcome back!',
        message: 'Signed in as $trimmedEmail',
      );
      Get.offAllNamed(Routes.shell);

      // Mark token registered (if sent on login), subscribe to zone topics,
      // start fallback polling, and consume any pending notification route.
      await pushService.onLoginComplete(
        fcmToken: fcmToken,
        zoneWiseTopic: zoneWiseTopic,
      );
      if (fcmToken == null || fcmToken.trim().isEmpty) {
        await pushService.syncFcmTokenWithBackend(force: true);
      }
    } on UnauthorizedException catch (e) {
      final normalized = e.message.trim().toLowerCase().replaceAll('.', '');
      final isGeneric = normalized.isEmpty ||
          normalized == 'unauthorized' ||
          normalized == 'your session has expired please sign in again';
      AppLoaders.errorSnackBar(
        title: 'Invalid Credentials',
        message: isGeneric
            ? 'The email or password you entered is incorrect. Please try again.'
            : e.message,
      );
    } on ApiException catch (e) {
      AppLoaders.errorSnackBar(
        title: 'Sign in failed',
        message: e.message,
      );
    } catch (_) {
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
