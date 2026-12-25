import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/utils/helpers/responsive_helper.dart';
import 'package:burrfy_kitchen/features/profile/controllers/app_settings_controller.dart';
import 'widgets/app_settings_about_section.dart';
import 'widgets/app_settings_account_section.dart';
import 'widgets/app_settings_appearance_section.dart';
import 'widgets/app_settings_kitchen_section.dart';

class AppSettingsScreen extends GetView<AppSettingsController> {
  const AppSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        actions: [
          Obx(() => IconButton(
                tooltip: 'Refresh',
                onPressed: controller.isLoading.value
                    ? null
                    : () => controller.loadSettingsData(),
                icon: const Icon(Icons.refresh_rounded),
              )),
        ],
      ),
      body: SafeArea(
        top: false,
        child: RefreshIndicator(
          onRefresh: () => controller.loadSettingsData(),
          child: const ContentContainer(
            maxWidth: AppSizes.imgXXl * 5,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppSettingsAppearanceSection(),
                SizedBox(height: AppSizes.md),
                AppSettingsAccountSection(),
                SizedBox(height: AppSizes.md),
                AppSettingsKitchenSection(),
                SizedBox(height: AppSizes.md),
                AppSettingsAboutSection(),
                SizedBox(height: AppSizes.lg),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
