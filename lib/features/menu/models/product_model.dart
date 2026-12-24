import 'package:burrfy_kitchen/core/utils/helpers/image_url_helper.dart';
import 'menu_json_utils.dart';
import 'product_variation.dart';
import 'review_model.dart';
import 'translation_entry.dart';

class ProductModel {
  const ProductModel({
    required this.id,
    required this.name,
    this.description,
    required this.price,
    this.tax = 0,
    this.taxType = 'percent',
    this.taxAmount = 0,
    this.categoryId,
    this.subCategoryId,
    this.foodQty,
    this.discount = 0,
    this.discountType = 'percent',
    this.discountAmount,
    this.finalPrice,
    this.veg = 1,
    this.status = 1,
    this.availableTimeStarts,
    this.availableTimeEnds,
    this.image,
    this.orderCount = 0,
    this.avgRating = 0,
    this.ratingCount = 0,
    this.reviewsCount = 0,
    this.ratingBreakdown = const <int, int>{},
    this.reviews = const <ReviewModel>[],
    this.restaurantId,
    this.restaurantName,
    this.restaurantAddress,
    this.restaurantDiscount = 0,
    this.restaurantOpeningTime,
    this.restaurantClosingTime,
    this.scheduleOrder = false,
    this.createdAt,
    this.updatedAt,
    this.addonIds = const <int>[],
    this.attributeIds = const <int>[],
    this.variations = const <ProductVariation>[],
    this.translations = const <TranslationEntry>[],
  });

  final int id;
  final String name;
  final String? description;
  final double price;
  final double tax;
  final String taxType;
  final double taxAmount;
  final int? categoryId;
  final int? subCategoryId;
  final int? foodQty;
  final double discount;
  final String discountType;
  final double? discountAmount;
  final double? finalPrice;
  final int veg;
  final int status;
  final String? availableTimeStarts;
  final String? availableTimeEnds;
  final String? image;
  final int orderCount;
  final double avgRating;
  final int ratingCount;
  final int reviewsCount;
  final Map<int, int> ratingBreakdown;
  final List<ReviewModel> reviews;
  final int? restaurantId;
  final String? restaurantName;
  final String? restaurantAddress;
  final double restaurantDiscount;
  final String? restaurantOpeningTime;
  final String? restaurantClosingTime;
  final bool scheduleOrder;
  final DateTime? createdAt;
  final DateTime? updatedAt;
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
        tax: tax,
        taxType: taxType,
        taxAmount: taxAmount,
        categoryId: categoryId,
        subCategoryId: subCategoryId,
        foodQty: foodQty,
        discount: discount,
        discountType: discountType,
        discountAmount: discountAmount,
        finalPrice: finalPrice,
        veg: veg,
        status: status ?? this.status,
        availableTimeStarts: availableTimeStarts,
        availableTimeEnds: availableTimeEnds,
        image: image,
        orderCount: orderCount,
        avgRating: avgRating,
        ratingCount: ratingCount,
        reviewsCount: reviewsCount,
        ratingBreakdown: ratingBreakdown,
        reviews: reviews,
        restaurantId: restaurantId,
        restaurantName: restaurantName,
        restaurantAddress: restaurantAddress,
        restaurantDiscount: restaurantDiscount,
        restaurantOpeningTime: restaurantOpeningTime,
        restaurantClosingTime: restaurantClosingTime,
        scheduleOrder: scheduleOrder,
        createdAt: createdAt,
        updatedAt: updatedAt,
        addonIds: addonIds,
        attributeIds: attributeIds,
        variations: variations,
        translations: translations,
      );

  double get discountedPrice {
    if (finalPrice != null) return finalPrice! < 0 ? 0 : finalPrice!;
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

    // Parse pricing object if present
    final pricing = json['pricing'] is Map
        ? Map<String, dynamic>.from(json['pricing'] as Map)
        : null;

    // Parse availability object if present
    final availability = json['availability'] is Map
        ? Map<String, dynamic>.from(json['availability'] as Map)
        : null;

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
      json['star_breakdown'] ??
          json['rating'] ??
          json['rating_breakdown'] ??
          json['ratings'],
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

    // Parse reviews list if included in product details
    final rawReviews = maybeDecodeJson(json['reviews']);
    final reviews = rawReviews is List
        ? rawReviews
            .whereType<Map>()
            .map((e) => ReviewModel.fromJson(Map<String, dynamic>.from(e)))
            .toList()
        : const <ReviewModel>[];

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

    final rawSchedule = json['schedule_order'];
    final scheduleOrder = rawSchedule == true ||
        rawSchedule == 1 ||
        rawSchedule?.toString().toLowerCase() == 'true';

    return ProductModel(
      id: asInt(json['id']) ?? 0,
      name: name,
      description: description,
      price: asDouble(pricing?['price'] ?? json['price']) ?? 0,
      tax: asDouble(json['tax']) ?? 0,
      taxType: (json['tax_type'] ?? 'percent').toString(),
      taxAmount: asDouble(pricing?['tax_amount']) ?? 0,
      categoryId: categoryId,
      subCategoryId: subCategoryId,
      foodQty: asInt(json['food_qty'] ?? json['food_quantity']),
      discount: asDouble(pricing?['discount'] ?? json['discount']) ?? 0,
      discountType: (pricing?['discount_type'] ??
              json['discount_type'] ??
              'percent')
          .toString(),
      discountAmount: asDouble(pricing?['discount_amount']),
      finalPrice: asDouble(pricing?['final_price']),
      veg: asInt(json['veg']) ?? 1,
      status: asInt(availability?['status'] ?? json['status']) ?? 1,
      availableTimeStarts: (availability?['available_time_starts'] ??
              json['available_time_starts'])
          ?.toString(),
      availableTimeEnds: (availability?['available_time_ends'] ??
              json['available_time_ends'])
          ?.toString(),
      image: ImageUrlHelper.product(
        (json['image_full_url'] ?? json['image'])?.toString(),
      ),
      orderCount: asInt(json['order_count']) ?? 0,
      avgRating: asDouble(json['avg_rating']) ?? 0,
      ratingCount: asInt(json['rating_count']) ?? 0,
      reviewsCount: asInt(json['reviews_count']) ?? reviews.length,
      ratingBreakdown: breakdown,
      reviews: reviews,
      restaurantId: asInt(json['restaurant_id']),
      restaurantName: json['restaurant_name']?.toString(),
      restaurantAddress: json['restaurant_address']?.toString(),
      restaurantDiscount: asDouble(json['restaurant_discount']) ?? 0,
      restaurantOpeningTime: json['restaurant_opening_time']?.toString(),
      restaurantClosingTime: json['restaurant_closing_time']?.toString(),
      scheduleOrder: scheduleOrder,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'].toString())
          : null,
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
        'tax': tax,
        'tax_type': taxType,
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
        'order_count': orderCount,
        'avg_rating': avgRating,
        'rating_count': ratingCount,
        'reviews_count': reviewsCount,
        'schedule_order': scheduleOrder,
        'addon_ids': addonIds,
        'attribute_id': attributeIds,
        'variations': variations.map((v) => v.toJson()).toList(),
        'translations': translations.map((t) => t.toJson()).toList(),
      };
}
