import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';

class AppSnackbar {
  AppSnackbar._();

  static void success(String title, String message) =>
      _show(title, message, AppColors.success, Icons.check_circle_rounded);

  static void error(String title, String message) =>
      _show(title, message, AppColors.error, Icons.error_rounded);

  static void info(
    String title,
    String message, {
    Duration duration = const Duration(seconds: 3),
  }) =>
      _show(
        title,
        message,
        AppColors.info,
        Icons.info_rounded,
        duration: duration,
      );

  static void _show(
    String title,
    String message,
    Color color,
    IconData icon, {
    Duration duration = const Duration(seconds: 3),
  }) {
    if (Get.isSnackbarOpen) Get.closeCurrentSnackbar();
    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: color,
      colorText: Colors.white,
      icon: Icon(icon, color: Colors.white),
      margin: const EdgeInsets.all(AppSizes.md),
      borderRadius: AppSizes.borderRadiusLg,
      maxWidth: AppSizes.imgXXl * 2 + AppSizes.lg,
      duration: duration,
    );
  }
}
