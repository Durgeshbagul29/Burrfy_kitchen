/// Request payload for `PUT /api/v1/kitchen/orders/{orderId}/payment-reference`.
class UpdatePaymentReferenceRequest {
  const UpdatePaymentReferenceRequest({required this.transactionReference});

  final String transactionReference;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'transaction_reference': transactionReference,
      };
}
