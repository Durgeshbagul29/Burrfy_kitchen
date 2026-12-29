import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import 'core/layout/animated_tab_view.dart';
import 'core/layout/curved_bottom_nav_bar.dart';
import 'core/layout/navigation_controller.dart';
import 'core/notifications/fcm_service.dart';
import 'core/utils/constants/app_text.dart';
import 'core/widgets/app_snackbar.dart';
import 'features/dashboard/screens/dashboard_screen.dart';
import 'features/orders/screens/orders/orders_screen.dart';
import 'features/profile/screens/profile/profile_screen.dart';
import 'features/tiffin/screens/tiffin/tiffin_screen.dart';

/// Hosts bottom-navigation tabs: Dashboard, Orders, Tiffins, Profile.
class NavigationMenu extends StatefulWidget {
  const NavigationMenu({super.key});

  @override
  State<NavigationMenu> createState() => _NavigationMenuState();
}

class _NavigationMenuState extends State<NavigationMenu> {
  static const List<Widget> _screens = <Widget>[
    DashboardScreen(),
    OrdersScreen(),
    TiffinScreen(),
    ProfileScreen(),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      FcmService().navigationHandler.consumePendingNavigation();
    });
  }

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
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        extendBody: true,
        body: Obx(() {
          final safeIndex = nav.index.value.clamp(0, _screens.length - 1);
          return AnimatedTabView(
            currentIndex: safeIndex,
            children: _screens,
          );
        }),
        bottomNavigationBar: Obx(() {
          final safeIndex = nav.index.value.clamp(0, _screens.length - 1);
          return CurvedBottomNavBar(
            items: navItems,
            currentIndex: safeIndex,
            onTap: nav.go,
          );
        }),
      ),
    );
  }
}
