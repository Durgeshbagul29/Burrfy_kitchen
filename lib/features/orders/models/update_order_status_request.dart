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
