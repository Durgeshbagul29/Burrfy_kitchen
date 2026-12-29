import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:path_provider/path_provider.dart';

import 'notification_channel_config.dart';
import 'notification_payload.dart';

typedef NotificationTapCallback = void Function(NotificationPayload payload);

/// Wraps `flutter_local_notifications` and configures the exact `stackfood`
/// Android notification channel with `IMPORTANCE_HIGH` and custom sound.
class LocalNotificationService {
  LocalNotificationService({
    FlutterLocalNotificationsPlugin? plugin,
  }) : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;

  bool _initialized = false;
  NotificationTapCallback? _onTap;

  FlutterLocalNotificationsPlugin get plugin => _plugin;

  /// Returns the tapped notification payload if the app was cold-started from
  /// a local notification banner (e.g. a data-only FCM push).
  Future<NotificationPayload?> getLaunchPayload() async {
    try {
      final details = await _plugin.getNotificationAppLaunchDetails();
      if (details?.didNotificationLaunchApp != true) return null;
      final raw = details?.notificationResponse?.payload;
      return NotificationPayload.tryFromJsonString(raw);
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[Notifications] getNotificationAppLaunchDetails error: $e');
      }
      return null;
    }
  }

  Future<void> initialize({NotificationTapCallback? onTap}) async {
    if (onTap != null) {
      _onTap = onTap;
    }
    if (_initialized) return;

    try {
      const androidSettings = AndroidInitializationSettings(
        '@mipmap/ic_launcher',
      );
      const initSettings = InitializationSettings(
        android: androidSettings,
      );

      await _plugin.initialize(
        settings: initSettings,
        onDidReceiveNotificationResponse: (NotificationResponse response) {
          final parsed =
              NotificationPayload.tryFromJsonString(response.payload);
          if (parsed != null) {
            _onTap?.call(parsed);
          } else {
            _onTap?.call(
              const NotificationPayload(
                type: KitchenNotificationType.general,
                rawType: 'general',
              ),
            );
          }
        },
      );

      const channel = AndroidNotificationChannel(
        NotificationChannelConfig.channelId,
        NotificationChannelConfig.channelName,
        description: NotificationChannelConfig.channelDescription,
        importance: Importance.high,
        playSound: true,
        sound: RawResourceAndroidNotificationSound(
          NotificationChannelConfig.soundResourceName,
        ),
        enableVibration: true,
        enableLights: true,
        showBadge: true,
      );

      await _plugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(channel);

      _initialized = true;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[Notifications] Local notification init error: $e');
      }
    }
  }

  /// Displays a heads-up notification on channel `stackfood`.
  Future<void> show({
    int? id,
    required String title,
    required String body,
    String? imageUrl,
    NotificationPayload? payload,
    bool playSound = true,
  }) async {
    try {
      await initialize();

      AndroidNotificationDetails androidDetails;
      if (imageUrl != null && imageUrl.trim().isNotEmpty) {
        try {
          final file = await _downloadImageToTemp(imageUrl.trim());
          final bigPicture = FilePathAndroidBitmap(file.path);
          androidDetails = _buildAndroidDetails(
            playSound: playSound,
            styleInformation: BigPictureStyleInformation(
              bigPicture,
              largeIcon: bigPicture,
              contentTitle: title,
              summaryText: body,
              hideExpandedLargeIcon: false,
            ),
          );
        } catch (_) {
          androidDetails = _buildAndroidDetails(playSound: playSound);
        }
      } else {
        androidDetails = _buildAndroidDetails(playSound: playSound);
      }

      final notificationId = (id != null && id != 0)
          ? id
          : DateTime.now().millisecondsSinceEpoch ~/ 1000;

      await _plugin.show(
        id: notificationId,
        title: title,
        body: body,
        notificationDetails: NotificationDetails(android: androidDetails),
        payload: payload?.toJsonString(),
      );
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[Notifications] Failed to show local notification: $e');
      }
    }
  }

  AndroidNotificationDetails _buildAndroidDetails({
    required bool playSound,
    StyleInformation? styleInformation,
  }) {
    return AndroidNotificationDetails(
      NotificationChannelConfig.channelId,
      NotificationChannelConfig.channelName,
      channelDescription: NotificationChannelConfig.channelDescription,
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
      channelShowBadge: true,
      enableLights: true,
      enableVibration: true,
      playSound: playSound,
      sound: playSound
          ? const RawResourceAndroidNotificationSound(
              NotificationChannelConfig.soundResourceName,
            )
          : null,
      visibility: NotificationVisibility.public,
      styleInformation: styleInformation,
    );
  }

  Future<File> _downloadImageToTemp(String imageUrl) async {
    final tempDir = await getTemporaryDirectory();
    final filePath =
        '${tempDir.path}/notif_img_${DateTime.now().millisecondsSinceEpoch}.jpg';
    await Dio().download(imageUrl, filePath);
    return File(filePath);
  }
}
