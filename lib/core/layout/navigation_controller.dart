import 'package:flutter/material.dart';
import 'package:get/get.dart';

class NavItem {
  const NavItem(this.label, this.icon, this.selectedIcon);
  final String label;
  final IconData icon;
  final IconData selectedIcon;
}

const navItems = <NavItem>[
  NavItem('Orders', Icons.receipt_long_outlined, Icons.receipt_long_rounded),
  NavItem('Tiffins', Icons.lunch_dining_outlined, Icons.lunch_dining_rounded),
  NavItem('Notifications', Icons.notifications_outlined,
      Icons.notifications_rounded),
  NavItem('Profile', Icons.storefront_outlined, Icons.storefront_rounded),
];

class NavigationController extends GetxController {
  final index = 0.obs;

  void go(int i) => index.value = i;
}
