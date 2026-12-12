import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import 'core/layout/navigation_controller.dart';
import 'core/utils/constants/app_text.dart';
import 'core/widgets/app_snackbar.dart';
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
    TiffinScreen(),
    SafeArea(bottom: false, child: ProfileScreen()),
  ];

  @override
  Widget build(BuildContext context) {
    final nav = Get.find<NavigationController>();

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        final shouldExit = nav.handleBackPress(
          onShowExitPrompt: () {
            AppSnackbar.info(
              AppText.exitAppTitle,
              AppText.pressBackAgainToExit,
              duration: const Duration(seconds: 2),
            );
          },
        );
        if (shouldExit) {
          if (Get.isSnackbarOpen) Get.closeCurrentSnackbar();
          SystemNavigator.pop();
        }
      },
      child: Scaffold(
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
      ),
    );
  }
}
