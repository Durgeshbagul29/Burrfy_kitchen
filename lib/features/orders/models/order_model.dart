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

class OrderAddon {
  const OrderAddon(this.name, this.price);
  final String name;
  final double price;
}

class OrderItem {
  const OrderItem({
    required this.name,
    required this.quantity,
    required this.unitPrice,
    this.variation,
    this.addons = const [],
  });

  final String name;
  final int quantity;
  final double unitPrice;
  final String? variation;
  final List<OrderAddon> addons;

  double get addonsTotal => addons.fold(0, (s, a) => s + a.price);
  double get total => (unitPrice + addonsTotal) * quantity;
}

class OrderTimelineEntry {
  const OrderTimelineEntry(this.title, this.time);
  final String title;
  final DateTime time;
}

class OrderModel {
  const OrderModel({
    required this.id,
    required this.customerName,
    required this.customerPhone,
    required this.placedAt,
    required this.items,
    required this.type,
    required this.status,
    required this.paymentStatus,
    required this.paymentMethod,
    required this.timeline,
    this.deliveryAddress,
    this.instructions,
    this.deliveryCharge = 0,
    this.prepMinutes,
    this.rejectionReason,
  });

  final String id;
  final String customerName;
  final String customerPhone;
  final String? deliveryAddress;
  final DateTime placedAt;
  final List<OrderItem> items;
  final OrderType type;
  final OrderStatus status;
  final PaymentStatus paymentStatus;
  final String paymentMethod;
  final String? instructions;
  final double deliveryCharge;
  final int? prepMinutes;
  final String? rejectionReason;
  final List<OrderTimelineEntry> timeline;

  static const Map<OrderStatus, List<OrderStatus>> _transitions = {
    OrderStatus.newOrder: [OrderStatus.accepted, OrderStatus.cancelled],
    OrderStatus.accepted: [OrderStatus.preparing, OrderStatus.cancelled],
    OrderStatus.preparing: [OrderStatus.ready],
    OrderStatus.ready: [OrderStatus.completed],
    OrderStatus.completed: [],
    OrderStatus.cancelled: [],
  };

  bool canMoveTo(OrderStatus next) => _transitions[status]!.contains(next);

  double get subtotal => items.fold(0, (s, i) => s + i.total);
  double get tax => double.parse((subtotal * 0.05).toStringAsFixed(2));
  double get total => subtotal + tax + deliveryCharge;
  int get itemCount => items.fold(0, (s, i) => s + i.quantity);
  bool get hasInstructions => (instructions ?? '').trim().isNotEmpty;

  OrderModel copyWith({
    OrderStatus? status,
    PaymentStatus? paymentStatus,
    int? prepMinutes,
    String? rejectionReason,
    List<OrderTimelineEntry>? timeline,
  }) =>
      OrderModel(
        id: id,
        customerName: customerName,
        customerPhone: customerPhone,
        deliveryAddress: deliveryAddress,
        placedAt: placedAt,
        items: items,
        type: type,
        status: status ?? this.status,
        paymentStatus: paymentStatus ?? this.paymentStatus,
        paymentMethod: paymentMethod,
        instructions: instructions,
        deliveryCharge: deliveryCharge,
        prepMinutes: prepMinutes ?? this.prepMinutes,
        rejectionReason: rejectionReason ?? this.rejectionReason,
        timeline: timeline ?? this.timeline,
      );
}
