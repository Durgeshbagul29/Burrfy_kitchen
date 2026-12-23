import 'dart:convert';

import 'product_variation.dart';
import 'translation_entry.dart';

class ProductRequest {
  const ProductRequest({
    this.id,
    required this.categoryId,
    this.subCategoryId,
    required this.price,
    required this.foodQty,
    this.discount = 0,
    this.discountType = 'percent',
    this.veg = 1,
    required this.availableTimeStarts,
    required this.availableTimeEnds,
    this.status = 1,
    this.addonIds = const <int>[],
    this.attributeIds = const <int>[],
    this.variations = const <ProductVariation>[],
    required this.translations,
    this.imagePath,
  });

  final int? id;
  final int categoryId;
  final int? subCategoryId;
  final double price;
  final int foodQty;
  final double discount;
  final String discountType;
  final int veg;
  final String availableTimeStarts;
  final String availableTimeEnds;
  final int status;
  final List<int> addonIds;
  final List<int> attributeIds;
  final List<ProductVariation> variations;
  final List<TranslationEntry> translations;
  final String? imagePath;

  Map<String, dynamic> toJson() => <String, dynamic>{
        if (id != null) 'id': id,
        'category_id': categoryId,
        if (subCategoryId != null) 'sub_category_id': subCategoryId,
        'price': price,
        'food_qty': foodQty,
        'discount': discount,
        'discount_type': discountType,
        'veg': veg,
        'available_time_starts': availableTimeStarts,
        'available_time_ends': availableTimeEnds,
        'status': status,
        if (addonIds.isNotEmpty) 'addon_ids': addonIds,
        if (attributeIds.isNotEmpty) 'attribute_id': attributeIds,
        if (variations.isNotEmpty)
          'variations': variations.map((v) => v.toJson()).toList(),
        'translations': translations.map((t) => t.toJson()).toList(),
      };

  Map<String, dynamic> toFormFields() => <String, dynamic>{
        'category_id': categoryId.toString(),
        if (subCategoryId != null) 'sub_category_id': subCategoryId.toString(),
        'price': price.toString(),
        'food_qty': foodQty.toString(),
        'discount': discount.toString(),
        'discount_type': discountType,
        'veg': veg.toString(),
        'available_time_starts': _formatTimeHm(availableTimeStarts),
        'available_time_ends': _formatTimeHm(availableTimeEnds),
        'status': status.toString(),
        'addon_ids': addonIds.isNotEmpty ? addonIds.join(',') : '',
        'attribute_id': jsonEncode(attributeIds),
        'variations': jsonEncode(variations.map((v) => v.toJson()).toList()),
        'translations': jsonEncode(translations.map((t) => t.toJson()).toList()),
      };

  static String _formatTimeHm(String time) {
    final trimmed = time.trim();
    final parts = trimmed.split(':');
    if (parts.length >= 2) {
      return '${parts[0].padLeft(2, '0')}:${parts[1].padLeft(2, '0')}';
    }
    return trimmed;
  }
}
