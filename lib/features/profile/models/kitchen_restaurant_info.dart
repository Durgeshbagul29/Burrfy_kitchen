import 'package:flutter/material.dart';

import 'package:burrfy_kitchen/core/utils/helpers/image_url_helper.dart';
import 'kitchen_profile_parsers.dart';
import 'kitchen_schedule.dart';

/// Nested `restaurants` object inside `GET /api/v1/kitchen/profile`.
class KitchenRestaurantInfo {
  const KitchenRestaurantInfo({
    required this.id,
    required this.name,
    required this.phone,
    required this.email,
    this.logoUrl,
    this.coverPhotoUrl,
    this.address,
    this.zoneName,
    this.minimumOrder = 0,
    this.commission = 0,
    this.tax = 0,
    this.deliveryCharge = 0,
    this.deliveryTime,
    this.status = 0,
    this.active = false,
    this.scheduleOrder = false,
    this.freeDelivery = false,
    this.delivery = false,
    this.takeAway = false,
    this.foodSection = false,
    this.reviewsSection = false,
    this.selfDeliverySystem = false,
    this.posSystem = false,
    this.veg = false,
    this.nonVeg = false,
    this.orderCount = 0,
    this.totalOrder = 0,
    this.foodLicenceNo,
    this.aadharNumber,
    this.gstNo,
    this.gstStatus = false,
    this.gstCode,
    this.tiffinService = false,
    this.tiffinCancelDaysInAdvance = 0,
    this.tiffinOffDay,
    this.availableTimeStarts,
    this.availableTimeEnds,
    this.avgRating = 0,
    this.ratingCount = 0,
    this.offDay,
    this.schedules = const <KitchenSchedule>[],
    this.createdAt,
    this.updatedAt,
  });

  final int id;
  final String name;
  final String phone;
  final String email;
  final String? logoUrl;
  final String? coverPhotoUrl;
  final String? address;
  final String? zoneName;

  final double minimumOrder;
  final double commission;
  final double tax;
  final double deliveryCharge;
  final String? deliveryTime;

  final int status;
  final bool active;
  final bool scheduleOrder;
  final bool freeDelivery;
  final bool delivery;
  final bool takeAway;
  final bool foodSection;
  final bool reviewsSection;
  final bool selfDeliverySystem;
  final bool posSystem;
  final bool veg;
  final bool nonVeg;

  final int orderCount;
  final int totalOrder;

  final String? foodLicenceNo;
  final String? aadharNumber;
  final String? gstNo;
  final bool gstStatus;
  final String? gstCode;

  final bool tiffinService;
  final int tiffinCancelDaysInAdvance;
  /// `0` = Sunday ... `6` = Saturday, or `null` = no off day (delivers all 7 days).
  final int? tiffinOffDay;

  final TimeOfDay? availableTimeStarts;
  final TimeOfDay? availableTimeEnds;

  final double avgRating;
  final int ratingCount;
  final String? offDay;
  final List<KitchenSchedule> schedules;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  bool get isAccountActive => status == 1;

  List<KitchenSchedule> get sortedSchedules {
    final copy = List<KitchenSchedule>.from(schedules);
    copy.sort((a, b) => a.isoDay.compareTo(b.isoDay));
    return copy;
  }

  factory KitchenRestaurantInfo.fromJson(
    Map<String, dynamic> json, {
    String? restaurantImageBase,
    String? coverImageBase,
  }) {
    final rawLogo = nonEmptyString(json['logo']);
    final rawCover = nonEmptyString(json['cover_photo']);

    final logoUrl = resolveProfileUrl(rawLogo, restaurantImageBase) ??
        ImageUrlHelper.restaurant(rawLogo);
    final coverUrl = resolveProfileUrl(rawCover, coverImageBase) ??
        ImageUrlHelper.restaurantCover(rawCover);

    final zone = json['zone'] is Map
        ? Map<String, dynamic>.from(json['zone'] as Map)
        : null;

    final schedules = <KitchenSchedule>[
      if (json['schedules'] is List)
        for (final item in json['schedules'] as List)
          if (item is Map)
            KitchenSchedule.fromJson(Map<String, dynamic>.from(item)),
    ];

    return KitchenRestaurantInfo(
      id: parseInt(json['id']) ?? 0,
      name: (json['name'] ?? 'Kitchen').toString().trim(),
      phone: (json['phone'] ?? '').toString().trim(),
      email: (json['email'] ?? '').toString().trim(),
      logoUrl: logoUrl,
      coverPhotoUrl: coverUrl,
      address: nonEmptyString(json['address']),
      zoneName: nonEmptyString(zone?['name']),
      minimumOrder: parseDouble(json['minimum_order']),
      commission: parseDouble(json['comission'] ?? json['commission']),
      tax: parseDouble(json['tax']),
      deliveryCharge: parseDouble(json['delivery_charge']),
      deliveryTime: nonEmptyString(json['delivery_time']),
      status: parseInt(json['status']) ?? 0,
      active: parseBool(json['active']),
      scheduleOrder: parseBool(json['schedule_order']),
      freeDelivery: parseBool(json['free_delivery']),
      delivery: parseBool(json['delivery']),
      takeAway: parseBool(json['take_away']),
      foodSection: parseBool(json['food_section']),
      reviewsSection: parseBool(json['reviews_section']),
      selfDeliverySystem: parseBool(json['self_delivery_system']),
      posSystem: parseBool(json['pos_system']),
      veg: parseBool(json['veg']),
      nonVeg: parseBool(json['non_veg']),
      orderCount: parseInt(json['order_count']) ?? 0,
      totalOrder: parseInt(json['total_order']) ?? 0,
      foodLicenceNo: nonEmptyString(json['food_licence_no']),
      aadharNumber: nonEmptyString(json['aadhar_number']),
      gstNo: nonEmptyString(json['gst_no']),
      gstStatus: parseBool(json['gst_status']),
      gstCode: nonEmptyString(json['gst_code']),
      tiffinService: parseBool(json['tiffin_service']),
      tiffinCancelDaysInAdvance:
          parseInt(json['tiffin_cancel_days_in_advance']) ?? 0,
      tiffinOffDay: parseInt(json['tiffin_off_day']),
      availableTimeStarts: parseTimeOfDayOrNull(json['available_time_starts']),
      availableTimeEnds: parseTimeOfDayOrNull(json['available_time_ends']),
      avgRating: parseDouble(json['avg_rating']),
      ratingCount: parseInt(json['rating_count '] ?? json['rating_count']) ?? 0,
      offDay: nonEmptyString(json['off_day']),
      schedules: schedules,
      createdAt: parseDateTime(json['created_at']),
      updatedAt: parseDateTime(json['updated_at']),
    );
  }
}
