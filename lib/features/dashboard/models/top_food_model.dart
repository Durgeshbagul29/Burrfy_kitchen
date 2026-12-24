import 'dashboard_json_utils.dart';

class TopFoodModel {
  const TopFoodModel({
    required this.id,
    required this.name,
    this.orderCount = 0,
    this.image,
    this.price = 0,
  });

  final int id;
  final String name;
  final int orderCount;
  final String? image;
  final double price;

  factory TopFoodModel.fromJson(Map<String, dynamic> json) => TopFoodModel(
        id: dashboardAsInt(json['id']) ?? 0,
        name: (json['name'] ?? '').toString(),
        orderCount:
            dashboardAsInt(json['order_count'] ?? json['orders_count']) ?? 0,
        image: json['image']?.toString(),
        price: dashboardAsDouble(json['price']) ?? 0,
      );
}
