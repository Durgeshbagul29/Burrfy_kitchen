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

  static int? _asInt(dynamic v) {
    if (v is int) return v;
    if (v is num) return v.toInt();
    if (v is String) return int.tryParse(v);
    return null;
  }
}
