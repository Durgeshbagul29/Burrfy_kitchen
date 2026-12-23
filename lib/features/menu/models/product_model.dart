import 'package:burrfy_kitchen/core/utils/helpers/image_url_helper.dart';
import 'menu_json_utils.dart';
import 'product_variation.dart';
import 'translation_entry.dart';

class ProductModel {
  const ProductModel({
    required this.id,
    required this.name,
    this.description,
    required this.price,
    this.categoryId,
    this.subCategoryId,
    this.foodQty,
    this.discount = 0,
    this.discountType = 'percent',
    this.veg = 1,
    this.status = 1,
    this.availableTimeStarts,
    this.availableTimeEnds,
    this.image,
    this.avgRating = 0,
    this.ratingCount = 0,
    this.ratingBreakdown = const <int, int>{},
    this.addonIds = const <int>[],
    this.attributeIds = const <int>[],
    this.variations = const <ProductVariation>[],
    this.translations = const <TranslationEntry>[],
  });

  final int id;
  final String name;
  final String? description;
  final double price;
  final int? categoryId;
  final int? subCategoryId;
  final int? foodQty;
  final double discount;
  final String discountType;
  final int veg;
  final int status;
  final String? availableTimeStarts;
  final String? availableTimeEnds;
  final String? image;
  final double avgRating;
  final int ratingCount;
  final Map<int, int> ratingBreakdown;
  final List<int> addonIds;
  final List<int> attributeIds;
  final List<ProductVariation> variations;
  final List<TranslationEntry> translations;

  bool get isAvailable => status == 1;
  bool get isVeg => veg == 1;

  ProductModel copyWith({
    int? status,
  }) =>
      ProductModel(
        id: id,
        name: name,
        description: description,
        price: price,
        categoryId: categoryId,
        subCategoryId: subCategoryId,
        foodQty: foodQty,
        discount: discount,
        discountType: discountType,
        veg: veg,
        status: status ?? this.status,
        availableTimeStarts: availableTimeStarts,
        availableTimeEnds: availableTimeEnds,
        image: image,
        avgRating: avgRating,
        ratingCount: ratingCount,
        ratingBreakdown: ratingBreakdown,
        addonIds: addonIds,
        attributeIds: attributeIds,
        variations: variations,
        translations: translations,
      );

  double get discountedPrice {
    if (discount <= 0) return price;
    if (discountType == 'percent') {
      final result = price - (price * discount / 100);
      return result < 0 ? 0 : result;
    }
    final result = price - discount;
    return result < 0 ? 0 : result;
  }

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    final rawTrans = json['translations'];
    final translations = rawTrans is List
        ? rawTrans
            .whereType<Map>()
            .map((e) => TranslationEntry.fromJson(Map<String, dynamic>.from(e)))
            .toList()
        : const <TranslationEntry>[];

    // Parse category_id & sub_category_id from flat fields or category_ids array
    int? categoryId = asInt(json['category_id']);
    int? subCategoryId = asInt(json['sub_category_id']);
    final rawCatIds = maybeDecodeJson(json['category_ids']);
    if (rawCatIds is List) {
      for (final entry in rawCatIds) {
        if (entry is Map) {
          final id = asInt(entry['id']);
          final pos = asInt(entry['position']) ?? 1;
          if (pos == 1 && categoryId == null) categoryId = id;
          if (pos == 2 && subCategoryId == null) subCategoryId = id;
        }
      }
    }

    // Parse addon_ids
    final rawAddons = maybeDecodeJson(json['add_ons'] ?? json['addon_ids']);
    final addonIds = <int>[];
    if (rawAddons is List) {
      for (final entry in rawAddons) {
        if (entry is Map) {
          final id = asInt(entry['id']);
          if (id != null) addonIds.add(id);
        } else {
          final id = asInt(entry);
          if (id != null) addonIds.add(id);
        }
      }
    }

    // Parse attribute_id / attributes
    final rawAttrs =
        maybeDecodeJson(json['attributes'] ?? json['attribute_id']);
    final attributeIds = <int>[];
    if (rawAttrs is List) {
      for (final entry in rawAttrs) {
        if (entry is Map) {
          final id = asInt(entry['id']);
          if (id != null) attributeIds.add(id);
        } else {
          final id = asInt(entry);
          if (id != null) attributeIds.add(id);
        }
      }
    }

    // Parse variations
    final rawVars = maybeDecodeJson(json['variations']);
    final variations = <ProductVariation>[];
    if (rawVars is List) {
      for (final entry in rawVars) {
        if (entry is Map) {
          variations
              .add(ProductVariation.fromJson(Map<String, dynamic>.from(entry)));
        }
      }
    }

    // Parse rating breakdown (can be list [c1,c2,c3,c4,c5] or map {"1":..,"5":..})
    final breakdown = <int, int>{};
    final rawRating = maybeDecodeJson(
      json['rating'] ?? json['rating_breakdown'] ?? json['ratings'],
    );
    if (rawRating is List) {
      for (var i = 0; i < rawRating.length && i < 5; i++) {
        breakdown[i + 1] = asInt(rawRating[i]) ?? 0;
      }
    } else if (rawRating is Map) {
      rawRating.forEach((k, v) {
        final star = asInt(k);
        if (star != null && star >= 1 && star <= 5) {
          breakdown[star] = asInt(v) ?? 0;
        }
      });
    }

    String name = (json['name'] ?? '').toString();
    String? description = json['description']?.toString();
    if (name.isEmpty) {
      for (final t in translations) {
        if (t.key == 'name' && t.value.isNotEmpty) {
          name = t.value;
          break;
        }
      }
    }
    if (description == null || description.isEmpty) {
      for (final t in translations) {
        if (t.key == 'description' && t.value.isNotEmpty) {
          description = t.value;
          break;
        }
      }
    }

    return ProductModel(
      id: asInt(json['id']) ?? 0,
      name: name,
      description: description,
      price: asDouble(json['price']) ?? 0,
      categoryId: categoryId,
      subCategoryId: subCategoryId,
      foodQty: asInt(json['food_qty'] ?? json['food_quantity']),
      discount: asDouble(json['discount']) ?? 0,
      discountType: (json['discount_type'] ?? 'percent').toString(),
      veg: asInt(json['veg']) ?? 1,
      status: asInt(json['status']) ?? 1,
      availableTimeStarts: json['available_time_starts']?.toString(),
      availableTimeEnds: json['available_time_ends']?.toString(),
      image: ImageUrlHelper.product(
        (json['image_full_url'] ?? json['image'])?.toString(),
      ),
      avgRating: asDouble(json['avg_rating']) ?? 0,
      ratingCount: asInt(json['rating_count']) ?? 0,
      ratingBreakdown: breakdown,
      addonIds: addonIds,
      attributeIds: attributeIds,
      variations: variations,
      translations: translations,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'name': name,
        if (description != null) 'description': description,
        'price': price,
        if (categoryId != null) 'category_id': categoryId,
        if (subCategoryId != null) 'sub_category_id': subCategoryId,
        if (foodQty != null) 'food_qty': foodQty,
        'discount': discount,
        'discount_type': discountType,
        'veg': veg,
        'status': status,
        if (availableTimeStarts != null)
          'available_time_starts': availableTimeStarts,
        if (availableTimeEnds != null) 'available_time_ends': availableTimeEnds,
        if (image != null) 'image': image,
        'avg_rating': avgRating,
        'rating_count': ratingCount,
        'addon_ids': addonIds,
        'attribute_id': attributeIds,
        'variations': variations.map((v) => v.toJson()).toList(),
        'translations': translations.map((t) => t.toJson()).toList(),
      };
}
