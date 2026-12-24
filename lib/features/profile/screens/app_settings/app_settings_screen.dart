import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:burrfy_kitchen/core/routes/app_routes.dart';
import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import 'package:burrfy_kitchen/core/utils/constants/images.dart';
import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/utils/helpers/responsive_helper.dart';
import 'package:burrfy_kitchen/core/widgets/app_card.dart';
import 'package:burrfy_kitchen/features/profile/controllers/app_settings_controller.dart';
import 'widgets/change_password_sheet.dart';
import 'widgets/edit_account_profile_sheet.dart';

class AppSettingsScreen extends GetView<AppSettingsController> {
  const AppSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('App Settings'),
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
          child: ContentContainer(
            maxWidth: AppSizes.imgXXl * 5,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildAppearanceSection(theme),
                const SizedBox(height: AppSizes.md),
                _buildAccountSection(context),
                const SizedBox(height: AppSizes.md),
                _buildKitchenSection(),
                const SizedBox(height: AppSizes.md),
                _buildAboutSection(theme),
                const SizedBox(height: AppSizes.lg),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAppearanceSection(ThemeData theme) {
    return AppSection(
      title: 'Appearance',
      icon: Icons.palette_outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Choose how Burrfy Kitchen looks on this device.',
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
                    child: _ThemeOptionCard(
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

  Widget _buildAccountSection(BuildContext context) {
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
            return _SettingsTile(
              icon: Icons.person_outline_rounded,
              iconColor: AppColors.info,
              title: 'Edit Account Profile',
              subtitle: subtitle,
              onTap: () => EditAccountProfileSheet.show(context),
            );
          }),
          const Divider(height: AppSizes.md),
          _SettingsTile(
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

  Widget _buildKitchenSection() {
    return AppSection(
      title: 'Kitchen Management',
      icon: Icons.storefront_outlined,
      child: Column(
        children: [
          _SettingsTile(
            icon: Icons.settings_suggest_rounded,
            iconColor: AppColors.primary,
            title: 'Business Setup',
            subtitle: 'Manage orders, delivery, veg/non-veg, GST & tiffin settings',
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
            return _SettingsTile(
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

  Widget _buildAboutSection(ThemeData theme) {
    return AppSection(
      title: 'App Info',
      icon: Icons.info_outline_rounded,
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppSizes.cardRadiusSm),
            child: Image.asset(
              AppImages.appIcon,
              width: 44,
              height: 44,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                width: 44,
                height: 44,
                color: AppColors.primary.withValues(alpha: 0.12),
                child: const Icon(
                  Icons.restaurant_rounded,
                  color: AppColors.primary,
                  size: 22,
                ),
              ),
            ),
          ),
          const SizedBox(width: AppSizes.sm + AppSizes.xs),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Burrfy Kitchen',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Partner Management App',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSizes.sm),
          Text(
            'v1.0.0',
            style: theme.textTheme.labelMedium?.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _ThemeOptionCard extends StatelessWidget {
  const _ThemeOptionCard({
    required this.mode,
    required this.selected,
    required this.onTap,
  });

  final ThemeMode mode;
  final bool selected;
  final VoidCallback onTap;

  IconData get _icon => switch (mode) {
        ThemeMode.light => Icons.light_mode_rounded,
        ThemeMode.dark => Icons.dark_mode_rounded,
        ThemeMode.system => Icons.brightness_auto_rounded,
      };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final borderColor = selected ? AppColors.primary : theme.dividerColor;
    final bgColor = selected
        ? AppColors.primary.withValues(alpha: 0.1)
        : theme.colorScheme.surface;

    return InkWell(
      borderRadius: BorderRadius.circular(AppSizes.cardRadiusSm),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeInOutCubic,
        padding: const EdgeInsets.symmetric(
          vertical: AppSizes.sm + AppSizes.xs,
          horizontal: AppSizes.xs,
        ),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(AppSizes.cardRadiusSm),
          border: Border.all(color: borderColor, width: selected ? 1.5 : 1),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              _icon,
              size: 22,
              color: selected ? AppColors.primary : AppColors.textSecondary,
            ),
            const SizedBox(height: AppSizes.xs),
            Text(
              AppSettingsController.themeLabel(mode),
              style: theme.textTheme.labelLarge?.copyWith(
                color: selected ? AppColors.primary : null,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return InkWell(
      borderRadius: BorderRadius.circular(AppSizes.cardRadiusSm),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSizes.xs + 2),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(AppSizes.cardRadiusSm),
              ),
              child: Icon(icon, color: iconColor, size: 20),
            ),
            const SizedBox(width: AppSizes.sm + AppSizes.xs),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSizes.sm),
            onTap != null
                ? const Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.textSecondary,
                  )
                : const SizedBox.shrink(),
          ],
        ),
      ),
    );
  }
}
