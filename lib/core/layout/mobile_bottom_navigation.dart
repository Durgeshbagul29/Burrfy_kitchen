import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../features/notifications/controllers/notifications_controller.dart';
import 'navigation_controller.dart';

class MobileBottomNavigation extends StatelessWidget {
  const MobileBottomNavigation({super.key});

  @override
  Widget build(BuildContext context) {
    final nav = Get.find<NavigationController>();
    final notif = Get.find<NotificationsController>();
    return Obx(() {
      final unread = notif.unreadCount;
      return NavigationBar(
        selectedIndex: nav.index.value,
        onDestinationSelected: nav.go,
        destinations: [
          for (var i = 0; i < navItems.length; i++)
            NavigationDestination(
              label: navItems[i].label,
              icon: _icon(navItems[i].icon, i == 2 ? unread : 0),
              selectedIcon: _icon(navItems[i].selectedIcon, i == 2 ? unread : 0),
            ),
        ],
      );
    });
  }

  Widget _icon(IconData icon, int badge) => Badge(
        isLabelVisible: badge > 0,
        label: Text('$badge'),
        child: Icon(icon),
      );
}
