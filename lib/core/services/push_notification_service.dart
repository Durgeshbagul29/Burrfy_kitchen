import 'package:firebase_messaging/firebase_messaging.dart';

import '../notifications/fcm_service.dart' as core;
import '../notifications/notification_payload.dart';

/// Top-level background handler required by `firebase_messaging`.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) =>
    core.firebaseMessagingBackgroundHandler(message);

/// Backward-compatible facade over [core.FcmService].
///
/// New code should prefer `core/notifications/` services directly.
class PushNotificationService {
  PushNotificationService._internal();

  static final PushNotificationService _instance =
      PushNotificationService._internal();

  factory PushNotificationService() => _instance;

  core.FcmService get _fcm => core.FcmService();

  bool get isFirebaseAvailable => _fcm.isFirebaseAvailable;

  Future<void> init() => _fcm.init();

  Future<void> initLocalNotificationsOnly() =>
      _fcm.localNotifications.initialize();

  Future<String?> getAndCacheFcmToken() => _fcm.getAndCacheFcmToken();

  Future<void> syncFcmTokenWithBackend({
    String? tokenOverride,
    bool force = false,
  }) =>
      _fcm.syncFcmTokenWithBackend(tokenOverride: tokenOverride, force: force);

  Future<void> onLoginComplete({
    String? fcmToken,
    String? zoneWiseTopic,
  }) =>
      _fcm.onLoginComplete(fcmToken: fcmToken, zoneWiseTopic: zoneWiseTopic);

  Future<void> onSessionEnded() => _fcm.onSessionEnded();

  Future<void> syncTopics({String? zoneTopic}) =>
      _fcm.topicManager.syncTopics(zoneTopic: zoneTopic);

  Future<({String deviceId, String deviceName})> getDeviceIdentity() =>
      _fcm.getDeviceIdentity();

  Future<void> showLocalNotification(RemoteMessage message) {
    final payload = NotificationPayload.fromMap(
      message.data,
      fallbackTitle: message.notification?.title,
      fallbackBody: message.notification?.body,
      fallbackImage: message.notification?.android?.imageUrl,
      messageId: message.messageId,
    );
    return _fcm.localNotifications.show(
      id: message.messageId?.hashCode,
      title: payload.title.isNotEmpty ? payload.title : 'Burrfy Kitchen',
      body: payload.body.isNotEmpty
          ? payload.body
          : 'You have a new notification',
      imageUrl: payload.image,
      payload: payload,
      playSound: true,
    );
  }

  Future<void> showLocalAlert({
    int? id,
    required String title,
    required String body,
    String? imageUrl,
    Map<String, dynamic>? payload,
  }) {
    final parsed = payload != null
        ? NotificationPayload.fromMap(
            payload,
            fallbackTitle: title,
            fallbackBody: body,
            fallbackImage: imageUrl,
          )
        : null;
    return _fcm.localNotifications.show(
      id: id,
      title: title,
      body: body,
      imageUrl: imageUrl,
      payload: parsed,
      playSound: true,
    );
  }
}
