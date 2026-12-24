/// Kitchen settings returned by `GET /api/v1/kitchen/me`.
class KitchenSettings {
  const KitchenSettings({
    this.orderConfirmationModel,
    this.orderDeliveryVerification = false,
    this.canceledByRestaurant = false,
  });

  final String? orderConfirmationModel;
  final bool orderDeliveryVerification;
  final bool canceledByRestaurant;

  factory KitchenSettings.fromJson(Map<String, dynamic> json) {
    return KitchenSettings(
      orderConfirmationModel: _nonEmpty(json['order_confirmation_model']),
      orderDeliveryVerification: _asBool(json['order_delivery_verification']),
      canceledByRestaurant: _asBool(json['canceled_by_restaurant']),
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        if (orderConfirmationModel != null)
          'order_confirmation_model': orderConfirmationModel,
        'order_delivery_verification': orderDeliveryVerification,
        'canceled_by_restaurant': canceledByRestaurant,
      };

  static String? _nonEmpty(dynamic v) {
    if (v == null) return null;
    final s = v.toString().trim();
    if (s.isEmpty || s == 'null') return null;
    return s;
  }

  static bool _asBool(dynamic v) =>
      v == true || v == 1 || v == '1' || v?.toString().toLowerCase() == 'true';
}
