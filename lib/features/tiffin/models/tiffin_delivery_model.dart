class TiffinDeliveryModel {
  const TiffinDeliveryModel({
    required this.id,
    required this.subscriptionId,
    required this.customerName,
    required this.mealType,
    required this.status,
    this.customerPhone,
    this.planName,
    this.deliveryDate,
    this.address,
    this.quantity = 1,
  });

  final String id;
  final String subscriptionId;
  final String customerName;
  final String mealType;
  final String status;
  final String? customerPhone;
  final String? planName;
  final String? deliveryDate;
  final String? address;
  final int quantity;

  factory TiffinDeliveryModel.fromJson(
    Map<String, dynamic> json, {
    String defaultMealType = 'lunch',
  }) =>
      TiffinDeliveryModel(
        id: (json['id'] ?? json['subscription_id'] ?? '').toString(),
        subscriptionId: (json['subscription_id'] ?? json['id'] ?? '').toString(),
        customerName: (json['customer_name'] ?? 'Customer').toString(),
        customerPhone: (json['customer_phone'] ?? json['phone'])?.toString(),
        planName: json['plan_name']?.toString(),
        mealType: (json['meal_type'] ?? defaultMealType).toString(),
        status: (json['status'] ?? 'pending').toString(),
        deliveryDate: json['delivery_date']?.toString(),
        address: (json['delivery_address'] ?? json['address'])?.toString(),
        quantity: _asInt(json['quantity']) ?? 1,
      );

  static int? _asInt(dynamic v) {
    if (v is int) return v;
    if (v is num) return v.toInt();
    if (v is String) return int.tryParse(v);
    return null;
  }
}
