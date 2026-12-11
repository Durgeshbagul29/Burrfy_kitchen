import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:burrfy_kitchen/core/routes/app_routes.dart';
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

  void nextPage() {
    if (currentIndex.value >= pageCount - 1) {
      Get.offAllNamed(Routes.login);
    } else {
      currentIndex.value++;
      pageController.animateToPage(
        currentIndex.value,
        duration: AppConstants.shortDelay,
        curve: Curves.easeOut,
      );
    }
  }

  void skipPage() {
    currentIndex.value = pageCount - 1;
    pageController.animateToPage(
      currentIndex.value,
      duration: AppConstants.shortDelay,
      curve: Curves.easeOut,
    );
  }

  @override
  void onClose() {
    pageController.dispose();
    super.onClose();
  }
}
