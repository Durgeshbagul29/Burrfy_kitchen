import 'dart:convert';
import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:dio/dio.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import 'package:path_provider/path_provider.dart';

import 'package:burrfy_kitchen/features/authentication/models/update_fcm_token_request.dart';
import '../repositories/auth_repository.dart';
import '../../features/notifications/controllers/notifications_controller.dart';
import '../../features/orders/controllers/orders_controller.dart';
import '../routes/app_routes.dart';
import 'auth_session_service.dart';
import 'local_storage_service.dart';

/// Top-level background handler required by `firebase_messaging`.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  try {
    await Firebase.initializeApp();
    if (kDebugMode) {
      debugPrint('[PushNotification] Background FCM ID: ${message.messageId}');
    }

    // Data-only messages do not automatically show a tray alert on Android.
    if (message.notification == null && message.data.isNotEmpty) {
      await PushNotificationService().initLocalNotificationsOnly();
      await PushNotificationService().showLocalNotification(message);
    }
  } catch (e) {
    if (kDebugMode) {
      debugPrint('[PushNotification] Background handler error: $e');
    }
  }
}

/// Manages Firebase Cloud Messaging (FCM) and local notifications.
class PushNotificationService {
  PushNotificationService._internal();

  static final PushNotificationService _instance =
      PushNotificationService._internal();

  factory PushNotificationService() => _instance;

  static const String _channelId = 'high_importance_channel';
  static const String _channelName = 'High Importance Notifications';
  static const String _channelDescription =
      'Used for incoming kitchen orders, tiffin updates, and alerts.';

  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  bool _isLocalNotificationsInitialized = false;
  bool _isFirebaseAvailable = false;

  bool get isFirebaseAvailable => _isFirebaseAvailable;

  /// Initializes Firebase, local notifications, permissions, and FCM listeners.
  Future<void> init() async {
    try {
      await Firebase.initializeApp();
      _isFirebaseAvailable = true;
      if (kDebugMode) {
        debugPrint('[PushNotification] Firebase initialized.');
      }
    } catch (e) {
      _isFirebaseAvailable = false;
      if (kDebugMode) {
        debugPrint(
          '[PushNotification] Firebase not configured or failed to init: $e',
        );
      }
    }

    await initLocalNotificationsOnly();
    await _requestPermissions();

    if (!_isFirebaseAvailable) return;

    try {
      FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[PushNotification] onBackgroundMessage error: $e');
      }
    }

    try {
      await FirebaseMessaging.instance
          .setForegroundNotificationPresentationOptions(
        alert: true,
        badge: true,
        sound: true,
      );
    } catch (e) {
      if (kDebugMode) {
        debugPrint(
          '[PushNotification] Foreground presentation options error: $e',
        );
      }
    }

    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      if (kDebugMode) {
        debugPrint(
          '[PushNotification] Foreground message: ${message.notification?.title} | ${message.data}',
        );
      }
      showLocalNotification(message);
      _refreshControllersOnIncomingMessage(message.data);
    });

    await getAndCacheFcmToken();

    FirebaseMessaging.instance.onTokenRefresh.listen((String newToken) async {
      await _cacheToken(newToken);
      await syncFcmTokenWithBackend(tokenOverride: newToken);
    });

    FirebaseMessaging.onMessageOpenedApp.listen(_handleNotificationTap);

    FirebaseMessaging.instance.getInitialMessage().then((message) {
      if (message != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _handleNotificationTap(message);
        });
      }
    });
  }

  /// Initializes only the local notification plugin and Android channel.
  /// Safe to call from background isolates.
  Future<void> initLocalNotificationsOnly() async {
    if (_isLocalNotificationsInitialized) return;

    try {
      const androidSettings = AndroidInitializationSettings(
        '@mipmap/ic_launcher',
      );
      const iosSettings = DarwinInitializationSettings(
        requestSoundPermission: true,
        requestBadgePermission: true,
        requestAlertPermission: true,
      );

      const initSettings = InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
      );

      await flutterLocalNotificationsPlugin.initialize(
        settings: initSettings,
        onDidReceiveNotificationResponse: (NotificationResponse response) {
          final payload = response.payload;
          if (payload != null && payload.isNotEmpty) {
            try {
              final data = Map<String, dynamic>.from(
                jsonDecode(payload) as Map,
              );
              _handleNotificationTapFromPayload(data);
            } catch (e) {
              if (kDebugMode) {
                debugPrint('[PushNotification] Payload decode error: $e');
              }
            }
          } else {
            Get.toNamed(Routes.notifications);
          }
        },
      );

      const channel = AndroidNotificationChannel(
        _channelId,
        _channelName,
        description: _channelDescription,
        importance: Importance.max,
        playSound: true,
        enableVibration: true,
        showBadge: true,
      );

      await flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(channel);

      _isLocalNotificationsInitialized = true;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[PushNotification] Local notification init error: $e');
      }
    }
  }

  Future<void> _requestPermissions() async {
    try {
      if (_isFirebaseAvailable) {
        final settings = await FirebaseMessaging.instance.requestPermission(
          alert: true,
          announcement: false,
          badge: true,
          carPlay: false,
          criticalAlert: false,
          provisional: false,
          sound: true,
        );
        if (kDebugMode) {
          debugPrint(
            '[PushNotification] FCM permission: ${settings.authorizationStatus}',
          );
        }
      }

      if (Platform.isAndroid) {
        final androidImpl = flutterLocalNotificationsPlugin
            .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin>();
        await androidImpl?.requestNotificationsPermission();
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[PushNotification] Permission request error: $e');
      }
    }
  }

  /// Fetches the current FCM token, caches it locally, and returns it.
  Future<String?> getAndCacheFcmToken() async {
    if (!_isFirebaseAvailable) {
      return _readCachedToken();
    }

    try {
      final token = await FirebaseMessaging.instance.getToken();
      if (token != null && token.isNotEmpty) {
        await _cacheToken(token);
        if (kDebugMode) {
          debugPrint('[PushNotification] FCM Token: $token');
        }
        return token;
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[PushNotification] Failed to get FCM token: $e');
      }
    }
    return _readCachedToken();
  }

  /// Syncs the cached or fresh FCM token with `PUT /api/v1/kitchen/update-fcm-token`
  /// when the user has an active authenticated session.
  Future<void> syncFcmTokenWithBackend({String? tokenOverride}) async {
    try {
      if (!Get.isRegistered<AuthSessionService>() ||
          !Get.isRegistered<AuthRepository>()) {
        return;
      }
      final session = Get.find<AuthSessionService>();
      if (!session.isAuthenticated.value) return;

      final token = tokenOverride ?? await getAndCacheFcmToken();
      if (token == null || token.trim().isEmpty) return;

      final device = await getDeviceIdentity();
      await Get.find<AuthRepository>().updateFcmToken(
        UpdateFcmTokenRequest(
          fcmToken: token.trim(),
          deviceId: device.deviceId,
          deviceName: device.deviceName,
        ),
      );
      if (kDebugMode) {
        debugPrint('[PushNotification] Synced FCM token with backend.');
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[PushNotification] Backend FCM sync skipped/failed: $e');
      }
    }
  }

  /// Resolves a stable `device_id` and human-readable `device_name` for auth/FCM APIs.
  Future<({String deviceId, String deviceName})> getDeviceIdentity() async {
    LocalStorageService? storage;
    if (Get.isRegistered<LocalStorageService>()) {
      storage = Get.find<LocalStorageService>();
      await storage.init();
    }

    var deviceId = storage?.deviceId ?? '';
    var deviceName = 'Kitchen Device';

    try {
      final plugin = DeviceInfoPlugin();
      if (Platform.isAndroid) {
        final info = await plugin.androidInfo;
        if (deviceId.isEmpty) {
          deviceId = info.id.isNotEmpty
              ? 'android-${info.id}'
              : 'android-${info.model.replaceAll(' ', '-').toLowerCase()}';
        }
        final brand = info.brand.trim();
        final model = info.model.trim();
        deviceName = '$brand $model'.trim();
      } else if (Platform.isIOS) {
        final info = await plugin.iosInfo;
        if (deviceId.isEmpty) {
          deviceId = info.identifierForVendor ?? 'ios-kitchen-device';
        }
        deviceName = info.name.isNotEmpty ? info.name : info.utsname.machine;
      }
    } catch (_) {
      // Fallback below if device_info_plus fails.
    }

    if (deviceId.isEmpty) {
      deviceId =
          '${Platform.operatingSystem}-${DateTime.now().millisecondsSinceEpoch}';
    }
    if (storage != null && storage.deviceId != deviceId) {
      await storage.setDeviceId(deviceId);
    }
    return (deviceId: deviceId, deviceName: deviceName);
  }

  /// Displays a local notification from an incoming [RemoteMessage].
  Future<void> showLocalNotification(RemoteMessage message) async {
    var title = message.notification?.title;
    var body = message.notification?.body;

    if (title == null || title.isEmpty) {
      title = message.data['title']?.toString() ??
          message.data['subject']?.toString();
    }
    if (body == null || body.isEmpty) {
      body = message.data['body']?.toString() ??
          message.data['message']?.toString() ??
          message.data['description']?.toString();
    }

    if ((title == null || title.isEmpty) && (body == null || body.isEmpty)) {
      if (message.data.isEmpty) return;
      title = 'Burrfy Kitchen';
      body = 'You have a new notification';
    }

    final imageUrl = message.data['image']?.toString() ??
        message.notification?.android?.imageUrl;

    await showLocalAlert(
      id: message.messageId?.hashCode,
      title: title ?? 'Burrfy Kitchen',
      body: body ?? '',
      imageUrl: imageUrl,
      payload: message.data,
    );
  }

  /// Displays a local notification with optional big-picture image and JSON payload.
  Future<void> showLocalAlert({
    int? id,
    required String title,
    required String body,
    String? imageUrl,
    Map<String, dynamic>? payload,
  }) async {
    try {
      await initLocalNotificationsOnly();

      AndroidNotificationDetails androidDetails;
      if (imageUrl != null && imageUrl.isNotEmpty) {
        try {
          final file = await _downloadImageToTemp(imageUrl);
          final bigPicture = FilePathAndroidBitmap(file.path);
          androidDetails = AndroidNotificationDetails(
            _channelId,
            _channelName,
            channelDescription: _channelDescription,
            importance: Importance.max,
            priority: Priority.high,
            icon: '@mipmap/ic_launcher',
            channelShowBadge: true,
            enableLights: true,
            enableVibration: true,
            playSound: true,
            visibility: NotificationVisibility.public,
            styleInformation: BigPictureStyleInformation(
              bigPicture,
              largeIcon: bigPicture,
              contentTitle: title,
              summaryText: body,
              hideExpandedLargeIcon: false,
            ),
          );
        } catch (_) {
          androidDetails = _defaultAndroidDetails();
        }
      } else {
        androidDetails = _defaultAndroidDetails();
      }

      final notificationId =
          (id != null && id != 0)
              ? id
              : DateTime.now().millisecondsSinceEpoch ~/ 1000;

      await flutterLocalNotificationsPlugin.show(
        id: notificationId,
        title: title,
        body: body,
        notificationDetails: NotificationDetails(
          android: androidDetails,
          iOS: const DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
          ),
        ),
        payload: payload != null ? jsonEncode(payload) : null,
      );
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[PushNotification] showLocalAlert error: $e');
      }
    }
  }

  AndroidNotificationDetails _defaultAndroidDetails() {
    return const AndroidNotificationDetails(
      _channelId,
      _channelName,
      channelDescription: _channelDescription,
      importance: Importance.max,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
      channelShowBadge: true,
      enableLights: true,
      enableVibration: true,
      playSound: true,
      visibility: NotificationVisibility.public,
    );
  }

  Future<File> _downloadImageToTemp(String imageUrl) async {
    final tempDir = await getTemporaryDirectory();
    final filePath =
        '${tempDir.path}/notif_img_${DateTime.now().millisecondsSinceEpoch}.jpg';
    await Dio().download(imageUrl, filePath);
    return File(filePath);
  }

  void _refreshControllersOnIncomingMessage(Map<String, dynamic> data) {
    if (Get.isRegistered<NotificationsController>()) {
      Get.find<NotificationsController>().load();
    }
    final type = (data['type']?.toString() ?? '').toLowerCase();
    if (type.contains('order') || data.containsKey('order_id')) {
      if (Get.isRegistered<OrdersController>()) {
        Get.find<OrdersController>().load();
      }
    }
  }

  void _handleNotificationTap(RemoteMessage message) {
    _handleNotificationTapFromPayload(message.data);
  }

  void _handleNotificationTapFromPayload(Map<String, dynamic> data) {
    if (data.isEmpty) {
      Get.toNamed(Routes.notifications);
      return;
    }

    final type = (data['type'] ?? data['notification_type'] ?? '')
        .toString()
        .toLowerCase()
        .trim();
    final orderId = (data['order_id'] ?? data['orderId'])?.toString();
    final subscriptionId =
        (data['subscription_id'] ?? data['subscriptionId'])?.toString();
    final referenceId =
        (data['reference_id'] ?? data['id'])?.toString();

    if (orderId != null && orderId.isNotEmpty) {
      Get.toNamed(Routes.orderDetails, arguments: orderId);
      return;
    }
    if (subscriptionId != null && subscriptionId.isNotEmpty) {
      Get.toNamed(Routes.subscriptionDetails, arguments: subscriptionId);
      return;
    }
    if ((type.contains('order') || type.contains('payment')) &&
        referenceId != null &&
        referenceId.isNotEmpty) {
      Get.toNamed(Routes.orderDetails, arguments: referenceId);
      return;
    }
    if ((type.contains('tiffin') || type.contains('subscription')) &&
        referenceId != null &&
        referenceId.isNotEmpty) {
      Get.toNamed(Routes.subscriptionDetails, arguments: referenceId);
      return;
    }

    Get.toNamed(Routes.notifications);
  }

  Future<void> _cacheToken(String token) async {
    if (Get.isRegistered<LocalStorageService>()) {
      final storage = Get.find<LocalStorageService>();
      await storage.init();
      await storage.setFcmToken(token);
    }
  }

  Future<String?> _readCachedToken() async {
    if (Get.isRegistered<LocalStorageService>()) {
      final storage = Get.find<LocalStorageService>();
      await storage.init();
      return storage.fcmToken;
    }
    return null;
  }
}
