import 'dart:convert';

import 'menu_json_utils.dart';

class ReviewModel {
  const ReviewModel({
    required this.id,
    required this.rating,
    this.comment,
    this.customerName,
    this.foodId,
    this.foodName,
    this.foodImage,
    this.attachments = const [],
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
  final String? foodImage;
  final List<String> attachments;
  final int? orderId;
  final int? userId;
  final DateTime? createdAt;

  static List<String> _parseAttachments(dynamic raw) {
    if (raw == null) return const [];
    dynamic value = raw;
    if (value is String) {
      final trimmed = value.trim();
      if (trimmed.isEmpty || trimmed == '[]') return const [];
      try {
        value = jsonDecode(trimmed);
      } catch (_) {
        return [trimmed];
      }
    }
    if (value is List) {
      return value
          .map((e) => e?.toString().trim() ?? '')
          .where((e) => e.isNotEmpty && e != 'null')
          .toList(growable: false);
    }
    return const [];
  }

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
    final foodImageRaw =
        json['food_image']?.toString() ?? food?['image']?.toString();
    final foodImage = (foodImageRaw != null &&
            foodImageRaw.trim().isNotEmpty &&
            foodImageRaw.trim() != 'null')
        ? foodImageRaw.trim()
        : null;

    return ReviewModel(
      id: asInt(json['id']) ?? 0,
      rating: asDouble(json['rating']) ?? 0,
      comment: json['comment']?.toString(),
      customerName: (customerName != null && customerName.isNotEmpty)
          ? customerName
          : null,
      foodId: asInt(json['food_id'] ?? food?['id']),
      foodName: foodName,
      foodImage: foodImage,
      attachments: _parseAttachments(json['attachment']),
      orderId: asInt(json['order_id']),
      userId: asInt(json['user_id']),
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
    );
  }
}
