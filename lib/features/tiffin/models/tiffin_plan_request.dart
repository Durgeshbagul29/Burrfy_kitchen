import 'dart:convert';

class TiffinPlanRequest {
  const TiffinPlanRequest({
    required this.name,
    required this.price,
    required this.description,
    required this.maxPauseDays,
    this.imagePath,
  });

  final String name;
  final double price;
  final String description;
  final Map<String, int> maxPauseDays;
  final String? imagePath;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'name': name,
        'price': price,
        'description': description,
        'max_pause_days': maxPauseDays,
      };

  Map<String, dynamic> toFormFields() => <String, dynamic>{
        'name': name,
        'price': price.toString(),
        'description': description,
        'max_pause_days': jsonEncode(maxPauseDays),
      };
}
