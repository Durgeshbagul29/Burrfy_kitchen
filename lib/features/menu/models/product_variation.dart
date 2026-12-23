import 'menu_json_utils.dart';

class ProductVariation {
  const ProductVariation({
    required this.type,
    required this.price,
  });

  final String type;
  final double price;

  factory ProductVariation.fromJson(Map<String, dynamic> json) =>
      ProductVariation(
        type: (json['type'] ?? json['name'] ?? '').toString(),
        price: asDouble(json['price'] ?? json['optionPrice']) ?? 0,
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'type': type,
        'price': price,
      };
}
