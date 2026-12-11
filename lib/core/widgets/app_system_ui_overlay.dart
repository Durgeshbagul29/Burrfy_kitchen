import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:burrfy_kitchen/core/utils/helpers/helper_functions.dart';

/// Reusable widget to manage edge-to-edge status bar & navigation bar overlays.
class AppSystemUiOverlay extends StatelessWidget {
  const AppSystemUiOverlay({
    super.key,
    required this.child,
    this.statusBarColor,
    this.statusBarIconBrightness,
    this.navigationBarColor,
    this.navigationBarIconBrightness,
    this.navigationBarDividerColor,
  });

  final Widget child;
  final Color? statusBarColor;
  final Brightness? statusBarIconBrightness;
  final Color? navigationBarColor;
  final Brightness? navigationBarIconBrightness;
  final Color? navigationBarDividerColor;

  /// Returns standard edge-to-edge overlay style based on dark mode.
  static SystemUiOverlayStyle getOverlayStyle({
    required bool isDark,
    Color? statusBarColor,
    Brightness? statusBarIconBrightness,
    Color? navigationBarColor,
    Brightness? navigationBarIconBrightness,
    Color? navigationBarDividerColor,
  }) {
    return SystemUiOverlayStyle(
      statusBarColor: statusBarColor ?? Colors.transparent,
      statusBarIconBrightness: statusBarIconBrightness ??
          (isDark ? Brightness.light : Brightness.dark),
      statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
      systemStatusBarContrastEnforced: false,
      systemNavigationBarColor: navigationBarColor ?? Colors.transparent,
      systemNavigationBarIconBrightness: navigationBarIconBrightness ??
          (isDark ? Brightness.light : Brightness.dark),
      systemNavigationBarDividerColor:
          navigationBarDividerColor ?? Colors.transparent,
      systemNavigationBarContrastEnforced: false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = AppHelperFunctions.isDarkMode(context);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: getOverlayStyle(
        isDark: isDark,
        statusBarColor: statusBarColor,
        statusBarIconBrightness: statusBarIconBrightness,
        navigationBarColor: navigationBarColor,
        navigationBarIconBrightness: navigationBarIconBrightness,
        navigationBarDividerColor: navigationBarDividerColor,
      ),
      child: child,
    );
  }
}
