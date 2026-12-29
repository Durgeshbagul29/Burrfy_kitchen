import 'dart:async';
import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../features/authentication/models/update_fcm_token_request.dart';
import '../network/api_exceptions.dart';
import '../repositories/auth_repository.dart';
import '../services/auth_session_service.dart';
import '../services/local_storage_service.dart';
import '../widgets/app_snackbar.dart';
import 'firebase_initializer.dart';
import 'local_notification_service.dart';
import 'notification_channel_config.dart';
import 'notification_deduplicator.dart';
import 'notification_navigation_handler.dart';
import 'notification_payload.dart';
import 'notification_permission_handler.dart';
import 'order_polling_service.dart';
import 'topic_subscription_manager.dart';

/// Top-level background handler required by `firebase_messaging`.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  try {
    await FirebaseInitializer.ensureInitialized();
    if (kDebugMode) {
      debugPrint('[Notifications] Background FCM ID: ${message.messageId}');
    }

    // Android auto-displays messages containing a `notification` block in
    // background/terminated states. Only show locally for data-only pushes.
    if (message.notification == null && message.data.isNotEmpty) {
      final local = LocalNotificationService();
      await local.initialize();
      final payload = NotificationPayload.fromMap(
        message.data,
        messageId: message.messageId,
      );
      await local.show(
        id: message.messageId?.hashCode,
        title: payload.title.isNotEmpty ? payload.title : 'Burrfy Kitchen',
        body: payload.body.isNotEmpty
            ? payload.body
            : 'You have a new notification',
        imageUrl: payload.image,
        payload: payload,
        playSound: payload.type.isUrgentOrderAlert || true,
      );
    }
  } catch (e) {
    if (kDebugMode) {
      debugPrint('[Notifications] Background handler error: $e');
    }
  }
}

/// Central FCM orchestration service for the Burrfy Kitchen Android app.
class FcmService {
  FcmService._internal() {
    localNotifications = LocalNotificationService();
    deduplicator = NotificationDeduplicator();
    permissionHandler = NotificationPermissionHandler(localNotifications.plugin);
    topicManager = TopicSubscriptionManager();
    navigationHandler = NotificationNavigationHandler();
    orderPollingService = OrderPollingService(
      localNotifications: localNotifications,
      deduplicator: deduplicator,
    );
  }

  static final FcmService _instance = FcmService._internal();
  factory FcmService() => _instance;

  late final LocalNotificationService localNotifications;
  late final NotificationDeduplicator deduplicator;
  late final NotificationPermissionHandler permissionHandler;
  late final TopicSubscriptionManager topicManager;
  late final NotificationNavigationHandler navigationHandler;
  late final OrderPollingService orderPollingService;

  bool _initialized = false;
  bool _listenersAttached = false;
  bool _isFirebaseAvailable = false;
  bool _isSyncingToken = false;

  StreamSubscription<RemoteMessage>? _onMessageSub;
  StreamSubscription<RemoteMessage>? _onMessageOpenedAppSub;
  StreamSubscription<String>? _onTokenRefreshSub;

  bool get isFirebaseAvailable => _isFirebaseAvailable;

  /// Initializes Firebase, local notification channel `stackfood`, permissions,
  /// listeners, and initial cold-start message check. Safe to call once.
  Future<void> init() async {
    if (_initialized) return;
    _initialized = true;

    _isFirebaseAvailable = await FirebaseInitializer.ensureInitialized();

    await localNotifications.initialize(
      onTap: (payload) => navigationHandler.handleTap(payload),
    );

    // Non-blocking runtime permission prompt (Android 13+).
    await permissionHandler.requestPermissions(
      firebaseAvailable: _isFirebaseAvailable,
    );

    if (!_isFirebaseAvailable) {
      orderPollingService.start();
      return;
    }

    try {
      FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[Notifications] onBackgroundMessage setup error: $e');
      }
    }

    _attachListenersOnce();

    // Pre-fetch and cache token (never log complete token).
    await getAndCacheFcmToken();

    // Handle cold-start notification tap from terminated state.
    NotificationPayload? initialPayload;
    try {
      final initialMessage =
          await FirebaseMessaging.instance.getInitialMessage();
      if (initialMessage != null) {
        initialPayload = _payloadFromMessage(initialMessage);
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[Notifications] getInitialMessage error: $e');
      }
    }

    // Fallback for cold-start taps on local notifications (e.g. data-only FCM).
    initialPayload ??= await localNotifications.getLaunchPayload();

    if (initialPayload != null) {
      final payload = initialPayload;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        navigationHandler.handleTap(payload);
      });
    }

    orderPollingService.start();
  }

  void _attachListenersOnce() {
    if (_listenersAttached) return;
    _listenersAttached = true;

    _onMessageSub = FirebaseMessaging.onMessage.listen(
      (RemoteMessage message) {
        unawaited(_handleForegroundMessage(message));
      },
    );

    _onMessageOpenedAppSub = FirebaseMessaging.onMessageOpenedApp.listen(
      (RemoteMessage message) {
        final payload = _payloadFromMessage(message);
        unawaited(navigationHandler.handleTap(payload));
      },
    );

    _onTokenRefreshSub = FirebaseMessaging.instance.onTokenRefresh.listen(
      (String newToken) {
        unawaited(_handleTokenRefresh(newToken));
      },
    );
  }

  Future<void> _handleForegroundMessage(RemoteMessage message) async {
    final payload = _payloadFromMessage(message);
    if (kDebugMode) {
      debugPrint(
        '[Notifications] Foreground type=${payload.rawType} '
        'orderId=${payload.orderId} id=${message.messageId}',
      );
    }

    // Immediate session teardown for kitchen suspension.
    if (payload.type == KitchenNotificationType.block) {
      await navigationHandler.handleBlockedEvent(payload);
      return;
    }

    // Deduplicate overlapping triggers for `(type, order_id)` / identifier.
    if (deduplicator.isDuplicate(payload.dedupeKey)) {
      return;
    }

    if (payload.type.isOrderEvent) {
      orderPollingService.notifyFcmOrderReceived();
    }

    if (payload.type == KitchenNotificationType.kitchenReactivated) {
      navigationHandler.handleReactivatedEvent(payload);
      return;
    }

    if (payload.type == KitchenNotificationType.kitchenTest) {
      final title =
          payload.title.isNotEmpty ? payload.title : 'Kitchen test push';
      final body = payload.body.isNotEmpty
          ? payload.body
          : 'Test push notification received.';
      await localNotifications.show(
        id: message.messageId?.hashCode,
        title: title,
        body: body,
        payload: payload,
        playSound: true,
      );
      if (Get.key.currentState != null) {
        AppSnackbar.info(title, body);
      }
      return;
    }

    final displayTitle = payload.title.isNotEmpty
        ? payload.title
        : (payload.isScheduled ? 'Scheduled Order' : 'Burrfy Kitchen');
    final displayBody = payload.body.isNotEmpty
        ? payload.body
        : 'You have a new notification';

    await localNotifications.show(
      id: message.messageId?.hashCode,
      title: displayTitle,
      body: displayBody,
      imageUrl: payload.image,
      payload: payload,
      playSound: true,
    );

    navigationHandler.refreshControllersForPayload(payload);
  }

  Future<void> _handleTokenRefresh(String newToken) async {
    final trimmed = newToken.trim();
    if (trimmed.isEmpty) return;

    await _cacheToken(trimmed);
    if (kDebugMode) {
      debugPrint(
        '[Notifications] Token refreshed: ${NotificationChannelConfig.maskToken(trimmed)}',
      );
    }

    // Immediately sync with Kitchen backend if logged in.
    await syncFcmTokenWithBackend(tokenOverride: trimmed, force: true);
  }

  /// Fetches the current FCM token, caches it locally, and returns it.
  Future<String?> getAndCacheFcmToken() async {
    if (!_isFirebaseAvailable) {
      return _readCachedToken();
    }

    try {
      final token = await FirebaseMessaging.instance.getToken();
      if (token != null && token.trim().isNotEmpty) {
        final trimmed = token.trim();
        await _cacheToken(trimmed);
        if (kDebugMode) {
          debugPrint(
            '[Notifications] FCM token ready: ${NotificationChannelConfig.maskToken(trimmed)}',
          );
        }
        return trimmed;
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[Notifications] Failed to get FCM token: $e');
      }
    }
    return _readCachedToken();
  }

  /// Synchronizes the FCM token with `PUT /api/v1/kitchen/update-fcm-token`.
  ///
  /// When [force] is `false`, skips the network call if the current token
  /// matches the last successfully registered token.
  Future<void> syncFcmTokenWithBackend({
    String? tokenOverride,
    bool force = false,
  }) async {
    if (_isSyncingToken) return;
    if (!Get.isRegistered<AuthSessionService>() ||
        !Get.isRegistered<AuthRepository>()) {
      return;
    }
    final session = Get.find<AuthSessionService>();
    if (!session.isAuthenticated.value) return;

    _isSyncingToken = true;
    try {
      final token = (tokenOverride ?? await getAndCacheFcmToken())?.trim();
      if (token == null || token.isEmpty) return;

      if (token.length > NotificationChannelConfig.maxFcmTokenLength) {
        if (kDebugMode) {
          debugPrint(
            '[Notifications] FCM token exceeds ${NotificationChannelConfig.maxFcmTokenLength} chars; skipping sync.',
          );
        }
        return;
      }

      final storage = _getStorage();
      await storage?.init();
      final lastRegistered = storage?.lastRegisteredFcmToken?.trim();

      if (!force && lastRegistered == token) {
        return;
      }

      final device = await getDeviceIdentity();
      await Get.find<AuthRepository>().updateFcmToken(
        UpdateFcmTokenRequest(
          fcmToken: token,
          deviceId: device.deviceId,
          deviceName: device.deviceName,
        ),
      );

      await storage?.setLastRegisteredFcmToken(token);
      if (kDebugMode) {
        debugPrint(
          '[Notifications] Synced FCM token: ${NotificationChannelConfig.maskToken(token)}',
        );
      }
    } on ValidationException catch (e) {
      if (kDebugMode) {
        debugPrint('[Notifications] FCM token rejected (422): ${e.message}');
      }
    } on UnauthorizedException {
      // Session interceptor handles logout.
    } on ApiException catch (e) {
      if (kDebugMode) {
        debugPrint(
          '[Notifications] FCM sync API failed (${e.statusCode}): ${e.message}',
        );
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[Notifications] FCM sync error: $e');
      }
    } finally {
      _isSyncingToken = false;
    }
  }

  /// Marks [token] as already registered (e.g. immediately after login sends it).
  Future<void> markTokenRegistered(String? token) async {
    final trimmed = token?.trim();
    if (trimmed == null || trimmed.isEmpty) return;
    final storage = _getStorage();
    await storage?.init();
    await storage?.setLastRegisteredFcmToken(trimmed);
  }

  /// Subscribes to `all_zone_restaurant` and the kitchen's `zone_wise_topic`,
  /// syncs the FCM token if needed, starts polling, and consumes any pending
  /// notification route stored before login.
  Future<void> onLoginComplete({
    String? fcmToken,
    String? zoneWiseTopic,
  }) async {
    if (fcmToken != null && fcmToken.trim().isNotEmpty) {
      await markTokenRegistered(fcmToken);
    }
    await topicManager.syncTopics(zoneTopic: zoneWiseTopic);
    orderPollingService.start();
    await navigationHandler.consumePendingNavigation();
  }

  /// Called on logout, `401 auth-001`, `403 auth-002`, or FCM `block`.
  Future<void> onSessionEnded() async {
    orderPollingService.stop();
    navigationHandler.clearPendingNavigation();
    deduplicator.clear();
    await topicManager.unsubscribeAll();
    final storage = _getStorage();
    await storage?.init();
    await storage?.setLastRegisteredFcmToken(null);
  }

  /// Resolves a stable `device_id` and human-readable `device_name`.
  Future<({String deviceId, String deviceName})> getDeviceIdentity() async {
    final storage = _getStorage();
    await storage?.init();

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
        final combined = '$brand $model'.trim();
        if (combined.isNotEmpty) {
          deviceName =
              combined.length > 100 ? combined.substring(0, 100) : combined;
        }
      }
    } catch (_) {
      // Fallback below.
    }

    if (deviceId.isEmpty) {
      deviceId =
          'android-${DateTime.now().millisecondsSinceEpoch}';
    }
    if (deviceId.length > 100) {
      deviceId = deviceId.substring(0, 100);
    }
    if (storage != null && storage.deviceId != deviceId) {
      await storage.setDeviceId(deviceId);
    }
    return (deviceId: deviceId, deviceName: deviceName);
  }

  NotificationPayload _payloadFromMessage(RemoteMessage message) {
    return NotificationPayload.fromMap(
      message.data,
      fallbackTitle: message.notification?.title,
      fallbackBody: message.notification?.body,
      fallbackImage: message.notification?.android?.imageUrl,
      messageId: message.messageId,
    );
  }

  Future<void> _cacheToken(String token) async {
    final storage = _getStorage();
    await storage?.init();
    await storage?.setFcmToken(token);
  }

  Future<String?> _readCachedToken() async {
    final storage = _getStorage();
    await storage?.init();
    return storage?.fcmToken;
  }

  LocalStorageService? _getStorage() {
    if (!Get.isRegistered<LocalStorageService>()) return null;
    return Get.find<LocalStorageService>();
  }

  void dispose() {
    _onMessageSub?.cancel();
    _onMessageOpenedAppSub?.cancel();
    _onTokenRefreshSub?.cancel();
    _listenersAttached = false;
  }
}
