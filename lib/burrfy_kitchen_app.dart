import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:burrfy_kitchen/core/utils/constants/app_constants.dart';
import 'core/bindings/initial_binding.dart';
import 'core/routes/app_pages.dart';
import 'core/routes/app_routes.dart';
import 'core/services/local_storage_service.dart';
import 'core/theme/dark_theme.dart';
import 'core/theme/light_theme.dart';
import 'core/widgets/app_system_ui_overlay.dart';

class BurrfyKitchenApp extends StatelessWidget {
  const BurrfyKitchenApp({
    super.key,
    this.initialRoute = Routes.onboarding,
  });

  final String initialRoute;

  static final ThemeData _lightTheme = buildLightTheme();
  static final ThemeData _darkTheme = buildDarkTheme();
  static const Duration _themeTransitionDuration = Duration(milliseconds: 420);
  static const Curve _themeTransitionCurve = Curves.easeInOutCubic;

  @override
  Widget build(BuildContext context) {
    final initialThemeMode = Get.isRegistered<LocalStorageService>()
        ? Get.find<LocalStorageService>().themeMode
        : ThemeMode.light;

    return GetMaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: _lightTheme,
      darkTheme: _darkTheme,
      themeMode: initialThemeMode,
      builder: (context, child) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        return AnimatedTheme(
          data: isDark ? _darkTheme : _lightTheme,
          duration: _themeTransitionDuration,
          curve: _themeTransitionCurve,
          child: AppSystemUiOverlay(
            child: child ?? const SizedBox.shrink(),
          ),
        );
      },
      initialBinding: InitialBinding(),
      initialRoute: initialRoute,
      defaultTransition: Transition.cupertino,
      transitionDuration: const Duration(milliseconds: 260),
      getPages: AppPages.pages,
    );
  }
}
