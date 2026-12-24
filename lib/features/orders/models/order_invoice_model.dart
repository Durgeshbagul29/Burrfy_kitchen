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
