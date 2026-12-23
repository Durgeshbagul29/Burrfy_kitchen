import 'package:burrfy_kitchen/burrfy_kitchen_app.dart';
import 'package:burrfy_kitchen/core/controllers/startup_controller.dart';
import 'package:burrfy_kitchen/core/services/push_notification_service.dart';
import 'package:burrfy_kitchen/core/widgets/app_system_ui_overlay.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

Future<void> main() async {
  final widgetsBinding = WidgetsFlutterBinding.ensureInitialized();

  // Edge-to-edge system UI for modern Android & iOS
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  final isDark =
      widgetsBinding.platformDispatcher.platformBrightness == Brightness.dark;
  SystemChrome.setSystemUIOverlayStyle(
    AppSystemUiOverlay.getOverlayStyle(isDark: isDark),
  );

  final initialRoute = await StartupController.bootstrap();
  await PushNotificationService().init();

  runApp(BurrfyKitchenApp(initialRoute: initialRoute));
}
