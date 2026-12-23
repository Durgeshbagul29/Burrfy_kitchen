import 'auth_models.dart';

/// All image base URL keys returned by `GET /api/v1/kitchen/me` under `base_urls`.
class KitchenBaseUrlKeys {
  KitchenBaseUrlKeys._();

  static const String productImageUrl = 'product_image_url';
  static const String customerImageUrl = 'customer_image_url';
  static const String bannerImageUrl = 'banner_image_url';
  static const String categoryImageUrl = 'category_image_url';
  static const String reviewImageUrl = 'review_image_url';
  static const String notificationImageUrl = 'notification_image_url';
  static const String restaurantImageUrl = 'restaurant_image_url';
  static const String vendorImageUrl = 'vendor_image_url';
  static const String restaurantCoverPhotoUrl = 'restaurant_cover_photo_url';
  static const String deliveryManImageUrl = 'delivery_man_image_url';
  static const String chatImageUrl = 'chat_image_url';
  static const String campaignImageUrl = 'campaign_image_url';
  static const String businessLogoUrl = 'business_logo_url';
  static const String ticketImageUrl = 'ticket_image_url';
  static const String tiffinImageUrl = 'tiffin_image_url';
}

/// Restaurant summary returned by `GET /api/v1/kitchen/me`.
class KitchenRestaurantInfo {
  const KitchenRestaurantInfo({
    required this.id,
    required this.name,
    this.phone,
    this.email,
    this.address,
    this.logo,
    this.coverPhoto,
    this.active = false,
    this.status = 0,
    this.tiffinService = false,
    this.reviewsSection = false,
    this.selfDeliverySystem = false,
    this.foodSection = false,
    this.scheduleOrder = false,
    this.delivery = false,
    this.takeAway = false,
    this.veg = false,
    this.nonVeg = false,
    this.tiffinCancelDaysInAdvance = 0,
    this.zoneWiseTopic,
  });

  final int id;
  final String name;
  final String? phone;
  final String? email;
  final String? address;
  final String? logo;
  final String? coverPhoto;
  final bool active;
  final int status;
  final bool tiffinService;
  final bool reviewsSection;
  final bool selfDeliverySystem;
  final bool foodSection;
  final bool scheduleOrder;
  final bool delivery;
  final bool takeAway;
  final bool veg;
  final bool nonVeg;
  final int tiffinCancelDaysInAdvance;
  final String? zoneWiseTopic;

  factory KitchenRestaurantInfo.fromJson(Map<String, dynamic> json) {
    return KitchenRestaurantInfo(
      id: _asInt(json['id']) ?? 0,
      name: (json['name'] ?? '').toString(),
      phone: _nonEmpty(json['phone']),
      email: _nonEmpty(json['email']),
      address: _nonEmpty(json['address']),
      logo: _nonEmpty(json['logo']),
      coverPhoto: _nonEmpty(json['cover_photo']),
      active: _asBool(json['active']),
      status: _asInt(json['status']) ?? 0,
      tiffinService: _asBool(json['tiffin_service']),
      reviewsSection: _asBool(json['reviews_section']),
      selfDeliverySystem: _asBool(json['self_delivery_system']),
      foodSection: _asBool(json['food_section']),
      scheduleOrder: _asBool(json['schedule_order']),
      delivery: _asBool(json['delivery']),
      takeAway: _asBool(json['take_away']),
      veg: _asBool(json['veg']),
      nonVeg: _asBool(json['non_veg']),
      tiffinCancelDaysInAdvance:
          _asInt(json['tiffin_cancel_days_in_advance']) ?? 0,
      zoneWiseTopic: _nonEmpty(json['zone_wise_topic']),
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'name': name,
        if (phone != null) 'phone': phone,
        if (email != null) 'email': email,
        if (address != null) 'address': address,
        if (logo != null) 'logo': logo,
        if (coverPhoto != null) 'cover_photo': coverPhoto,
        'active': active,
        'status': status,
        'tiffin_service': tiffinService,
        'reviews_section': reviewsSection,
        'self_delivery_system': selfDeliverySystem,
        'food_section': foodSection,
        'schedule_order': scheduleOrder,
        'delivery': delivery,
        'take_away': takeAway,
        'veg': veg,
        'non_veg': nonVeg,
        'tiffin_cancel_days_in_advance': tiffinCancelDaysInAdvance,
        if (zoneWiseTopic != null) 'zone_wise_topic': zoneWiseTopic,
      };
}

/// Kitchen settings returned by `GET /api/v1/kitchen/me`.
class KitchenSettings {
  const KitchenSettings({
    this.orderConfirmationModel,
    this.orderDeliveryVerification = false,
    this.canceledByRestaurant = false,
  });

  final String? orderConfirmationModel;
  final bool orderDeliveryVerification;
  final bool canceledByRestaurant;

  factory KitchenSettings.fromJson(Map<String, dynamic> json) {
    return KitchenSettings(
      orderConfirmationModel: _nonEmpty(json['order_confirmation_model']),
      orderDeliveryVerification: _asBool(json['order_delivery_verification']),
      canceledByRestaurant: _asBool(json['canceled_by_restaurant']),
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        if (orderConfirmationModel != null)
          'order_confirmation_model': orderConfirmationModel,
        'order_delivery_verification': orderDeliveryVerification,
        'canceled_by_restaurant': canceledByRestaurant,
      };
}

/// Full response model for `GET /api/v1/kitchen/me`.
class KitchenMeResponse {
  const KitchenMeResponse({
    this.user,
    this.userType,
    this.userImage,
    this.modules = const <String>[],
    this.restaurant,
    this.settings,
    this.baseUrls = const <String, String>{},
  });

  final KitchenUser? user;
  final String? userType;
  final String? userImage;
  final List<String> modules;
  final KitchenRestaurantInfo? restaurant;
  final KitchenSettings? settings;
  final Map<String, String> baseUrls;

  factory KitchenMeResponse.fromJson(dynamic json) {
    final map = json is Map<String, dynamic>
        ? json
        : Map<String, dynamic>.from(json as Map);
    final data = map['data'] is Map
        ? Map<String, dynamic>.from(map['data'] as Map)
        : map;

    final userMap = data['user'] is Map
        ? Map<String, dynamic>.from(data['user'] as Map)
        : null;
    final restaurantMap = data['restaurant'] is Map
        ? Map<String, dynamic>.from(data['restaurant'] as Map)
        : null;
    final settingsMap = data['settings'] is Map
        ? Map<String, dynamic>.from(data['settings'] as Map)
        : null;
    final baseUrlsMap = data['base_urls'] is Map
        ? Map<String, dynamic>.from(data['base_urls'] as Map)
        : null;

    final parsedUser =
        data.containsKey('user') ? KitchenUser.fromJson(data) : null;

    final rawModules = data['modules'];
    final modules = rawModules is List
        ? rawModules
            .map((e) => e.toString().trim())
            .where((e) => e.isNotEmpty)
            .toList()
        : const <String>[];

    final parsedBaseUrls = <String, String>{};
    baseUrlsMap?.forEach((key, value) {
      final cleaned = _nonEmpty(value);
      if (cleaned != null) {
        parsedBaseUrls[key] = cleaned.replaceAll(RegExp(r'/+$'), '');
      }
    });

    return KitchenMeResponse(
      user: parsedUser,
      userType: _nonEmpty(userMap?['user_type'] ?? data['user_type']),
      userImage: _nonEmpty(userMap?['image']),
      modules: modules,
      restaurant: restaurantMap != null
          ? KitchenRestaurantInfo.fromJson(restaurantMap)
          : null,
      settings:
          settingsMap != null ? KitchenSettings.fromJson(settingsMap) : null,
      baseUrls: parsedBaseUrls,
    );
  }
}

String? _nonEmpty(dynamic v) {
  if (v == null) return null;
  final s = v.toString().trim();
  if (s.isEmpty || s == 'null') return null;
  return s;
}

bool _asBool(dynamic v) =>
    v == true || v == 1 || v == '1' || v?.toString().toLowerCase() == 'true';

int? _asInt(dynamic v) {
  if (v is int) return v;
  if (v is num) return v.toInt();
  if (v is String) return int.tryParse(v);
  return null;
}
