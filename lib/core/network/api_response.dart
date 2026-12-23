/// Standardized wrapper for all API responses from [ApiClient].
class ApiResponse<T> {
  const ApiResponse({
    required this.success,
    this.statusCode,
    this.message,
    this.data,
    this.raw,
  });

  final bool success;
  final int? statusCode;
  final String? message;
  final T? data;
  final dynamic raw;
}

/// Standardized paginated list container for endpoints accepting `limit`/`offset`.
class PaginatedResponse<T> {
  const PaginatedResponse({
    required this.items,
    this.totalSize = 0,
    this.limit = 25,
    this.offset = 1,
  });

  final List<T> items;
  final int totalSize;
  final int limit;
  final int offset;

  bool get hasMore => (offset * limit) < totalSize;

  factory PaginatedResponse.fromJson(
    dynamic json, {
    required T Function(Map<String, dynamic> item) itemParser,
    List<String> listKeys = const ['data', 'orders', 'products', 'items'],
  }) {
    if (json is List) {
      final parsed = json
          .whereType<Map>()
          .map((e) => itemParser(Map<String, dynamic>.from(e)))
          .toList();
      return PaginatedResponse<T>(items: parsed, totalSize: parsed.length);
    }
    if (json is Map) {
      final map = Map<String, dynamic>.from(json);
      List<dynamic>? rawList;
      for (final key in listKeys) {
        if (map[key] is List) {
          rawList = map[key] as List<dynamic>;
          break;
        }
      }
      final parsed = (rawList ?? const <dynamic>[])
          .whereType<Map>()
          .map((e) => itemParser(Map<String, dynamic>.from(e)))
          .toList();

      return PaginatedResponse<T>(
        items: parsed,
        totalSize: _asInt(map['total_size'] ?? map['total']) ?? parsed.length,
        limit: _asInt(map['limit']) ?? 25,
        offset: _asInt(map['offset']) ?? 1,
      );
    }
    return PaginatedResponse<T>(items: <T>[]);
  }

  static int? _asInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value);
    return null;
  }
}
