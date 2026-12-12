import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'core/layout/navigation_controller.dart';
import 'features/dashboard/screens/dashboard_screen.dart';
import 'features/orders/screens/orders_screen.dart';
import 'features/profile/screens/profile_screen.dart';
import 'features/tiffin/screens/tiffin_screen.dart';

/// Hosts bottom-navigation tabs: Dashboard, Orders, Tiffins, Profile.
class NavigationMenu extends StatelessWidget {
  const NavigationMenu({super.key});

  static const List<Widget> _screens = <Widget>[
    SafeArea(bottom: false, child: DashboardScreen()),
    OrdersScreen(),
    SafeArea(bottom: false, child: TiffinScreen()),
    SafeArea(bottom: false, child: ProfileScreen()),
  ];

  @override
  Widget build(BuildContext context) {
    final nav = Get.find<NavigationController>();

    return Scaffold(
      body: Obx(() {
        final safeIndex = nav.index.value.clamp(0, _screens.length - 1);
        return IndexedStack(
          index: safeIndex,
          children: _screens,
        );
      }),
      bottomNavigationBar: Obx(() {
        final safeIndex = nav.index.value.clamp(0, _screens.length - 1);
        return NavigationBar(
          selectedIndex: safeIndex,
          onDestinationSelected: nav.go,
          destinations: [
            for (final item in navItems)
              NavigationDestination(
                label: item.label,
                icon: Icon(item.icon),
                selectedIcon: Icon(item.selectedIcon),
              ),
          ],
        );
      }),
    );
  }
}
