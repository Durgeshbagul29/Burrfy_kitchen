import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:burrfy_kitchen/core/utils/constants/app_constants.dart';
import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/widgets/app_card.dart';
import 'package:burrfy_kitchen/features/profile/controllers/app_settings_controller.dart';
import 'theme_option_card.dart';

class AppSettingsAppearanceSection extends GetView<AppSettingsController> {
  const AppSettingsAppearanceSection({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AppSection(
      title: 'Appearance',
      icon: Icons.palette_outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Choose how ${AppConstants.appName} looks on this device.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSizes.sm + AppSizes.xs),
          Obx(() {
            final current = controller.themeMode.value;
            return Row(
              children: [
                for (final mode in ThemeMode.values) ...[
                  Expanded(
                    child: ThemeOptionCard(
                      mode: mode,
                      selected: current == mode,
                      onTap: () => controller.setThemeMode(mode),
                    ),
                  ),
                  if (mode != ThemeMode.values.last)
                    const SizedBox(width: AppSizes.sm),
                ],
              ],
            );
          }),
        ],
      ),
    );
  }
}
