import 'dart:convert';

import 'package:burrfy_kitchen/core/utils/helpers/image_url_helper.dart';

class TiffinPlanModel {
  const TiffinPlanModel({
    required this.id,
    required this.name,
    required this.price,
    required this.description,
    this.image,
    this.isApproved = false,
    this.maxPauseDays = const <String, int>{},
    this.createdAt,
  });

  final int id;
  final String name;
  final double price;
  final String description;
  final String? image;
  final bool isApproved;
  final Map<String, int> maxPauseDays;
  final DateTime? createdAt;

  factory TiffinPlanModel.fromJson(Map<String, dynamic> json) {
    final rawPause = json['max_pause_days'];
    final pauseMap = <String, int>{};
    if (rawPause is Map) {
      rawPause.forEach((k, v) {
        final parsed = _asInt(v);
        if (parsed != null) pauseMap[k.toString()] = parsed;
      });
    } else if (rawPause is String && rawPause.trim().startsWith('{')) {
      try {
        final decoded = jsonDecode(rawPause);
        if (decoded is Map) {
          decoded.forEach((k, v) {
            final parsed = _asInt(v);
            if (parsed != null) pauseMap[k.toString()] = parsed;
          });
        }
      } catch (_) {}
    }

    final rawDurations = json['durations'];
    if (rawDurations is List) {
      for (final d in rawDurations.whereType<Map>()) {
        final id = _asInt(d['tiffin_duration_id'] ?? d['id']);
        final maxPause = _asInt(d['max_pause_days']) ?? 0;
        if (id != null) {
          pauseMap[id.toString()] = maxPause;
        }
      }
    }

    final rawApproved = json['is_approved'];
    final isApproved = rawApproved == true ||
        rawApproved == 1 ||
        rawApproved?.toString() == '1' ||
        rawApproved?.toString().toLowerCase() == 'true';

    final rawImage = (json['image_full_url'] ?? json['image'])?.toString().trim();

    return TiffinPlanModel(
      id: _asInt(json['id']) ?? 0,
      name: (json['name'] ?? '').toString(),
      price: _asDouble(json['price']) ?? 0,
      description: (json['description'] ?? '').toString(),
      image: (rawImage == null || rawImage.isEmpty || rawImage == 'null')
          ? null
          : ImageUrlHelper.tiffin(rawImage),
      isApproved: isApproved,
      maxPauseDays: pauseMap,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(
              json['created_at'].toString().replaceFirst(' ', 'T'),
            )
          : null,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'name': name,
        'price': price,
        'description': description,
        if (image != null) 'image': image,
        'is_approved': isApproved ? 1 : 0,
        'max_pause_days': maxPauseDays,
      };

  static int? _asInt(dynamic v) {
    if (v is int) return v;
    if (v is num) return v.toInt();
    if (v is String) return int.tryParse(v);
    return null;
  }

  static double? _asDouble(dynamic v) {
    if (v is num) return v.toDouble();
    if (v is String) return double.tryParse(v);
    return null;
  }
}
