import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';

class AppLoaders {
  AppLoaders._();

  static void hideSnackBar() {
    if (Get.isSnackbarOpen) {
      Get.closeCurrentSnackbar();
    }
    final context = Get.context;
    if (context != null) {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
    }
  }

  static void _showToast({
    required IconData icon,
    required String title,
    String message = '',
    required Color backgroundColor,
    Duration duration = const Duration(seconds: 3),
  }) {
    hideSnackBar();

    if (Get.key.currentState != null) {
      Get.snackbar(
        title,
        message,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: backgroundColor,
        colorText: Colors.white,
        icon: Icon(icon, color: Colors.white),
        margin: const EdgeInsets.all(AppSizes.md),
        borderRadius: AppSizes.borderRadiusLg,
        maxWidth: AppSizes.imgXXl * 2 + AppSizes.lg,
        duration: duration,
      );
      return;
    }

    final context = Get.context;
    if (context == null) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(AppSizes.md),
        backgroundColor: backgroundColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSizes.borderRadiusLg),
        ),
        duration: duration,
        content: Row(
          children: [
            Icon(icon, color: Colors.white, size: AppSizes.iconMd),
            const SizedBox(width: AppSizes.sm),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: AppSizes.fontSizeSm,
                    ),
                  ),
                  if (message.isNotEmpty)
                    Text(
                      message,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: AppSizes.fontSizeXs,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static void customSnackBar({
    required Object message,
    Duration duration = const Duration(seconds: 3),
  }) {
    _showToast(
      icon: Icons.info_outline_rounded,
      title: message.toString(),
      backgroundColor: AppColors.primary,
      duration: duration,
    );
  }

  static void successSnackBar({
    required String title,
    String message = '',
    Duration duration = const Duration(seconds: 3),
  }) {
    _showToast(
      icon: Icons.check_circle_rounded,
      title: title,
      message: message,
      backgroundColor: AppColors.success,
      duration: duration,
    );
  }

  static void warningSnackBar({
    required String title,
    String message = '',
    Duration duration = const Duration(seconds: 3),
  }) {
    _showToast(
      icon: Icons.warning_amber_rounded,
      title: title,
      message: message,
      backgroundColor: AppColors.warning,
      duration: duration,
    );
  }

  static void errorSnackBar({
    required String title,
    String message = '',
    Duration duration = const Duration(seconds: 4),
  }) {
    _showToast(
      icon: Icons.error_rounded,
      title: title,
      message: message,
      backgroundColor: AppColors.error,
      duration: duration,
    );
  }

  static void infoSnackBar({
    required String title,
    String message = '',
    Duration duration = const Duration(seconds: 3),
  }) {
    _showToast(
      icon: Icons.info_rounded,
      title: title,
      message: message,
      backgroundColor: AppColors.info,
      duration: duration,
    );
  }
}
