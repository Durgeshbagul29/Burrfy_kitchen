import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../features/notifications/controllers/notifications_controller.dart';
import '../../features/profile/controllers/profile_controller.dart';
import '../constants/app_colors.dart';
import 'navigation_controller.dart';

class DesktopTopbar extends StatelessWidget {
  const DesktopTopbar({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final nav = Get.find<NavigationController>();
    final notif = Get.find<NotificationsController>();
    final profile = Get.find<ProfileController>();
    return Container(
      height: 68,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      decoration: BoxDecoration(
        color: theme.cardColor,
        border: Border(bottom: BorderSide(color: theme.dividerColor)),
      ),
      child: Obx(() {
        final p = profile.profile.value;
        final unread = notif.unreadCount;
        return Row(
          children: [
            Expanded(
              child: Text(p.name,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700)),
            ),
            Container(
              padding: const EdgeInsets.only(left: 12),
              decoration: BoxDecoration(
                color: (p.isOpen ? AppColors.success : AppColors.error)
                    .withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(p.isOpen ? 'Open' : 'Closed',
                      style: theme.textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                          color:
                              p.isOpen ? AppColors.success : AppColors.error)),
                  Transform.scale(
                    scale: 0.8,
                    child: Switch(
                        value: p.isOpen, onChanged: profile.setOpen),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            IconButton(
              tooltip: 'Notifications',
              onPressed: () => nav.go(2),
              icon: Badge(
                isLabelVisible: unread > 0,
                label: Text('$unread'),
                child: const Icon(Icons.notifications_none_rounded),
              ),
            ),
            const SizedBox(width: 8),
            InkWell(
              borderRadius: BorderRadius.circular(24),
              onTap: () => nav.go(3),
              child: CircleAvatar(
                radius: 19,
                backgroundColor: AppColors.primary,
                child: Text(p.name.isEmpty ? 'K' : p.name[0].toUpperCase(),
                    style: const TextStyle(
                        color: Colors.white, fontWeight: FontWeight.w700)),
              ),
            ),
          ],
        );
      }),
    );
  }
}
