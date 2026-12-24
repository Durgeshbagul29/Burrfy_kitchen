/// Request payload for `POST /api/v1/kitchen/orders/mark-seen`.
class MarkOrdersSeenRequest {
  const MarkOrdersSeenRequest({required this.orderIds});

  final List<int> orderIds;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'order_ids': orderIds,
      };
}
