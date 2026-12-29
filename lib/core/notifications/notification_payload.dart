import 'dart:convert';

/// Canonical Kitchen push notification event types from the backend contract.
enum KitchenNotificationType {
  newOrder('new_order'),
  newScheduledOrder('new_scheduled_order'),
  orderStatus('order_status'),
  orderCanceled('order_canceled'),
  withdrawApproved('withdraw_approved'),
  withdrawDenied('withdraw_denied'),
  tiffinPlanApproved('tiffin_plan_approved'),
  tiffinPlanRejected('tiffin_plan_rejected'),
  newTiffinSubscription('new_tiffin_subscription'),
  block('block'),
  kitchenReactivated('kitchen_reactivated'),
  general('general'),
  kitchenTest('kitchen_test'),
  unknown('unknown');

  const KitchenNotificationType(this.rawValue);

  final String rawValue;

  static KitchenNotificationType fromRaw(String? raw) {
    final normalized = (raw ?? '').trim().toLowerCase();
    for (final value in KitchenNotificationType.values) {
      if (value != KitchenNotificationType.unknown &&
          value.rawValue == normalized) {
        return value;
      }
    }
    if (normalized == 'order_cancelled') {
      return KitchenNotificationType.orderCanceled;
    }
    if (normalized == 'tiffin_subscription_renewed' ||
        normalized == 'tiffin_renewed' ||
        normalized == 'subscription_paused' ||
        normalized == 'tiffin_subscription') {
      return KitchenNotificationType.newTiffinSubscription;
    }
    return KitchenNotificationType.unknown;
  }

  bool get isUrgentOrderAlert =>
      this == KitchenNotificationType.newOrder ||
      this == KitchenNotificationType.newScheduledOrder;

  bool get isOrderEvent =>
      this == KitchenNotificationType.newOrder ||
      this == KitchenNotificationType.newScheduledOrder ||
      this == KitchenNotificationType.orderStatus ||
      this == KitchenNotificationType.orderCanceled;

  bool get isWithdrawEvent =>
      this == KitchenNotificationType.withdrawApproved ||
      this == KitchenNotificationType.withdrawDenied;

  bool get isTiffinPlanEvent =>
      this == KitchenNotificationType.tiffinPlanApproved ||
      this == KitchenNotificationType.tiffinPlanRejected;

  bool get isTiffinSubscriptionEvent =>
      this == KitchenNotificationType.newTiffinSubscription;
}

/// Strictly string-parsed representation of an FCM `data` payload.
///
/// FCM HTTP v1 delivers every `data` value as a string, so missing/empty
/// values are guarded defensively before numeric parsing.
class NotificationPayload {
  const NotificationPayload({
    required this.type,
    required this.rawType,
    this.title = '',
    this.body = '',
    this.image = '',
    this.orderId = '',
    this.isRead = '0',
    this.restaurantId = '',
    this.status = '',
    this.scheduled = '',
    this.scheduleAt = '',
    this.subscriptionId = '',
    this.displayId = '',
    this.planId = '',
    this.withdrawId = '',
    this.messageId = '',
    this.rawData = const <String, String>{},
  });

  final KitchenNotificationType type;
  final String rawType;
  final String title;
  final String body;
  final String image;
  final String orderId;
  final String isRead;
  final String restaurantId;
  final String status;
  final String scheduled;
  final String scheduleAt;
  final String subscriptionId;
  final String displayId;
  final String planId;
  final String withdrawId;
  final String messageId;
  final Map<String, String> rawData;

  int? get orderIdInt => _toIntOrNull(orderId);
  int? get restaurantIdInt => _toIntOrNull(restaurantId);
  int? get subscriptionIdInt => _toIntOrNull(subscriptionId);
  int? get planIdInt => _toIntOrNull(planId);
  int? get withdrawIdInt => _toIntOrNull(withdrawId);

  bool get isScheduled =>
      type == KitchenNotificationType.newScheduledOrder ||
      scheduled == '1' ||
      scheduled.toLowerCase() == 'true';

  /// Identifier used for deduplicating alerts within the short cache window.
  String get dedupeKey {
    final typeKey = rawType.isNotEmpty ? rawType : type.rawValue;
    if (orderId.isNotEmpty) {
      return '$typeKey:order:$orderId';
    }
    if (subscriptionId.isNotEmpty) {
      return '$typeKey:sub:$subscriptionId';
    }
    if (planId.isNotEmpty) {
      return '$typeKey:plan:$planId';
    }
    if (withdrawId.isNotEmpty) {
      return '$typeKey:withdraw:$withdrawId';
    }
    if (messageId.isNotEmpty) {
      return '$typeKey:msg:$messageId';
    }
    return '$typeKey:${title.hashCode}:${body.hashCode}';
  }

  /// Key used to prevent duplicate navigation for the same notification tap.
  String get navigationKey {
    final base = dedupeKey;
    if (messageId.isNotEmpty) return '$base:$messageId';
    return base;
  }

  factory NotificationPayload.fromMap(
    Map<dynamic, dynamic> input, {
    String? fallbackTitle,
    String? fallbackBody,
    String? fallbackImage,
    String? messageId,
  }) {
    final data = <String, String>{};
    input.forEach((key, value) {
      final k = key?.toString() ?? '';
      if (k.isEmpty) return;
      data[k] = value?.toString().trim() ?? '';
    });

    final rawType = data['type'] ?? '';
    final title = (data['title']?.isNotEmpty == true)
        ? data['title']!
        : (fallbackTitle?.trim() ?? '');
    final body = (data['body']?.isNotEmpty == true)
        ? data['body']!
        : (fallbackBody?.trim() ?? '');
    final image = (data['image']?.isNotEmpty == true)
        ? data['image']!
        : (fallbackImage?.trim() ?? '');

    return NotificationPayload(
      type: KitchenNotificationType.fromRaw(rawType),
      rawType: rawType,
      title: title,
      body: body,
      image: image,
      orderId: _cleanId(data['order_id']),
      isRead: data['is_read']?.isNotEmpty == true ? data['is_read']! : '0',
      restaurantId: _cleanId(data['restaurant_id']),
      status: data['status'] ?? '',
      scheduled: data['scheduled'] ?? '',
      scheduleAt: data['schedule_at'] ?? '',
      subscriptionId: _cleanId(data['subscription_id']),
      displayId: data['display_id'] ?? '',
      planId: _cleanId(data['plan_id']),
      withdrawId: _cleanId(data['withdraw_id']),
      messageId: messageId?.trim() ?? data['message_id'] ?? '',
      rawData: data,
    );
  }

  Map<String, String> toSerializableMap() {
    return <String, String>{
      ...rawData,
      'type': rawType.isNotEmpty ? rawType : type.rawValue,
      'title': title,
      'body': body,
      'image': image,
      'order_id': orderId,
      'is_read': isRead,
      if (restaurantId.isNotEmpty) 'restaurant_id': restaurantId,
      if (status.isNotEmpty) 'status': status,
      if (scheduled.isNotEmpty) 'scheduled': scheduled,
      if (scheduleAt.isNotEmpty) 'schedule_at': scheduleAt,
      if (subscriptionId.isNotEmpty) 'subscription_id': subscriptionId,
      if (displayId.isNotEmpty) 'display_id': displayId,
      if (planId.isNotEmpty) 'plan_id': planId,
      if (withdrawId.isNotEmpty) 'withdraw_id': withdrawId,
      if (messageId.isNotEmpty) 'message_id': messageId,
    };
  }

  String toJsonString() => jsonEncode(toSerializableMap());

  static NotificationPayload? tryFromJsonString(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map) {
        return NotificationPayload.fromMap(decoded);
      }
    } catch (_) {
      // Ignore malformed payload strings safely.
    }
    return null;
  }

  static String _cleanId(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty ||
        trimmed == '0' ||
        trimmed.toLowerCase() == 'null') {
      return '';
    }
    return trimmed;
  }

  static int? _toIntOrNull(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return null;
    return int.tryParse(trimmed);
  }
}
