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

  final index = 0.obs;
  DateTime? _lastBackPressTime;

  void go(int i) {
    if (i < 0 || i >= navItems.length) return;
    if (index.value == i) return;
    index.value = i;
    _lastBackPressTime = null;
  }

  void resetToDashboard() {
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
