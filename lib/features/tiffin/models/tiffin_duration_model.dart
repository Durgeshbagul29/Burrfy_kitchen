class TiffinDurationModel {
  const TiffinDurationModel({
    required this.id,
    required this.name,
    required this.days,
  });

  final int id;
  final String name;
  final int days;

  factory TiffinDurationModel.fromJson(Map<String, dynamic> json) =>
      TiffinDurationModel(
        id: _asInt(json['id']) ?? 0,
        name: (json['name'] ?? json['label'] ?? '').toString(),
        days: _asInt(json['days'] ?? json['duration_days']) ?? 1,
      );

  static int? _asInt(dynamic v) {
    if (v is int) return v;
    if (v is num) return v.toInt();
    if (v is String) return int.tryParse(v);
    return null;
  }
}
