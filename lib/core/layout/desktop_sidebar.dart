import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../features/notifications/controllers/notifications_controller.dart';
import '../constants/app_colors.dart';
import 'navigation_controller.dart';

class DesktopSidebar extends StatelessWidget {
  const DesktopSidebar({super.key, this.width = 250});

  final double width;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final nav = Get.find<NavigationController>();
    final notif = Get.find<NotificationsController>();
    return Container(
      width: width,
      decoration: BoxDecoration(
        color: theme.cardColor,
        border: Border(right: BorderSide(color: theme.dividerColor)),
      ),
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.soup_kitchen_rounded,
                        color: Colors.white, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Burrfy',
                            style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: AppColors.primary,
                                height: 1.1)),
                        Text('Kitchen Partner',
                            style: theme.textTheme.bodySmall
                                ?.copyWith(color: AppColors.textSecondary)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Obx(() {
                final unread = notif.unreadCount;
                return ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  children: [
                    for (var i = 0; i < navItems.length; i++)
                      _tile(theme, nav, i, i == 2 ? unread : 0),
                  ],
                );
              }),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Text('Burrfy Kitchen v1.0.0',
                  style: theme.textTheme.bodySmall
                      ?.copyWith(color: AppColors.textSecondary)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tile(ThemeData theme, NavigationController nav, int i, int badge) {
    final selected = nav.index.value == i;
    final color = selected ? AppColors.primary : AppColors.textSecondary;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => nav.go(i),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: selected
                ? AppColors.primary.withValues(alpha: 0.12)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Icon(selected ? navItems[i].selectedIcon : navItems[i].icon,
                  color: color, size: 22),
              const SizedBox(width: 12),
              Expanded(
                child: Text(navItems[i].label,
                    style: theme.textTheme.bodyLarge?.copyWith(
                        color: color,
                        fontWeight:
                            selected ? FontWeight.w700 : FontWeight.w500)),
              ),
              if (badge > 0)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                      color: AppColors.error,
                      borderRadius: BorderRadius.circular(10)),
                  child: Text('$badge',
                      style: theme.textTheme.labelSmall?.copyWith(
                          color: Colors.white, fontWeight: FontWeight.w700)),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
