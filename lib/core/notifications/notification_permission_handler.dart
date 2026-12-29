import 'dart:io';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// Requests Android 13+ (`POST_NOTIFICATIONS`) and FCM runtime permissions
/// without ever blocking login or normal app usage if denied.
class NotificationPermissionHandler {
  NotificationPermissionHandler(this._localNotifications);

  final FlutterLocalNotificationsPlugin _localNotifications;

  Future<bool> requestPermissions({required bool firebaseAvailable}) async {
    var granted = true;

    try {
      if (firebaseAvailable) {
        final settings = await FirebaseMessaging.instance.requestPermission(
          alert: true,
          announcement: false,
          badge: true,
          carPlay: false,
          criticalAlert: false,
          provisional: false,
          sound: true,
        );
        granted = settings.authorizationStatus ==
                AuthorizationStatus.authorized ||
            settings.authorizationStatus == AuthorizationStatus.provisional;
        if (kDebugMode) {
          debugPrint(
            '[Notifications] FCM permission: ${settings.authorizationStatus}',
          );
        }
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[Notifications] FCM permission request error: $e');
      }
    }

    try {
      if (Platform.isAndroid) {
        final androidImpl = _localNotifications
            .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin>();
        final androidGranted =
            await androidImpl?.requestNotificationsPermission();
        if (androidGranted != null) {
          granted = androidGranted;
        }
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[Notifications] Android permission request error: $e');
      }
    }

    return granted;
  }

  /// Checks whether Android notifications are currently enabled without prompting.
  Future<bool> areNotificationsEnabled() async {
    if (!Platform.isAndroid) return true;
    try {
      final androidImpl = _localNotifications
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>();
      return await androidImpl?.areNotificationsEnabled() ?? true;
    } catch (_) {
      return true;
    }
  }
}
