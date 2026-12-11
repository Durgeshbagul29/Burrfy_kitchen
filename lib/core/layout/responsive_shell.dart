import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../features/notifications/screens/notifications_screen.dart';
import '../../features/orders/screens/orders_screen.dart';
import '../../features/profile/screens/profile_screen.dart';
import '../../features/tiffin/screens/tiffin_screen.dart';
import 'mobile_bottom_navigation.dart';
import 'navigation_controller.dart';

class ResponsiveShell extends StatelessWidget {
  const ResponsiveShell({super.key});

  static const _pages = <Widget>[
    OrdersScreen(),
    TiffinScreen(),
    NotificationsScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final nav = Get.find<NavigationController>();

    return Scaffold(
      body: SafeArea(
        child: Obx(
          () => IndexedStack(index: nav.index.value, children: _pages),
        ),
      ),
      bottomNavigationBar: const MobileBottomNavigation(),
    );
  }
}
