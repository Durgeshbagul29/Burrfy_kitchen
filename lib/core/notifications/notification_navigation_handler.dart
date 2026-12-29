import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../features/dashboard/controllers/dashboard_controller.dart';
import '../../features/notifications/controllers/notifications_controller.dart';
import '../../features/orders/controllers/orders_controller.dart';
import '../../features/tiffin/controllers/tiffin_controller.dart';
import '../routes/app_routes.dart';
import '../services/auth_session_service.dart';
import '../widgets/app_snackbar.dart';
import 'notification_deduplicator.dart';
import 'notification_payload.dart';

/// Centralized handler for notification data refreshes, account suspension
/// (`block`), and deep-link navigation (including cold starts and deferred
/// post-login navigation).
class NotificationNavigationHandler {
  NotificationNavigationHandler({
    NotificationDeduplicator? navDeduplicator,
  }) : _navDeduplicator = navDeduplicator ??
            NotificationDeduplicator(window: const Duration(seconds: 5));

  final NotificationDeduplicator _navDeduplicator;

  NotificationPayload? _pendingPayload;
  bool _isNavigating = false;

  bool get hasPendingNavigation => _pendingPayload != null;

  void clearPendingNavigation() {
    _pendingPayload = null;
  }

  /// Refreshes relevant feature controllers silently in the background when a
  /// notification arrives in the foreground (never treats the push payload as
  /// the source of truth, and never replaces visible UI with a full loader).
  void refreshControllersForPayload(NotificationPayload payload) {
    if (!_isAuthenticated) return;

    if (payload.type.isOrderEvent) {
      if (Get.isRegistered<OrdersController>()) {
        final orders = Get.find<OrdersController>();
        orders.load(silent: true);
        if (payload.orderId.isNotEmpty &&
            orders.selectedOrder.value?.id == payload.orderId) {
          orders.loadOrderDetails(payload.orderId, silent: true);
        }
      }
      if (Get.isRegistered<NotificationsController>()) {
        Get.find<NotificationsController>().load(silent: true);
      }
      return;
    }

    if (payload.type.isWithdrawEvent) {
      if (Get.isRegistered<DashboardController>()) {
        Get.find<DashboardController>()
            .refreshWalletAndWithdrawals(silent: true);
      }
      if (Get.isRegistered<NotificationsController>()) {
        Get.find<NotificationsController>().load(silent: true);
      }
      return;
    }

    if (payload.type.isTiffinPlanEvent) {
      if (Get.isRegistered<TiffinController>()) {
        Get.find<TiffinController>().loadPlans(silent: true);
      }
      if (Get.isRegistered<NotificationsController>()) {
        Get.find<NotificationsController>().load(silent: true);
      }
      return;
    }

    if (payload.type.isTiffinSubscriptionEvent) {
      if (Get.isRegistered<TiffinController>()) {
        final tiffin = Get.find<TiffinController>();
        tiffin.load(silent: true);
        if (payload.subscriptionId.isNotEmpty &&
            tiffin.selectedSubscription.value?.id == payload.subscriptionId) {
          tiffin.loadSubscriptionDetails(payload.subscriptionId, silent: true);
        }
      }
      if (Get.isRegistered<NotificationsController>()) {
        Get.find<NotificationsController>().load(silent: true);
      }
      return;
    }

    if (payload.type == KitchenNotificationType.general ||
        payload.type == KitchenNotificationType.unknown) {
      if (Get.isRegistered<NotificationsController>()) {
        Get.find<NotificationsController>().load(silent: true);
      }
    }
  }

  /// Handles `block` event immediately: clears pending navigation, ends
  /// session, unsubscribes topics, shows suspension notice, goes to Login.
  Future<void> handleBlockedEvent(NotificationPayload payload) async {
    clearPendingNavigation();
    if (Get.isRegistered<AuthSessionService>()) {
      await Get.find<AuthSessionService>().forceLogout(
        reason: SessionEndReason.suspended,
        customMessage: payload.body.isNotEmpty
            ? payload.body
            : 'Sorry! Your account has been suspended.',
      );
    } else if (Get.key.currentState != null &&
        Get.currentRoute != Routes.login) {
      Get.offAllNamed(Routes.login);
    }
  }

  /// Handles `kitchen_reactivated` notice.
  void handleReactivatedEvent(NotificationPayload payload) {
    final title =
        payload.title.isNotEmpty ? payload.title : 'Kitchen Reactivated';
    final body = payload.body.isNotEmpty
        ? payload.body
        : 'Your kitchen account has been reactivated. You can now log in and accept orders.';

    if (Get.key.currentState != null) {
      AppSnackbar.success(title, body);
      if (!_isAuthenticated && Get.currentRoute != Routes.login) {
        Get.offAllNamed(Routes.login);
      }
    }
  }

  /// Routes a tapped notification (foreground local banner, background tap,
  /// or terminated cold-start tap).
  Future<void> handleTap(
    NotificationPayload payload, {
    bool allowDuplicate = false,
  }) async {
    // `block` always takes precedence and lands on Login.
    if (payload.type == KitchenNotificationType.block) {
      await handleBlockedEvent(payload);
      return;
    }

    if (payload.type == KitchenNotificationType.kitchenReactivated) {
      handleReactivatedEvent(payload);
      return;
    }

    if (payload.type == KitchenNotificationType.kitchenTest) {
      final title =
          payload.title.isNotEmpty ? payload.title : 'Kitchen test push';
      final body = payload.body.isNotEmpty
          ? payload.body
          : 'Test push notification received.';
      if (Get.key.currentState != null) {
        AppSnackbar.info(title, body);
      }
      return;
    }

    if (!allowDuplicate &&
        _navDeduplicator.isDuplicate(payload.navigationKey)) {
      return;
    }

    // If navigator is not ready yet (cold start), save and retry next frame.
    if (Get.key.currentState == null) {
      _pendingPayload = payload;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        consumePendingNavigation();
      });
      return;
    }

    // If logged out, save route and navigate after successful login.
    if (!_isAuthenticated) {
      _pendingPayload = payload;
      if (Get.currentRoute != Routes.login) {
        Get.offAllNamed(Routes.login);
      }
      return;
    }

    await _navigate(payload);
  }

  /// Navigates to any stored pending notification route once the user is
  /// authenticated and the navigator is ready.
  Future<void> consumePendingNavigation() async {
    final pending = _pendingPayload;
    if (pending == null) return;
    if (Get.key.currentState == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        consumePendingNavigation();
      });
      return;
    }
    if (!_isAuthenticated) return;

    _pendingPayload = null;
    await _navigate(pending);
  }

  Future<void> _navigate(NotificationPayload payload) async {
    if (_isNavigating) return;
    _isNavigating = true;

    try {
      switch (payload.type) {
        case KitchenNotificationType.newOrder:
        case KitchenNotificationType.newScheduledOrder:
        case KitchenNotificationType.orderStatus:
        case KitchenNotificationType.orderCanceled:
          if (payload.orderId.isNotEmpty) {
            _openOrderDetails(payload);
          } else {
            _openNotifications();
          }
        case KitchenNotificationType.withdrawApproved:
        case KitchenNotificationType.withdrawDenied:
          _openWithdraw();
        case KitchenNotificationType.tiffinPlanApproved:
        case KitchenNotificationType.tiffinPlanRejected:
          _openTiffinPlans(payload);
        case KitchenNotificationType.newTiffinSubscription:
          if (payload.subscriptionId.isNotEmpty) {
            _openSubscriptionDetails(payload);
          } else {
            _openNotifications();
          }
        case KitchenNotificationType.general:
        case KitchenNotificationType.unknown:
          // Fallback to ID-based deep linking if the backend sends a generic
          // or unrecognized notification type alongside a target ID.
          if (payload.orderId.isNotEmpty) {
            _openOrderDetails(payload);
          } else if (payload.subscriptionId.isNotEmpty) {
            _openSubscriptionDetails(payload);
          } else if (payload.planId.isNotEmpty) {
            _openTiffinPlans(payload);
          } else if (payload.withdrawId.isNotEmpty) {
            _openWithdraw();
          } else {
            _openNotifications();
          }
        case KitchenNotificationType.block:
          await handleBlockedEvent(payload);
        case KitchenNotificationType.kitchenReactivated:
          handleReactivatedEvent(payload);
        case KitchenNotificationType.kitchenTest:
          break;
      }
    } finally {
      _isNavigating = false;
    }
  }

  void _openOrderDetails(NotificationPayload payload) {
    if (Get.isRegistered<OrdersController>()) {
      Get.find<OrdersController>().load(silent: true);
    }
    Get.toNamed(
      Routes.orderDetails,
      preventDuplicates: false,
      arguments: <String, dynamic>{
        'order_id': payload.orderId,
        if (payload.isScheduled) 'scheduled': true,
        if (payload.scheduleAt.isNotEmpty) 'schedule_at': payload.scheduleAt,
      },
    );
  }

  void _openSubscriptionDetails(NotificationPayload payload) {
    if (Get.isRegistered<TiffinController>()) {
      Get.find<TiffinController>().load(silent: true);
    }
    Get.toNamed(
      Routes.subscriptionDetails,
      preventDuplicates: false,
      arguments: payload.subscriptionId,
    );
  }

  void _openTiffinPlans(NotificationPayload payload) {
    if (Get.isRegistered<TiffinController>()) {
      Get.find<TiffinController>().loadPlans(silent: true);
    }
    Get.toNamed(
      Routes.tiffinPlans,
      preventDuplicates: false,
      arguments: payload.planId.isNotEmpty
          ? <String, dynamic>{'plan_id': payload.planId}
          : null,
    );
  }

  void _openWithdraw() {
    if (Get.isRegistered<DashboardController>()) {
      Get.find<DashboardController>().refreshWalletAndWithdrawals(silent: true);
    }
    Get.toNamed(
      Routes.withdraw,
      preventDuplicates: false,
    );
  }

  void _openNotifications() {
    if (Get.isRegistered<NotificationsController>()) {
      Get.find<NotificationsController>().load(silent: true);
    }
    Get.toNamed(Routes.notifications);
  }

  bool get _isAuthenticated =>
      Get.isRegistered<AuthSessionService>() &&
      Get.find<AuthSessionService>().isAuthenticated.value;
}
