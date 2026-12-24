import 'package:flutter/material.dart';

import 'package:burrfy_kitchen/core/utils/constants/colors.dart';

enum OrderStatus { newOrder, accepted, preparing, ready, completed, cancelled }

extension OrderStatusX on OrderStatus {
  String get label => switch (this) {
        OrderStatus.newOrder => 'New',
        OrderStatus.accepted => 'Accepted',
        OrderStatus.preparing => 'Preparing',
        OrderStatus.ready => 'Ready',
        OrderStatus.completed => 'Completed',
        OrderStatus.cancelled => 'Cancelled',
      };

  Color get color => switch (this) {
        OrderStatus.newOrder => AppColors.primary,
        OrderStatus.accepted => AppColors.info,
        OrderStatus.preparing => AppColors.warning,
        OrderStatus.ready => AppColors.success,
        OrderStatus.completed => AppColors.secondary,
        OrderStatus.cancelled => AppColors.error,
      };

  IconData get icon => switch (this) {
        OrderStatus.newOrder => Icons.notifications_active_rounded,
        OrderStatus.accepted => Icons.thumb_up_alt_rounded,
        OrderStatus.preparing => Icons.soup_kitchen_rounded,
        OrderStatus.ready => Icons.takeout_dining_rounded,
        OrderStatus.completed => Icons.check_circle_rounded,
        OrderStatus.cancelled => Icons.cancel_rounded,
      };

  bool get hasNextAction =>
      this != OrderStatus.completed && this != OrderStatus.cancelled;
}

enum OrderType { delivery, pickup }

extension OrderTypeX on OrderType {
  String get label => this == OrderType.delivery ? 'Delivery' : 'Pickup';
  IconData get icon => this == OrderType.delivery
      ? Icons.delivery_dining_rounded
      : Icons.storefront_rounded;
}

enum PaymentStatus { paid, pending, cod }

extension PaymentStatusX on PaymentStatus {
  String get label => switch (this) {
        PaymentStatus.paid => 'Paid',
        PaymentStatus.pending => 'Payment Pending',
        PaymentStatus.cod => 'Cash on Delivery',
      };

  Color get color => switch (this) {
        PaymentStatus.paid => AppColors.success,
        PaymentStatus.pending => AppColors.warning,
        PaymentStatus.cod => AppColors.info,
      };
}
