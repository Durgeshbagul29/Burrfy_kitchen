import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/widgets/app_card.dart';
import 'package:burrfy_kitchen/features/profile/controllers/app_settings_controller.dart';
import 'change_password_sheet.dart';
import 'edit_account_profile_sheet.dart';
import 'settings_tile.dart';

class AppSettingsAccountSection extends GetView<AppSettingsController> {
  const AppSettingsAccountSection({super.key});

  @override
  Widget build(BuildContext context) {
    return AppSection(
      title: 'Account & Security',
      icon: Icons.shield_outlined,
      child: Column(
        children: [
          Obx(() {
            final profile = controller.kitchenProfile.value;
            final subtitle = profile != null
                ? '${profile.fullName} · ${profile.email}'
                : 'Update your name, email, and phone number';
            return SettingsTile(
              icon: Icons.person_outline_rounded,
              iconColor: AppColors.info,
              title: 'Edit Account Profile',
              subtitle: subtitle,
              onTap: () => EditAccountProfileSheet.show(context),
            );
          }),
          const Divider(height: AppSizes.md),
          SettingsTile(
            icon: Icons.lock_outline_rounded,
            iconColor: AppColors.primary,
            title: 'Change Password',
            subtitle: 'Update your account login password',
            onTap: () => ChangePasswordSheet.show(context),
          ),
        ],
      ),
    );
  }
}
