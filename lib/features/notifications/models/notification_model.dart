import 'package:flutter/material.dart';

import 'package:burrfy_kitchen/core/utils/constants/colors.dart';

enum NotificationType {
  newOrder,
  newScheduledOrder,
  orderStatus,
  orderCancelled,
  newTiffin,
  tiffinRenewed,
  tiffinPlanApproved,
  tiffinPlanRejected,
  paymentReceived,
  withdrawDenied,
  subscriptionPaused,
  general,
}

extension NotificationTypeX on NotificationType {
  String get label => switch (this) {
        NotificationType.newOrder => 'New Food Order',
        NotificationType.newScheduledOrder => 'New Scheduled Order',
        NotificationType.orderStatus => 'Order Update',
        NotificationType.orderCancelled => 'Order Cancelled',
        NotificationType.newTiffin => 'New Tiffin Subscription',
        NotificationType.tiffinRenewed => 'Tiffin Subscription Renewed',
        NotificationType.tiffinPlanApproved => 'Tiffin Plan Approved',
        NotificationType.tiffinPlanRejected => 'Tiffin Plan Rejected',
        NotificationType.paymentReceived => 'Withdrawal / Payment',
        NotificationType.withdrawDenied => 'Withdrawal Denied',
        NotificationType.subscriptionPaused => 'Subscription Paused',
        NotificationType.general => 'General Notification',
      };

  IconData get icon => switch (this) {
        NotificationType.newOrder => Icons.shopping_bag_rounded,
        NotificationType.newScheduledOrder => Icons.schedule_rounded,
        NotificationType.orderStatus => Icons.local_shipping_rounded,
        NotificationType.orderCancelled => Icons.cancel_rounded,
        NotificationType.newTiffin => Icons.lunch_dining_rounded,
        NotificationType.tiffinRenewed => Icons.autorenew_rounded,
        NotificationType.tiffinPlanApproved => Icons.verified_rounded,
        NotificationType.tiffinPlanRejected => Icons.pending_actions_rounded,
        NotificationType.paymentReceived => Icons.account_balance_wallet_rounded,
        NotificationType.withdrawDenied => Icons.money_off_rounded,
        NotificationType.subscriptionPaused => Icons.pause_circle_rounded,
        NotificationType.general => Icons.notifications_rounded,
      };

  Color get color => switch (this) {
        NotificationType.newOrder => AppColors.primary,
        NotificationType.newScheduledOrder => AppColors.warning,
        NotificationType.orderStatus => AppColors.info,
        NotificationType.orderCancelled => AppColors.error,
        NotificationType.newTiffin => AppColors.info,
        NotificationType.tiffinRenewed => AppColors.secondary,
        NotificationType.tiffinPlanApproved => AppColors.success,
        NotificationType.tiffinPlanRejected => AppColors.warning,
        NotificationType.paymentReceived => AppColors.success,
        NotificationType.withdrawDenied => AppColors.error,
        NotificationType.subscriptionPaused => AppColors.warning,
        NotificationType.general => AppColors.secondary,
      };

  bool get isOrderRelated => const {
        NotificationType.newOrder,
        NotificationType.newScheduledOrder,
        NotificationType.orderStatus,
        NotificationType.orderCancelled,
      }.contains(this);

  bool get isWithdrawRelated => const {
        NotificationType.paymentReceived,
        NotificationType.withdrawDenied,
      }.contains(this);

  bool get isTiffinPlanRelated => const {
        NotificationType.tiffinPlanApproved,
        NotificationType.tiffinPlanRejected,
      }.contains(this);

  bool get isTiffinSubscriptionRelated => const {
        NotificationType.newTiffin,
        NotificationType.tiffinRenewed,
        NotificationType.subscriptionPaused,
      }.contains(this);
}

/// Model matching `GET /api/v1/kitchen/notifications?limit=25&offset=1`.
class NotificationModel {
  const NotificationModel({
    required this.id,
    required this.type,
    required this.title,
    required this.description,
    required this.createdAt,
    required this.referenceId,
    this.source = '',
    this.rawType = '',
    this.image = '',
    this.orderId = '',
    this.subscriptionId = '',
    this.planId = '',
    this.withdrawId = '',
    this.displayId = '',
    this.isRead = false,
  });

  final String id;
  final String source;
  final String rawType;
  final NotificationType type;
  final String title;
  final String description;
  final String image;
  final DateTime createdAt;
  final String referenceId;
  final String orderId;
  final String subscriptionId;
  final String planId;
  final String withdrawId;
  final String displayId;
  final bool isRead;

  bool get isScheduled => rawType == 'new_scheduled_order';

  /// Human-readable reference chip text (e.g. `Order #100242`).
  String? get badgeLabel {
    if (orderId.isNotEmpty) return 'Order #$orderId';
    if (displayId.isNotEmpty) return 'Tiffin $displayId';
    if (subscriptionId.isNotEmpty) return 'Sub #$subscriptionId';
    if (planId.isNotEmpty) return 'Plan #$planId';
    if (withdrawId.isNotEmpty) return 'Withdraw #$withdrawId';
    if (source.isNotEmpty) {
      return '${source[0].toUpperCase()}${source.substring(1)}';
    }
    return null;
  }

  NotificationModel copyWith({bool? isRead}) => NotificationModel(
        id: id,
        source: source,
        rawType: rawType,
        type: type,
        title: title,
        description: description,
        image: image,
        createdAt: createdAt,
        referenceId: referenceId,
        orderId: orderId,
        subscriptionId: subscriptionId,
        planId: planId,
        withdrawId: withdrawId,
        displayId: displayId,
        isRead: isRead ?? this.isRead,
      );

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    final nestedData = json['data'] is Map
        ? Map<String, dynamic>.from(json['data'] as Map)
        : const <String, dynamic>{};

    final source = (json['source'] ?? '').toString().trim().toLowerCase();
    final rawType = (nestedData['type'] ??
            json['type'] ??
            json['notification_type'] ??
            source)
        .toString()
        .trim()
        .toLowerCase();
    final type = _parseType(rawType, source: source);

    final title = _firstNonEmpty([
      json['title'],
      nestedData['title'],
      type.label,
    ]);
    final description = _firstNonEmpty([
      json['description'],
      nestedData['description'],
      nestedData['body'],
      json['message'],
    ]);
    final image = _firstNonEmpty([
      json['image'],
      nestedData['image'],
    ]);

    final orderId = _idString(nestedData['order_id'] ?? json['order_id']);
    final subscriptionId = _idString(
      nestedData['subscription_id'] ?? json['subscription_id'],
    );
    final planId = _idString(nestedData['plan_id'] ?? json['plan_id']);
    final withdrawId =
        _idString(nestedData['withdraw_id'] ?? json['withdraw_id']);
    final displayId = _idString(
      nestedData['display_id'] ?? json['display_id'],
    );

    final referenceId = _firstNonEmpty([
      orderId,
      subscriptionId,
      planId,
      withdrawId,
      json['reference_id'],
      json['id'],
    ]);

    final rawDate = json['created_at']?.toString().trim();
    final parsedDate = _parseDate(rawDate);

    return NotificationModel(
      id: (json['id'] ?? '').toString(),
      source: source,
      rawType: rawType,
      type: type,
      title: title,
      description: description,
      image: image,
      createdAt: parsedDate ?? DateTime.now(),
      referenceId: referenceId,
      orderId: orderId,
      subscriptionId: subscriptionId,
      planId: planId,
      withdrawId: withdrawId,
      displayId: displayId,
      isRead: json['is_read'] == true ||
          json['is_read'] == 1 ||
          json['is_read']?.toString() == '1' ||
          json['read_at'] != null,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'source': source,
        'type': rawType.isNotEmpty ? rawType : type.name,
        'title': title,
        'description': description,
        'image': image,
        'order_id': orderId,
        'subscription_id': subscriptionId,
        'plan_id': planId,
        'withdraw_id': withdrawId,
        'display_id': displayId,
        'created_at': createdAt.toIso8601String(),
        'reference_id': referenceId,
        'is_read': isRead,
      };

  static NotificationType _parseType(String raw, {required String source}) {
    if (raw == 'new_scheduled_order') return NotificationType.newScheduledOrder;
    if (raw == 'order_status') return NotificationType.orderStatus;
    if (raw == 'order_canceled' || raw.contains('cancel')) {
      return NotificationType.orderCancelled;
    }
    if (raw == 'new_order') return NotificationType.newOrder;
    if (raw == 'withdraw_denied') return NotificationType.withdrawDenied;
    if (raw == 'withdraw_approved' ||
        raw.contains('payment') ||
        raw.contains('withdraw')) {
      return NotificationType.paymentReceived;
    }
    if (raw == 'tiffin_plan_approved') {
      return NotificationType.tiffinPlanApproved;
    }
    if (raw == 'tiffin_plan_rejected') {
      return NotificationType.tiffinPlanRejected;
    }
    if (raw.contains('tiffin') && raw.contains('renew')) {
      return NotificationType.tiffinRenewed;
    }
    if (raw == 'new_tiffin_subscription' || raw.contains('tiffin')) {
      return NotificationType.newTiffin;
    }
    if (raw.contains('pause')) return NotificationType.subscriptionPaused;
    if (raw == 'general') return NotificationType.general;

    if (source == 'order') return NotificationType.newOrder;
    if (source == 'wallet' || source == 'withdraw') {
      return NotificationType.paymentReceived;
    }
    if (source == 'tiffin') return NotificationType.newTiffin;

    return NotificationType.general;
  }

  static String _firstNonEmpty(List<dynamic> candidates) {
    for (final c in candidates) {
      final str = c?.toString().trim() ?? '';
      if (str.isNotEmpty) return str;
    }
    return '';
  }

  static String _idString(dynamic value) {
    if (value == null) return '';
    final str = value.toString().trim();
    if (str.isEmpty || str == '0' || str.toLowerCase() == 'null') return '';
    return str;
  }

  static DateTime? _parseDate(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    final direct = DateTime.tryParse(raw);
    if (direct != null) return direct;
    // Handle SQL timestamp format: "2026-12-29 10:57:53"
    if (raw.contains(' ')) {
      return DateTime.tryParse(raw.replaceFirst(' ', 'T'));
    }
    return null;
  }
}
