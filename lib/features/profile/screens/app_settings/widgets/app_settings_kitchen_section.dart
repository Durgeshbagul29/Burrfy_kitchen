import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:burrfy_kitchen/core/routes/app_routes.dart';
import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/widgets/app_card.dart';
import 'package:burrfy_kitchen/features/profile/controllers/app_settings_controller.dart';
import 'settings_tile.dart';

class AppSettingsKitchenSection extends GetView<AppSettingsController> {
  const AppSettingsKitchenSection({super.key});

  @override
  Widget build(BuildContext context) {
    return AppSection(
      title: 'Kitchen Management',
      icon: Icons.storefront_outlined,
      child: Column(
        children: [
          SettingsTile(
            icon: Icons.settings_suggest_rounded,
            iconColor: AppColors.primary,
            title: 'Business Setup',
            subtitle:
                'Manage orders, delivery, veg/non-veg, GST & tiffin settings',
            onTap: () => Get.toNamed(Routes.businessSetup),
          ),
          const Divider(height: AppSizes.md),
          Obx(() {
            final count =
                controller.kitchenProfile.value?.restaurant?.schedules.length ??
                    0;
            final subtitle = count > 0
                ? 'Manage opening hours · $count ${count == 1 ? 'slot' : 'slots'} configured'
                : 'Manage your kitchen opening hours and time slots';
            return SettingsTile(
              icon: Icons.schedule_rounded,
              iconColor: AppColors.success,
              title: 'Schedule Slots',
              subtitle: subtitle,
              onTap: () => Get.toNamed(Routes.scheduleSlots),
            );
          }),
        ],
      ),
    );
  }
}
