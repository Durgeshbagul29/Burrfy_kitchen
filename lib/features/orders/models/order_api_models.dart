/// Response payload for `GET /api/v1/kitchen/orders/unseen`.
class UnseenOrdersCount {
  const UnseenOrdersCount({
    this.newPendingOrder = 0,
    this.newConfirmedOrder = 0,
    this.unseenCount = 0,
  });

  final int newPendingOrder;
  final int newConfirmedOrder;
  final int unseenCount;

  bool get hasUnseen => unseenCount > 0;

  factory UnseenOrdersCount.fromJson(dynamic json) {
    final map = json is Map<String, dynamic>
        ? json
        : json is Map
            ? Map<String, dynamic>.from(json)
            : const <String, dynamic>{};
    final data = map['data'] is Map
        ? Map<String, dynamic>.from(map['data'] as Map)
        : map;
    return UnseenOrdersCount(
      newPendingOrder: _asInt(data['new_pending_order']) ?? 0,
      newConfirmedOrder: _asInt(data['new_confirmed_order']) ?? 0,
      unseenCount: _asInt(data['unseen_count']) ?? 0,
    );
  }
}

/// Tab counts returned alongside paginated order lists (`all-orders`,
/// `current-orders`, `completed-orders`).
class OrderTabCounts {
  const OrderTabCounts({
    this.pending = 0,
    this.confirmed = 0,
    this.cooking = 0,
    this.readyForDelivery = 0,
    this.foodOnTheWay = 0,
    this.delivered = 0,
    this.refundRequested = 0,
    this.refunded = 0,
    this.scheduled = 0,
    this.searchingForDeliverymen = 0,
    this.all = 0,
    this.canceled = 0,
  });

  final int pending;
  final int confirmed;
  final int cooking;
  final int readyForDelivery;
  final int foodOnTheWay;
  final int delivered;
  final int refundRequested;
  final int refunded;
  final int scheduled;
  final int searchingForDeliverymen;
  final int all;
  final int canceled;

  factory OrderTabCounts.fromJson(dynamic json) {
    if (json is! Map) return const OrderTabCounts();
    final map = Map<String, dynamic>.from(json);
    return OrderTabCounts(
      pending: _asInt(map['pending']) ?? 0,
      confirmed: _asInt(map['confirmed']) ?? 0,
      cooking: _asInt(map['cooking']) ?? 0,
      readyForDelivery: _asInt(map['ready_for_delivery']) ?? 0,
      foodOnTheWay: _asInt(map['food_on_the_way']) ?? 0,
      delivered: _asInt(map['delivered']) ?? 0,
      refundRequested: _asInt(map['refund_requested']) ?? 0,
      refunded: _asInt(map['refunded']) ?? 0,
      scheduled: _asInt(map['scheduled']) ?? 0,
      searchingForDeliverymen: _asInt(map['searching_for_deliverymen']) ?? 0,
      all: _asInt(map['all']) ?? 0,
      canceled: _asInt(map['canceled'] ?? map['cancelled']) ?? 0,
    );
  }
}

/// Request payload for `POST /api/v1/kitchen/orders/mark-seen`.
class MarkOrdersSeenRequest {
  const MarkOrdersSeenRequest({required this.orderIds});

  final List<int> orderIds;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'order_ids': orderIds,
      };
}

/// Request payload for `PUT /api/v1/kitchen/update-order-status`.
class UpdateOrderStatusRequest {
  const UpdateOrderStatusRequest({
    required this.orderId,
    required this.status,
    this.processingTime,
    this.reason,
    this.otp,
  });

  final int orderId;
  final String status;
  final int? processingTime;
  final String? reason;
  final String? otp;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'order_id': orderId,
        'status': status,
        if (processingTime != null) 'processing_time': processingTime,
        if (reason != null && reason!.isNotEmpty) 'reason': reason,
        if (otp != null && otp!.isNotEmpty) 'otp': otp,
      };
}

/// Request payload for `PUT /api/v1/kitchen/orders/{orderId}/payment-reference`.
class UpdatePaymentReferenceRequest {
  const UpdatePaymentReferenceRequest({required this.transactionReference});

  final String transactionReference;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'transaction_reference': transactionReference,
      };
}

/// Invoice payload returned by `GET /api/v1/kitchen/orders/{orderId}/invoice`.
class OrderInvoiceModel {
  const OrderInvoiceModel({
    required this.orderId,
    required this.raw,
    this.createdAt,
    this.orderType,
    this.orderStatus,
    this.currencySymbol = '₹',
    this.restaurant = const <String, dynamic>{},
    this.customer = const <String, dynamic>{},
    this.deliveryAddress = const <String, dynamic>{},
    this.items = const <Map<String, dynamic>>[],
    this.summary = const <String, dynamic>{},
    this.payment = const <String, dynamic>{},
  });

  final String orderId;
  final String? createdAt;
  final String? orderType;
  final String? orderStatus;
  final String currencySymbol;
  final Map<String, dynamic> restaurant;
  final Map<String, dynamic> customer;
  final Map<String, dynamic> deliveryAddress;
  final List<Map<String, dynamic>> items;
  final Map<String, dynamic> summary;
  final Map<String, dynamic> payment;
  final Map<String, dynamic> raw;

  factory OrderInvoiceModel.fromJson(dynamic json) {
    final map = json is Map<String, dynamic>
        ? json
        : Map<String, dynamic>.from(json as Map);
    final data = map['invoice'] is Map
        ? Map<String, dynamic>.from(map['invoice'] as Map)
        : map['data'] is Map
            ? Map<String, dynamic>.from(map['data'] as Map)
            : map;

    Map<String, dynamic> asMap(dynamic v) =>
        v is Map ? Map<String, dynamic>.from(v) : const <String, dynamic>{};

    final rawItems = data['items'];
    final items = rawItems is List
        ? rawItems
            .whereType<Map>()
            .map((e) => Map<String, dynamic>.from(e))
            .toList()
        : const <Map<String, dynamic>>[];

    return OrderInvoiceModel(
      orderId: (data['order_id'] ?? data['id'] ?? '').toString(),
      createdAt: data['created_at']?.toString(),
      orderType: data['order_type']?.toString(),
      orderStatus: data['order_status']?.toString(),
      currencySymbol: (data['currency_symbol'] ?? '₹').toString(),
      restaurant: asMap(data['restaurant']),
      customer: asMap(data['customer']),
      deliveryAddress: asMap(data['delivery_address']),
      items: items,
      summary: asMap(data['summary']),
      payment: asMap(data['payment']),
      raw: data,
    );
  }
}

int? _asInt(dynamic v) {
  if (v is int) return v;
  if (v is num) return v.toInt();
  if (v is String) return int.tryParse(v);
  return null;
}
