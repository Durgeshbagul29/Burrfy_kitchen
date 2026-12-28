import 'package:flutter/material.dart';
import 'package:get/get.dart';

class NavItem {
  const NavItem(this.label, this.icon, this.selectedIcon);
  final String label;
  final IconData icon;
  final IconData selectedIcon;
}

const navItems = <NavItem>[
  NavItem('Dashboard', Icons.dashboard_outlined, Icons.dashboard_rounded),
  NavItem('Orders', Icons.receipt_long_outlined, Icons.receipt_long_rounded),
  NavItem('Tiffins', Icons.lunch_dining_outlined, Icons.lunch_dining_rounded),
  NavItem('Profile', Icons.storefront_outlined, Icons.storefront_rounded),
];

class NavigationController extends GetxController {
  static const Duration _backPressExitWindow = Duration(seconds: 2);
  static const Duration _scrollToTopDuration = Duration(milliseconds: 280);

  final index = 0.obs;
  final Map<int, ScrollController> _scrollControllers =
      <int, ScrollController>{};
  DateTime? _lastBackPressTime;

  void registerScrollController(int tabIndex, ScrollController controller) {
    _scrollControllers[tabIndex] = controller;
  }

  void unregisterScrollController(int tabIndex, ScrollController controller) {
    if (identical(_scrollControllers[tabIndex], controller)) {
      _scrollControllers.remove(tabIndex);
    }
  }

  void scrollToTop(int tabIndex, {bool animate = false}) {
    final controller = _scrollControllers[tabIndex];
    if (controller == null || !controller.hasClients) return;
    if (controller.position.pixels <= 0) return;

    if (animate) {
      controller.animateTo(
        0,
        duration: _scrollToTopDuration,
        curve: Curves.easeOutCubic,
      );
    } else {
      controller.jumpTo(0);
    }
  }

  void go(int i) {
    if (i < 0 || i >= navItems.length) return;
    if (index.value == i) {
      scrollToTop(i, animate: true);
      return;
    }
    scrollToTop(i);
    index.value = i;
    _lastBackPressTime = null;
  }

  void resetToDashboard() {
    scrollToTop(0, animate: index.value == 0);
    if (index.value == 0) return;
    index.value = 0;
    _lastBackPressTime = null;
  }

  /// Handles system back button presses on the main navigation shell.
  ///
  /// Returns `true` when the user presses back twice on the Dashboard within
  /// [_backPressExitWindow] to exit the app; otherwise navigates back to
  /// Dashboard or triggers [onShowExitPrompt] and returns `false`.
  bool handleBackPress({
    required VoidCallback onShowExitPrompt,
    DateTime? now,
  }) {
    if (index.value != 0) {
      resetToDashboard();
      return false;
    }

    final currentTime = now ?? DateTime.now();
    final isWithinWindow = _lastBackPressTime != null &&
        currentTime.difference(_lastBackPressTime!) <= _backPressExitWindow;

    if (isWithinWindow) {
      _lastBackPressTime = null;
      return true;
    }

    _lastBackPressTime = currentTime;
    onShowExitPrompt();
    return false;
  }
}
