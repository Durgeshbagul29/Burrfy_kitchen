import 'order_addon.dart';

class OrderItem {
  const OrderItem({
    required this.name,
    required this.quantity,
    required this.unitPrice,
    this.variation,
    this.addons = const [],
    this.image,
    this.totalAddonPrice = 0,
  });

  final String name;
  final int quantity;
  final double unitPrice;
  final String? variation;
  final List<OrderAddon> addons;
  final String? image;
  final double totalAddonPrice;

  double get addonsTotal => addons.isNotEmpty
      ? addons.fold(0, (s, a) => s + a.price)
      : totalAddonPrice;
  double get total => (unitPrice + addonsTotal) * quantity;

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    final foodDetails = json['food_details'] is Map
        ? Map<String, dynamic>.from(json['food_details'] as Map)
        : null;
    final food = json['food'] is Map
        ? Map<String, dynamic>.from(json['food'] as Map)
        : null;
    final rawAddons = json['add_ons'] ?? json['addons'];
    final addons = rawAddons is List
        ? rawAddons
            .whereType<Map>()
            .map((e) => OrderAddon.fromJson(Map<String, dynamic>.from(e)))
            .toList()
        : const <OrderAddon>[];

    final variation = _parseVariation(
      json['variation'],
      foodDetails?['choice_options'] ?? food?['choice_options'],
    );

    return OrderItem(
      name: (foodDetails?['name'] ?? food?['name'] ?? json['name'] ?? 'Item')
          .toString(),
      quantity: (json['quantity'] is num)
          ? (json['quantity'] as num).toInt()
          : int.tryParse(json['quantity']?.toString() ?? '') ?? 1,
      unitPrice: (json['price'] is num)
          ? (json['price'] as num).toDouble()
          : double.tryParse(json['price']?.toString() ?? '') ?? 0,
      variation: variation,
      addons: addons,
      image: (foodDetails?['image'] ?? food?['image'])?.toString(),
      totalAddonPrice: _asDouble(json['total_add_on_price']) ?? 0,
    );
  }

  static double? _asDouble(dynamic v) {
    if (v is num) return v.toDouble();
    if (v is String) return double.tryParse(v);
    return null;
  }

  static String? _parseVariation(dynamic rawVariation, dynamic choiceOptions) {
    if (rawVariation == null) return null;
    String? unit;
    if (choiceOptions is List && choiceOptions.isNotEmpty) {
      final first = choiceOptions.first;
      if (first is Map && first['title'] != null) {
        unit = first['title'].toString().trim();
      }
    }
    if (rawVariation is List) {
      final parts = <String>[];
      for (final entry in rawVariation) {
        if (entry is Map) {
          final type = (entry['type'] ?? entry['name'] ?? '').toString().trim();
          if (type.isNotEmpty && type.toLowerCase() != 'null') {
            parts.add(unit != null && unit.isNotEmpty ? '$type $unit' : type);
          }
        } else if (entry != null) {
          final s = entry.toString().trim();
          if (s.isNotEmpty && s.toLowerCase() != 'null') parts.add(s);
        }
      }
      return parts.isEmpty ? null : parts.join(', ');
    }
    final str = rawVariation.toString().trim();
    if (str.isEmpty || str.toLowerCase() == 'null' || str == '[]') return null;
    return unit != null && unit.isNotEmpty ? '$str $unit' : str;
  }
}
