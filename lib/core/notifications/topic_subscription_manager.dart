import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import '../services/local_storage_service.dart';
import 'firebase_initializer.dart';
import 'notification_channel_config.dart';

/// Manages FCM topic subscriptions for admin broadcast notifications:
/// - `all_zone_restaurant`
/// - `<zone_wise_topic>` (from login or `GET /api/v1/kitchen/me`)
class TopicSubscriptionManager {
  TopicSubscriptionManager();

  bool _isSyncing = false;

  /// Subscribes to `all_zone_restaurant` and [zoneTopic].
  ///
  /// If a different zone topic was previously subscribed, unsubscribes from
  /// the old one first. Retries once on transient errors.
  Future<void> syncTopics({String? zoneTopic}) async {
    if (!FirebaseInitializer.isInitialized || _isSyncing) return;
    _isSyncing = true;

    try {
      final storage = _getStorage();
      await storage?.init();

      final newZone = (zoneTopic?.trim().isNotEmpty == true)
          ? zoneTopic!.trim()
          : storage?.zoneWiseTopic?.trim();
      final previousZone = storage?.subscribedZoneTopic?.trim();

      // Always ensure global restaurant broadcast topic subscription.
      await _subscribeWithRetry(
        NotificationChannelConfig.allZoneRestaurantTopic,
      );

      // If zone topic changed, unsubscribe from the previous zone first.
      if (previousZone != null &&
          previousZone.isNotEmpty &&
          previousZone != newZone) {
        await _unsubscribeWithRetry(previousZone);
        await storage?.setSubscribedZoneTopic(null);
      }

      // Subscribe to the new zone topic if available.
      if (newZone != null && newZone.isNotEmpty) {
        final ok = await _subscribeWithRetry(newZone);
        if (ok) {
          await storage?.setSubscribedZoneTopic(newZone);
        }
      }
    } finally {
      _isSyncing = false;
    }
  }

  /// Unsubscribes from `all_zone_restaurant` and any persisted zone topic.
  Future<void> unsubscribeAll() async {
    final storage = _getStorage();
    await storage?.init();
    final currentZone =
        storage?.subscribedZoneTopic?.trim() ?? storage?.zoneWiseTopic?.trim();

    if (FirebaseInitializer.isInitialized) {
      await _unsubscribeWithRetry(
        NotificationChannelConfig.allZoneRestaurantTopic,
      );
      if (currentZone != null && currentZone.isNotEmpty) {
        await _unsubscribeWithRetry(currentZone);
      }
    }

    await storage?.setSubscribedZoneTopic(null);
  }

  Future<bool> _subscribeWithRetry(String topic) async {
    for (var attempt = 1; attempt <= 2; attempt++) {
      try {
        await FirebaseMessaging.instance.subscribeToTopic(topic);
        if (kDebugMode) {
          debugPrint('[Notifications] Subscribed to topic: $topic');
        }
        return true;
      } catch (e) {
        if (kDebugMode) {
          debugPrint(
            '[Notifications] Topic subscribe failed ($topic, attempt $attempt): $e',
          );
        }
        if (attempt == 1) {
          await Future<void>.delayed(const Duration(seconds: 2));
        }
      }
    }
    return false;
  }

  Future<bool> _unsubscribeWithRetry(String topic) async {
    for (var attempt = 1; attempt <= 2; attempt++) {
      try {
        await FirebaseMessaging.instance.unsubscribeFromTopic(topic);
        if (kDebugMode) {
          debugPrint('[Notifications] Unsubscribed from topic: $topic');
        }
        return true;
      } catch (e) {
        if (kDebugMode) {
          debugPrint(
            '[Notifications] Topic unsubscribe failed ($topic, attempt $attempt): $e',
          );
        }
        if (attempt == 1) {
          await Future<void>.delayed(const Duration(seconds: 1));
        }
      }
    }
    return false;
  }

  LocalStorageService? _getStorage() {
    if (!Get.isRegistered<LocalStorageService>()) return null;
    return Get.find<LocalStorageService>();
  }
}
