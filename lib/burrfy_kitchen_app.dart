import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:burrfy_kitchen/core/utils/constants/app_constants.dart';
import 'core/bindings/initial_binding.dart';
import 'core/routes/app_pages.dart';
import 'core/routes/app_routes.dart';
import 'core/theme/dark_theme.dart';
import 'core/theme/light_theme.dart';
import 'core/widgets/app_system_ui_overlay.dart';

class BurrfyKitchenApp extends StatelessWidget {
  const BurrfyKitchenApp({
    super.key,
    this.initialRoute = Routes.onboarding,
  });

  final String initialRoute;

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: buildLightTheme(),
      darkTheme: buildDarkTheme(),
      themeMode: ThemeMode.light,
      builder: (context, child) {
        return AppSystemUiOverlay(
          child: child ?? const SizedBox.shrink(),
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
