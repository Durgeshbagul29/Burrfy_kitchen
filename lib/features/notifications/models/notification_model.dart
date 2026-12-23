import 'package:flutter/material.dart';

import 'package:burrfy_kitchen/core/utils/constants/colors.dart';

enum NotificationType {
  newOrder,
  orderCancelled,
  newTiffin,
  tiffinRenewed,
  paymentReceived,
  subscriptionPaused,
}

extension NotificationTypeX on NotificationType {
  String get label => switch (this) {
        NotificationType.newOrder => 'New Food Order',
        NotificationType.orderCancelled => 'Order Cancelled',
        NotificationType.newTiffin => 'New Tiffin Subscription',
        NotificationType.tiffinRenewed => 'Tiffin Subscription Renewed',
        NotificationType.paymentReceived => 'Payment Received',
        NotificationType.subscriptionPaused => 'Subscription Paused',
      };

  IconData get icon => switch (this) {
        NotificationType.newOrder => Icons.shopping_bag_rounded,
        NotificationType.orderCancelled => Icons.cancel_rounded,
        NotificationType.newTiffin => Icons.lunch_dining_rounded,
        NotificationType.tiffinRenewed => Icons.autorenew_rounded,
        NotificationType.paymentReceived => Icons.account_balance_wallet_rounded,
        NotificationType.subscriptionPaused => Icons.pause_circle_rounded,
      };

  Color get color => switch (this) {
        NotificationType.newOrder => AppColors.primary,
        NotificationType.orderCancelled => AppColors.error,
        NotificationType.newTiffin => AppColors.info,
        NotificationType.tiffinRenewed => AppColors.secondary,
        NotificationType.paymentReceived => AppColors.success,
        NotificationType.subscriptionPaused => AppColors.warning,
      };

  bool get isOrderRelated => const {
        NotificationType.newOrder,
        NotificationType.orderCancelled,
        NotificationType.paymentReceived,
      }.contains(this);
}

class NotificationModel {
  const NotificationModel({
    required this.id,
    required this.type,
    required this.title,
    required this.description,
    required this.createdAt,
    required this.referenceId,
    this.isRead = false,
  });

  final String id;
  final NotificationType type;
  final String title;
  final String description;
  final DateTime createdAt;
  final String referenceId;
  final bool isRead;

  NotificationModel copyWith({bool? isRead}) => NotificationModel(
        id: id,
        type: type,
        title: title,
        description: description,
        createdAt: createdAt,
        referenceId: referenceId,
        isRead: isRead ?? this.isRead,
      );

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    final rawType = (json['type'] ?? json['notification_type'] ?? '').toString().toLowerCase();
    final type = _parseType(rawType);
    final rawDate = json['created_at']?.toString();
    final parsedDate = rawDate != null ? DateTime.tryParse(rawDate) : null;

    return NotificationModel(
      id: (json['id'] ?? '').toString(),
      type: type,
      title: (json['title'] ?? type.label).toString(),
      description: (json['description'] ?? json['message'] ?? '').toString(),
      createdAt: parsedDate ?? DateTime.now(),
      referenceId: (json['order_id'] ??
              json['subscription_id'] ??
              json['reference_id'] ??
              json['id'] ??
              '')
          .toString(),
      isRead: json['is_read'] == true ||
          json['is_read'] == 1 ||
          json['read_at'] != null,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'type': type.name,
        'title': title,
        'description': description,
        'created_at': createdAt.toIso8601String(),
        'reference_id': referenceId,
        'is_read': isRead,
      };

  static NotificationType _parseType(String raw) {
    if (raw.contains('cancel')) return NotificationType.orderCancelled;
    if (raw.contains('tiffin') && raw.contains('renew')) {
      return NotificationType.tiffinRenewed;
    }
    if (raw.contains('tiffin')) return NotificationType.newTiffin;
    if (raw.contains('pause')) return NotificationType.subscriptionPaused;
    if (raw.contains('payment') || raw.contains('withdraw')) {
      return NotificationType.paymentReceived;
    }
    return NotificationType.newOrder;
  }
}
