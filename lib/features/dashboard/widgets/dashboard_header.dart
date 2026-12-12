import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:burrfy_kitchen/core/routes/app_routes.dart';
import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/features/notifications/controllers/notifications_controller.dart';
import 'package:burrfy_kitchen/features/profile/controllers/profile_controller.dart';

class DashboardHeader extends StatelessWidget {
  const DashboardHeader({super.key});

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final profileCtrl = Get.find<ProfileController>();
    final notifCtrl = Get.find<NotificationsController>();

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Obx(() {
            final profile = profileCtrl.profile.value;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${_greeting()}, Kitchen',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: AppSizes.xs / 2),
                Text(
                  profile.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            );
          }),
        ),
        const SizedBox(width: AppSizes.sm),
        Obx(() {
          final isOpen = profileCtrl.profile.value.isOpen;
          final color = isOpen ? AppColors.success : AppColors.error;
          return InkWell(
            borderRadius: BorderRadius.circular(AppSizes.lg),
            onTap: () => profileCtrl.setOpen(!isOpen),
            child: Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: AppSizes.sm + AppSizes.xs,
                  vertical: AppSizes.cardRadiusXs),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(AppSizes.lg),
                border: Border.all(color: color.withValues(alpha: 0.35)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: AppSizes.sm,
                    height: AppSizes.sm,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: AppSizes.cardRadiusXs),
                  Text(
                    isOpen ? 'Open' : 'Closed',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: color,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
        const SizedBox(width: AppSizes.sm),
        Obx(() {
          final unread = notifCtrl.unreadCount;
          return IconButton.filledTonal(
            tooltip: 'Notifications',
            onPressed: () => Get.toNamed(Routes.notifications),
            icon: Badge(
              isLabelVisible: unread > 0,
              label: Text('$unread'),
              child: const Icon(Icons.notifications_outlined),
            ),
          );
        }),
      ],
    );
  }
}
