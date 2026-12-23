import 'menu_json_utils.dart';
import 'translation_entry.dart';

class AddonModel {
  const AddonModel({
    required this.id,
    required this.name,
    required this.price,
    this.status = 1,
    this.translations = const <TranslationEntry>[],
  });

  final int id;
  final String name;
  final double price;
  final int status;
  final List<TranslationEntry> translations;

  bool get isActive => status == 1;

  AddonModel copyWith({
    int? id,
    String? name,
    double? price,
    int? status,
    List<TranslationEntry>? translations,
  }) {
    return AddonModel(
      id: id ?? this.id,
      name: name ?? this.name,
      price: price ?? this.price,
      status: status ?? this.status,
      translations: translations ?? this.translations,
    );
  }

  factory AddonModel.fromJson(Map<String, dynamic> json) {
    final rawTrans = json['translations'];
    final translations = rawTrans is List
        ? rawTrans
            .whereType<Map>()
            .map((e) => TranslationEntry.fromJson(Map<String, dynamic>.from(e)))
            .toList()
        : const <TranslationEntry>[];

    return AddonModel(
      id: asInt(json['id']) ?? 0,
      name: (json['name'] ?? '').toString(),
      price: asDouble(json['price']) ?? 0,
      status: asInt(json['status']) ?? 1,
      translations: translations,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'name': name,
        'price': price,
        'status': status,
        'translations': translations.map((t) => t.toJson()).toList(),
      };
}
