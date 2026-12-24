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

  static int? _asInt(dynamic v) {
    if (v is int) return v;
    if (v is num) return v.toInt();
    if (v is String) return int.tryParse(v);
    return null;
  }
}
