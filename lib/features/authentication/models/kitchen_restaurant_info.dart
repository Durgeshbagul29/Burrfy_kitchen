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
    this.tiffinOffDay,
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
  /// `0` = Sunday ... `6` = Saturday, or `null` = no off day (delivers all 7 days).
  final int? tiffinOffDay;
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
      tiffinOffDay: _asInt(json['tiffin_off_day']),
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
        if (tiffinOffDay != null) 'tiffin_off_day': tiffinOffDay,
        if (zoneWiseTopic != null) 'zone_wise_topic': zoneWiseTopic,
      };

  static String? _nonEmpty(dynamic v) {
    if (v == null) return null;
    final s = v.toString().trim();
    if (s.isEmpty || s == 'null') return null;
    return s;
  }

  static bool _asBool(dynamic v) =>
      v == true || v == 1 || v == '1' || v?.toString().toLowerCase() == 'true';

  static int? _asInt(dynamic v) {
    if (v is int) return v;
    if (v is num) return v.toInt();
    if (v is String) return int.tryParse(v);
    return null;
  }
}
