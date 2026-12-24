import 'order_enums.dart';
import 'order_item.dart';
import 'order_timeline_entry.dart';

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
    this.customerEmail,
    this.deliveryAddress,
    this.instructions,
    this.deliveryCharge = 0,
    this.orderAmount,
    this.taxAmount = 0,
    this.couponDiscountAmount = 0,
    this.restaurantDiscountAmount = 0,
    this.detailsCount = 0,
    this.prepMinutes,
    this.rejectionReason,
    this.transactionReference,
    this.otp,
    this.isScheduled = false,
    this.scheduleAt,
  });

  final String id;
  final String customerName;
  final String customerPhone;
  final String? customerEmail;
  final String? deliveryAddress;
  final DateTime placedAt;
  final List<OrderItem> items;
  final OrderType type;
  final OrderStatus status;
  final PaymentStatus paymentStatus;
  final String paymentMethod;
  final String? instructions;
  final double deliveryCharge;
  final double? orderAmount;
  final double taxAmount;
  final double couponDiscountAmount;
  final double restaurantDiscountAmount;
  final int detailsCount;
  final int? prepMinutes;
  final String? rejectionReason;
  final String? transactionReference;
  final String? otp;
  final bool isScheduled;
  final DateTime? scheduleAt;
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

  double get subtotal {
    if (items.isNotEmpty) {
      return items.fold(0, (s, i) => s + i.total);
    }
    if (orderAmount != null) {
      final derived = orderAmount! -
          taxAmount -
          deliveryCharge +
          couponDiscountAmount +
          restaurantDiscountAmount;
      return derived < 0 ? orderAmount! : derived;
    }
    return 0;
  }

  double get tax => taxAmount;

  double get total {
    if (orderAmount != null && orderAmount! > 0) return orderAmount!;
    return subtotal +
        tax +
        deliveryCharge -
        couponDiscountAmount -
        restaurantDiscountAmount;
  }

  int get itemCount {
    if (items.isNotEmpty) {
      return items.fold(0, (s, i) => s + i.quantity);
    }
    return detailsCount;
  }

  bool get hasInstructions => (instructions ?? '').trim().isNotEmpty;

  String get formattedPaymentMethod {
    switch (paymentMethod.toLowerCase()) {
      case 'razor_pay':
      case 'razorpay':
        return 'Razorpay';
      case 'cash_on_delivery':
      case 'cod':
        return 'Cash on Delivery';
      case 'wallet':
        return 'Wallet';
      case 'digital_payment':
        return 'Digital Payment';
      default:
        final words = paymentMethod
            .replaceAll('_', ' ')
            .trim()
            .split(RegExp(r'\s+'))
            .where((w) => w.isNotEmpty);
        return words
            .map((w) => '${w[0].toUpperCase()}${w.substring(1)}')
            .join(' ');
    }
  }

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
        customerEmail: customerEmail,
        deliveryAddress: deliveryAddress,
        placedAt: placedAt,
        items: items,
        type: type,
        status: status ?? this.status,
        paymentStatus: paymentStatus ?? this.paymentStatus,
        paymentMethod: paymentMethod,
        instructions: instructions,
        deliveryCharge: deliveryCharge,
        orderAmount: orderAmount,
        taxAmount: taxAmount,
        couponDiscountAmount: couponDiscountAmount,
        restaurantDiscountAmount: restaurantDiscountAmount,
        detailsCount: detailsCount,
        prepMinutes: prepMinutes ?? this.prepMinutes,
        rejectionReason: rejectionReason ?? this.rejectionReason,
        transactionReference: transactionReference,
        otp: otp,
        isScheduled: isScheduled,
        scheduleAt: scheduleAt,
        timeline: timeline ?? this.timeline,
      );

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    final customer = json['customer'] is Map
        ? Map<String, dynamic>.from(json['customer'] as Map)
        : null;
    final deliveryAddr = json['delivery_address'] is Map
        ? Map<String, dynamic>.from(json['delivery_address'] as Map)
        : null;

    final rawItems = json['details'] ?? json['items'] ?? json['order_details'];
    final items = rawItems is List
        ? rawItems
            .whereType<Map>()
            .map((e) => OrderItem.fromJson(Map<String, dynamic>.from(e)))
            .toList()
        : <OrderItem>[];

    final placedAt = _parseDate(json['created_at'] ?? json['placed_at']) ??
        DateTime.now();

    final status = _parseOrderStatus(
      (json['order_status'] ?? json['status'] ?? '').toString(),
    );

    final rawType = (json['order_type'] ?? json['type'] ?? 'delivery')
        .toString()
        .toLowerCase();
    final type = rawType.contains('take') || rawType.contains('pickup')
        ? OrderType.pickup
        : OrderType.delivery;

    final rawPaymentStatus =
        (json['payment_status'] ?? 'unpaid').toString().toLowerCase();
    final paymentMethod =
        (json['payment_method'] ?? 'cash_on_delivery').toString();
    final paymentStatus = rawPaymentStatus == 'paid'
        ? PaymentStatus.paid
        : paymentMethod.toLowerCase().contains('cash')
            ? PaymentStatus.cod
            : PaymentStatus.pending;

    final customerName = customer != null
        ? '${customer['f_name'] ?? ''} ${customer['l_name'] ?? ''}'.trim()
        : (json['customer_name'] ??
                deliveryAddr?['contact_person_name'] ??
                'Customer')
            .toString();

    final customerPhone = customer?['phone']?.toString() ??
        deliveryAddr?['contact_person_number']?.toString() ??
        json['customer_phone']?.toString() ??
        '';

    final timeline = _buildTimeline(json, placedAt);

    final rawOtp = json['otp']?.toString().trim();
    final rawTxRef = json['transaction_reference']?.toString().trim();
    final rawScheduled = json['scheduled'];
    final isScheduled =
        rawScheduled == 1 || rawScheduled == true || rawScheduled == '1';

    return OrderModel(
      id: (json['id'] ?? '').toString(),
      customerName: customerName.isEmpty ? 'Customer' : customerName,
      customerPhone: customerPhone,
      customerEmail: customer?['email']?.toString(),
      deliveryAddress: deliveryAddr?['address']?.toString() ??
          json['delivery_address_text']?.toString(),
      placedAt: placedAt,
      items: items,
      type: type,
      status: status,
      paymentStatus: paymentStatus,
      paymentMethod: paymentMethod,
      instructions: (json['order_note'] ?? json['instructions'])?.toString(),
      deliveryCharge: _asDouble(json['delivery_charge']) ?? 0,
      orderAmount: _asDouble(json['order_amount']),
      taxAmount: _asDouble(json['total_tax_amount'] ?? json['tax_amount']) ?? 0,
      couponDiscountAmount: _asDouble(json['coupon_discount_amount']) ?? 0,
      restaurantDiscountAmount:
          _asDouble(json['restaurant_discount_amount']) ?? 0,
      detailsCount: _asInt(json['details_count']) ?? items.length,
      prepMinutes: _asInt(json['processing_time'] ?? json['prep_minutes']),
      rejectionReason:
          (json['cancellation_reason'] ?? json['rejection_reason'])?.toString(),
      transactionReference:
          (rawTxRef == null || rawTxRef.isEmpty) ? null : rawTxRef,
      otp: (rawOtp == null || rawOtp.isEmpty) ? null : rawOtp,
      isScheduled: isScheduled,
      scheduleAt: _parseDate(json['schedule_at']),
      timeline: timeline,
    );
  }

  static List<OrderTimelineEntry> _buildTimeline(
    Map<String, dynamic> json,
    DateTime placedAt,
  ) {
    final entries = <OrderTimelineEntry>[
      OrderTimelineEntry('Order placed', placedAt),
    ];

    void addIfPresent(String key, String label) {
      final dt = _parseDate(json[key]);
      if (dt != null) {
        if (key == 'pending' && dt.difference(placedAt).inSeconds.abs() <= 1) {
          return;
        }
        entries.add(OrderTimelineEntry(label, dt));
      }
    }

    addIfPresent('pending', 'Pending confirmation');
    addIfPresent('accepted', 'Order accepted');
    addIfPresent('confirmed', 'Order confirmed');
    addIfPresent('processing', 'Preparing food');
    addIfPresent('handover', 'Ready for handover');
    addIfPresent('picked_up', 'Picked up');
    addIfPresent('delivered', 'Delivered');
    addIfPresent('canceled', 'Cancelled');
    addIfPresent('refund_requested', 'Refund requested');
    addIfPresent('refunded', 'Refunded');

    entries.sort((a, b) => a.time.compareTo(b.time));
    return entries;
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'customer_name': customerName,
        'customer_phone': customerPhone,
        if (deliveryAddress != null) 'delivery_address': deliveryAddress,
        'created_at': placedAt.toIso8601String(),
        'order_type': type == OrderType.pickup ? 'take_away' : 'delivery',
        'order_status': toApiStatus(status),
        'payment_status':
            paymentStatus == PaymentStatus.paid ? 'paid' : 'unpaid',
        'payment_method': paymentMethod,
        if (instructions != null) 'order_note': instructions,
        'delivery_charge': deliveryCharge,
        if (orderAmount != null) 'order_amount': orderAmount,
        'total_tax_amount': taxAmount,
        if (prepMinutes != null) 'processing_time': prepMinutes,
      };

  static String toApiStatus(OrderStatus status) => switch (status) {
        OrderStatus.newOrder => 'pending',
        OrderStatus.accepted => 'confirmed',
        OrderStatus.preparing => 'processing',
        OrderStatus.ready => 'handover',
        OrderStatus.completed => 'delivered',
        OrderStatus.cancelled => 'canceled',
      };

  static OrderStatus _parseOrderStatus(String raw) {
    switch (raw.toLowerCase()) {
      case 'confirmed':
      case 'accepted':
        return OrderStatus.accepted;
      case 'processing':
      case 'cooking':
      case 'preparing':
        return OrderStatus.preparing;
      case 'handover':
      case 'ready':
      case 'picked_up':
        return OrderStatus.ready;
      case 'delivered':
      case 'completed':
        return OrderStatus.completed;
      case 'canceled':
      case 'cancelled':
      case 'failed':
      case 'refunded':
        return OrderStatus.cancelled;
      default:
        return OrderStatus.newOrder;
    }
  }

  static DateTime? _parseDate(dynamic v) {
    if (v == null) return null;
    final s = v.toString().trim();
    if (s.isEmpty || s.toLowerCase() == 'null') return null;
    return DateTime.tryParse(s) ?? DateTime.tryParse(s.replaceFirst(' ', 'T'));
  }

  static double? _asDouble(dynamic v) {
    if (v is num) return v.toDouble();
    if (v is String) return double.tryParse(v);
    return null;
  }

  static int? _asInt(dynamic v) {
    if (v is int) return v;
    if (v is num) return v.toInt();
    if (v is String) return int.tryParse(v);
    return null;
  }
}
