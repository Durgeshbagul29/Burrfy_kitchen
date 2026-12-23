import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:burrfy_kitchen/core/layout/navigation_controller.dart';
import 'package:burrfy_kitchen/core/routes/app_routes.dart';
import 'package:burrfy_kitchen/core/services/auth_session_service.dart';
import 'package:burrfy_kitchen/core/services/local_storage_service.dart';
import 'package:burrfy_kitchen/core/utils/constants/app_constants.dart';

class OnBoardingController extends GetxController {
  static OnBoardingController get instance => Get.find<OnBoardingController>();

  static const int pageCount = 3;

  final pageController = PageController();
  final currentIndex = 0.obs;

  void updatePageIndicator(int index) {
    currentIndex.value = index;
  }

  void dotNavigationClick(int index) {
    currentIndex.value = index;
    pageController.animateToPage(
      index,
      duration: AppConstants.shortDelay,
      curve: Curves.easeOut,
    );
  }

  Future<void> nextPage() async {
    if (currentIndex.value >= pageCount - 1) {
      await completeOnboarding();
    } else {
      currentIndex.value++;
      pageController.animateToPage(
        currentIndex.value,
        duration: AppConstants.shortDelay,
        curve: Curves.easeOut,
      );
    }
  }

  Future<void> skipPage() async {
    await completeOnboarding();
  }

  Future<void> completeOnboarding() async {
    if (Get.isRegistered<LocalStorageService>()) {
      final storage = Get.find<LocalStorageService>();
      await storage.init();
      await storage.setOnboardingCompleted(true);
    }
    if (Get.isRegistered<NavigationController>()) {
      Get.find<NavigationController>().resetToDashboard();
    }
    final isAuthenticated = Get.isRegistered<AuthSessionService>() &&
        Get.find<AuthSessionService>().isAuthenticated.value;
    Get.offAllNamed(isAuthenticated ? Routes.shell : Routes.login);
  }

  @override
  void onClose() {
    pageController.dispose();
    super.onClose();
  }
}
