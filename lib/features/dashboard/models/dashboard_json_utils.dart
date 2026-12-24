Map<String, dynamic> unwrapDashboardMap(dynamic json) {
  if (json is Map) {
    final map = Map<String, dynamic>.from(json);
    if (map['data'] is Map) {
      return Map<String, dynamic>.from(map['data'] as Map);
    }
    return map;
  }
  return const <String, dynamic>{};
}

int? dashboardAsInt(dynamic v) {
  if (v is int) return v;
  if (v is num) return v.toInt();
  if (v is String) return int.tryParse(v);
  return null;
}

double? dashboardAsDouble(dynamic v) {
  if (v is num) return v.toDouble();
  if (v is String) return double.tryParse(v);
  return null;
}
