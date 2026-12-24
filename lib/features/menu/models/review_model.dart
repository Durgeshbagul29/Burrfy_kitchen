import 'menu_json_utils.dart';

class ReviewModel {
  const ReviewModel({
    required this.id,
    required this.rating,
    this.comment,
    this.customerName,
    this.foodId,
    this.foodName,
    this.orderId,
    this.userId,
    this.createdAt,
  });

  final int id;
  final double rating;
  final String? comment;
  final String? customerName;
  final int? foodId;
  final String? foodName;
  final int? orderId;
  final int? userId;
  final DateTime? createdAt;

  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    final customer = json['customer'] is Map
        ? Map<String, dynamic>.from(json['customer'] as Map)
        : null;
    final customerName = customer != null
        ? '${customer['f_name'] ?? ''} ${customer['l_name'] ?? ''}'.trim()
        : json['customer_name']?.toString();

    final food = json['food'] is Map
        ? Map<String, dynamic>.from(json['food'] as Map)
        : null;
    final foodName = json['food_name']?.toString() ?? food?['name']?.toString();

    return ReviewModel(
      id: asInt(json['id']) ?? 0,
      rating: asDouble(json['rating']) ?? 0,
      comment: json['comment']?.toString(),
      customerName: (customerName != null && customerName.isNotEmpty)
          ? customerName
          : null,
      foodId: asInt(json['food_id'] ?? food?['id']),
      foodName: foodName,
      orderId: asInt(json['order_id']),
      userId: asInt(json['user_id']),
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
    );
  }
}
