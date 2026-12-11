import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'core/layout/navigation_controller.dart';
import 'features/notifications/controllers/notifications_controller.dart';
import 'features/notifications/screens/notifications_screen.dart';
import 'features/orders/screens/orders_screen.dart';
import 'features/profile/screens/profile_screen.dart';
import 'features/tiffin/screens/tiffin_screen.dart';

/// Hosts bottom-navigation tabs: Orders, Tiffins, Notifications, Profile.
class NavigationMenu extends StatelessWidget {
  const NavigationMenu({super.key});

  static const List<Widget> _screens = <Widget>[
    OrdersScreen(),
    TiffinScreen(),
    NotificationsScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final nav = Get.find<NavigationController>();
    final notif = Get.find<NotificationsController>();

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Obx(() {
          final safeIndex = nav.index.value.clamp(0, _screens.length - 1);
          return IndexedStack(
            index: safeIndex,
            children: _screens,
          );
        }),
      ),
      bottomNavigationBar: Obx(() {
        final unread = notif.unreadCount;
        final safeIndex = nav.index.value.clamp(0, _screens.length - 1);
        return NavigationBar(
          selectedIndex: safeIndex,
          onDestinationSelected: nav.go,
          destinations: [
            for (var i = 0; i < navItems.length; i++)
              NavigationDestination(
                label: navItems[i].label,
                icon: _icon(navItems[i].icon, i == 2 ? unread : 0),
                selectedIcon:
                    _icon(navItems[i].selectedIcon, i == 2 ? unread : 0),
              ),
          ],
        );
      }),
    );
  }

  Widget _icon(IconData icon, int badge) => Badge(
        isLabelVisible: badge > 0,
        label: Text('$badge'),
        child: Icon(icon),
      );
}
