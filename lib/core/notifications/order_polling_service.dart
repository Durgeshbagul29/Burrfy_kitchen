import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../features/orders/controllers/orders_controller.dart';
import '../network/api_exceptions.dart';
import '../repositories/order_repository.dart';
import '../services/auth_session_service.dart';
import 'local_notification_service.dart';
import 'notification_channel_config.dart';
import 'notification_deduplicator.dart';
import 'notification_payload.dart';

/// Lifecycle-aware fallback order polling service.
///
/// Polls `GET /api/v1/kitchen/orders/unseen` every 12 seconds while the app is
/// in the foreground and the user is authenticated. Automatically pauses when
/// backgrounded and prevents overlapping API calls.
class OrderPollingService extends GetxService with WidgetsBindingObserver {
  OrderPollingService({
    LocalNotificationService? localNotifications,
    NotificationDeduplicator? deduplicator,
    Duration? interval,
  })  : _localNotifications = localNotifications,
        _deduplicator = deduplicator,
        _interval = interval ?? NotificationChannelConfig.orderPollInterval;

  final LocalNotificationService? _localNotifications;
  final NotificationDeduplicator? _deduplicator;
  final Duration _interval;

  Timer? _timer;
  bool _isPolling = false;
  bool _isForeground = true;
  bool _observerAttached = false;

  int _lastUnseenCount = 0;
  DateTime? _lastFcmOrderAlertAt;

  /// Records that FCM already alerted the user about an order so the next
  /// fallback poll cycle does not emit a duplicate banner.
  void notifyFcmOrderReceived() {
    _lastFcmOrderAlertAt = DateTime.now();
  }

  /// Starts observing app lifecycle and polling while active.
  void start() {
    if (!_observerAttached) {
      WidgetsBinding.instance.addObserver(this);
      _observerAttached = true;
    }
    _startTimerIfEligible();
  }

  /// Stops polling and resets tracking state (e.g. on logout/suspension).
  void stop() {
    _timer?.cancel();
    _timer = null;
    _isPolling = false;
    _lastUnseenCount = 0;
    _lastFcmOrderAlertAt = null;
  }

  /// Acknowledges unseen order IDs via `POST /api/v1/kitchen/orders/mark-seen`.
  Future<void> markOrdersSeen(List<int> orderIds) async {
    if (orderIds.isEmpty || !Get.isRegistered<OrderRepository>()) return;
    try {
      await Get.find<OrderRepository>().markOrdersSeen(orderIds);
      _lastUnseenCount = 0;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[OrderPolling] markOrdersSeen failed: $e');
      }
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final active = state == AppLifecycleState.resumed;
    if (_isForeground == active) return;
    _isForeground = active;

    if (active) {
      _startTimerIfEligible();
      // Trigger an immediate catch-up poll when returning to foreground.
      unawaited(pollOnce());
    } else {
      _timer?.cancel();
      _timer = null;
    }
  }

  void _startTimerIfEligible() {
    _timer?.cancel();
    _timer = null;
    if (!_isForeground) return;

    _timer = Timer.periodic(_interval, (_) {
      unawaited(pollOnce());
    });
  }

  Future<void> pollOnce() async {
    if (_isPolling || !_isForeground) return;
    if (!Get.isRegistered<AuthSessionService>() ||
        !Get.find<AuthSessionService>().isAuthenticated.value) {
      return;
    }
    if (!Get.isRegistered<OrderRepository>()) return;

    _isPolling = true;
    try {
      final count = await Get.find<OrderRepository>().fetchUnseenOrders();
      final total = count.unseenCount;
      final increased = total > _lastUnseenCount;
      _lastUnseenCount = total;

      if (!increased || total <= 0) return;

      // Refresh order list silently in the background without flashing UI loaders.
      if (Get.isRegistered<OrdersController>()) {
        unawaited(Get.find<OrdersController>().load(silent: true));
      }

      // Skip banner if FCM already alerted for an order very recently.
      final lastFcm = _lastFcmOrderAlertAt;
      if (lastFcm != null &&
          DateTime.now().difference(lastFcm) <
              NotificationChannelConfig.dedupeWindow) {
        return;
      }

      final dedupeKey = 'poll_unseen:$total';
      if (_deduplicator?.isDuplicate(dedupeKey) == true) return;

      final local = _localNotifications;
      if (local != null) {
        await local.show(
          id: 'poll_unseen_orders'.hashCode,
          title: 'New Order Alert',
          body: total == 1
              ? 'You have 1 unseen order waiting.'
              : 'You have $total unseen orders waiting.',
          playSound: true,
          payload: const NotificationPayload(
            type: KitchenNotificationType.general,
            rawType: 'general',
            title: 'New Order Alert',
          ),
        );
      }
    } on ApiException catch (e) {
      if (kDebugMode) {
        debugPrint('[OrderPolling] Poll failed (${e.statusCode}): ${e.message}');
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[OrderPolling] Unexpected poll error: $e');
      }
    } finally {
      _isPolling = false;
    }
  }

  @override
  void onClose() {
    stop();
    if (_observerAttached) {
      WidgetsBinding.instance.removeObserver(this);
      _observerAttached = false;
    }
    super.onClose();
  }
}
