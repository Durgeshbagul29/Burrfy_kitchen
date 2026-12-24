import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:burrfy_kitchen/core/routes/app_routes.dart';
import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/widgets/app_card.dart';

class ProfileQuickMenuSection extends StatelessWidget {
  const ProfileQuickMenuSection({super.key});

  @override
  Widget build(BuildContext context) {
    return AppSection(
      title: 'Quick Menu',
      icon: Icons.grid_view_rounded,
      child: Column(
        children: [
          _ProfileMenuTile(
            icon: Icons.storefront_rounded,
            iconColor: AppColors.success,
            title: 'Kitchen Info',
            subtitle:
                'View kitchen, owner, bank, timings, and compliance details',
            onTap: () => Get.toNamed(Routes.kitchenInfo),
          ),
          const Divider(height: AppSizes.md),
          _ProfileMenuTile(
            icon: Icons.menu_book_rounded,
            iconColor: AppColors.info,
            title: 'Menu Management',
            subtitle: 'Manage dishes, categories, add-ons, and availability',
            onTap: () => Get.toNamed(Routes.menu),
          ),
          const Divider(height: AppSizes.md),
          _ProfileMenuTile(
            icon: Icons.lunch_dining_rounded,
            iconColor: AppColors.primary,
            title: 'Tiffin Plans',
            subtitle: 'Create, edit, and manage plans and pause rules',
            onTap: () => Get.toNamed(Routes.tiffinPlans),
          ),
          const Divider(height: AppSizes.md),
          _ProfileMenuTile(
            icon: Icons.account_balance_wallet_rounded,
            iconColor: AppColors.secondary,
            title: 'Bank Info & Wallet',
            subtitle: 'Manage bank account details and withdrawals',
            onTap: () => Get.toNamed(Routes.withdraw),
          ),
          const Divider(height: AppSizes.md),
          _ProfileMenuTile(
            icon: Icons.star_rounded,
            iconColor: AppColors.warning,
            title: 'Kitchen Reviews',
            subtitle: 'View customer ratings and dish feedback',
            onTap: () => Get.toNamed(Routes.kitchenReviews),
          ),
          const Divider(height: AppSizes.md),
          _ProfileMenuTile(
            icon: Icons.settings_rounded,
            iconColor: AppColors.textSecondary,
            title: 'App Settings',
            subtitle: 'Theme, password, account, Schedule Slots',
            onTap: () => Get.toNamed(Routes.appSettings),
          ),
        ],
      ),
    );
  }
}

class _ProfileMenuTile extends StatelessWidget {
  const _ProfileMenuTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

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
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(AppSizes.cardRadiusSm),
              ),
              child: Icon(icon, color: iconColor, size: 22),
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
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSizes.sm),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}
