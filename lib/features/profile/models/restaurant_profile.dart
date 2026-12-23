import 'package:flutter/material.dart';

import 'package:burrfy_kitchen/core/utils/helpers/image_url_helper.dart';
import 'profile_api_models.dart';

class KitchenSchedule {
  const KitchenSchedule({
    required this.day,
    required this.openingTime,
    required this.closingTime,
  });

  /// API day index: 0 = Sunday, 1 = Monday ... 6 = Saturday.
  final int day;
  final TimeOfDay openingTime;
  final TimeOfDay closingTime;

  /// ISO weekday: 1 = Monday ... 7 = Sunday.
  int get isoDay => day == 0 ? 7 : day;

  factory KitchenSchedule.fromJson(Map<String, dynamic> json) {
    return KitchenSchedule(
      day: _asInt(json['day']) ?? 1,
      openingTime: _parseTimeOfDay((json['opening_time'] ?? '09:00').toString()),
      closingTime: _parseTimeOfDay((json['closing_time'] ?? '21:00').toString()),
    );
  }

  static int? _asInt(dynamic v) {
    if (v is int) return v;
    if (v is num) return v.toInt();
    if (v is String) return int.tryParse(v);
    return null;
  }

  static TimeOfDay _parseTimeOfDay(String raw) {
    final parts = raw.split(':');
    final h = parts.isNotEmpty ? int.tryParse(parts[0]) ?? 9 : 9;
    final m = parts.length > 1 ? int.tryParse(parts[1]) ?? 0 : 0;
    return TimeOfDay(hour: h.clamp(0, 23), minute: m.clamp(0, 59));
  }
}

class RestaurantProfile {
  const RestaurantProfile({
    required this.id,
    required this.name,
    required this.ownerName,
    required this.phone,
    required this.email,
    required this.address,
    required this.openTime,
    required this.closeTime,
    required this.workingDays,
    required this.avgPrepMinutes,
    required this.isOpen,
    this.logoVariant = 0,
    this.coverVariant = 0,
    this.logoUrl,
    this.coverPhotoUrl,
    this.restaurantPhone,
    this.restaurantEmail,
    this.zoneName,
    this.deliveryTime,
    this.minimumOrder = 0,
    this.deliveryCharge = 0,
    this.commission = 0,
    this.tax = 0,
    this.avgRating = 0,
    this.ratingCount = 0,
    this.delivery = false,
    this.takeAway = false,
    this.scheduleOrder = false,
    this.tiffinService = false,
    this.veg = false,
    this.nonVeg = false,
    this.freeDelivery = false,
    this.selfDeliverySystem = false,
    this.schedules = const <KitchenSchedule>[],
    this.orderCount = 0,
    this.todaysOrderCount = 0,
    this.thisWeekOrderCount = 0,
    this.thisMonthOrderCount = 0,
    this.memberSinceDays = 0,
    this.cashInHands = 0,
    this.balance = 0,
    this.totalEarning = 0,
    this.todaysEarning = 0,
    this.thisWeekEarning = 0,
    this.thisMonthEarning = 0,
    this.bankName,
    this.branch,
    this.holderName,
    this.accountNo,
    this.ifscCode,
    this.foodLicenceNo,
    this.gstNo,
    this.aadharNumber,
    this.hasAadharNumber = false,
    this.foodLicenseDocumentUrl,
    this.aadharFrontImageUrl,
    this.aadharBackImageUrl,
    this.userType,
    this.role,
    this.modules = const <String>[],
  });

  final String id;
  final String name;
  final String ownerName;
  final String phone;
  final String email;
  final String address;
  final TimeOfDay openTime;
  final TimeOfDay closeTime;

  /// ISO weekdays: 1 = Monday ... 7 = Sunday.
  final List<int> workingDays;
  final int avgPrepMinutes;
  final bool isOpen;
  final int logoVariant;
  final int coverVariant;

  final String? logoUrl;
  final String? coverPhotoUrl;
  final String? restaurantPhone;
  final String? restaurantEmail;
  final String? zoneName;
  final String? deliveryTime;
  final double minimumOrder;
  final double deliveryCharge;
  final double commission;
  final double tax;
  final double avgRating;
  final int ratingCount;
  final bool delivery;
  final bool takeAway;
  final bool scheduleOrder;
  final bool tiffinService;
  final bool veg;
  final bool nonVeg;
  final bool freeDelivery;
  final bool selfDeliverySystem;
  final List<KitchenSchedule> schedules;

  final int orderCount;
  final int todaysOrderCount;
  final int thisWeekOrderCount;
  final int thisMonthOrderCount;
  final int memberSinceDays;
  final double cashInHands;
  final double balance;
  final double totalEarning;
  final double todaysEarning;
  final double thisWeekEarning;
  final double thisMonthEarning;

  final String? bankName;
  final String? branch;
  final String? holderName;
  final String? accountNo;
  final String? ifscCode;

  final String? foodLicenceNo;
  final String? gstNo;
  final String? aadharNumber;
  final bool hasAadharNumber;
  final String? foodLicenseDocumentUrl;
  final String? aadharFrontImageUrl;
  final String? aadharBackImageUrl;
  final String? userType;
  final String? role;
  final List<String> modules;

  static const dayLabels = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  RestaurantProfile copyWith({
    String? name,
    String? ownerName,
    String? phone,
    String? email,
    String? address,
    TimeOfDay? openTime,
    TimeOfDay? closeTime,
    List<int>? workingDays,
    int? avgPrepMinutes,
    bool? isOpen,
    int? logoVariant,
    int? coverVariant,
    String? logoUrl,
    String? coverPhotoUrl,
  }) =>
      RestaurantProfile(
        id: id,
        name: name ?? this.name,
        ownerName: ownerName ?? this.ownerName,
        phone: phone ?? this.phone,
        email: email ?? this.email,
        address: address ?? this.address,
        openTime: openTime ?? this.openTime,
        closeTime: closeTime ?? this.closeTime,
        workingDays: workingDays ?? this.workingDays,
        avgPrepMinutes: avgPrepMinutes ?? this.avgPrepMinutes,
        isOpen: isOpen ?? this.isOpen,
        logoVariant: logoVariant ?? this.logoVariant,
        coverVariant: coverVariant ?? this.coverVariant,
        logoUrl: logoUrl ?? this.logoUrl,
        coverPhotoUrl: coverPhotoUrl ?? this.coverPhotoUrl,
        restaurantPhone: restaurantPhone,
        restaurantEmail: restaurantEmail,
        zoneName: zoneName,
        deliveryTime: deliveryTime,
        minimumOrder: minimumOrder,
        deliveryCharge: deliveryCharge,
        commission: commission,
        tax: tax,
        avgRating: avgRating,
        ratingCount: ratingCount,
        delivery: delivery,
        takeAway: takeAway,
        scheduleOrder: scheduleOrder,
        tiffinService: tiffinService,
        veg: veg,
        nonVeg: nonVeg,
        freeDelivery: freeDelivery,
        selfDeliverySystem: selfDeliverySystem,
        schedules: schedules,
        orderCount: orderCount,
        todaysOrderCount: todaysOrderCount,
        thisWeekOrderCount: thisWeekOrderCount,
        thisMonthOrderCount: thisMonthOrderCount,
        memberSinceDays: memberSinceDays,
        cashInHands: cashInHands,
        balance: balance,
        totalEarning: totalEarning,
        todaysEarning: todaysEarning,
        thisWeekEarning: thisWeekEarning,
        thisMonthEarning: thisMonthEarning,
        bankName: bankName,
        branch: branch,
        holderName: holderName,
        accountNo: accountNo,
        ifscCode: ifscCode,
        foodLicenceNo: foodLicenceNo,
        gstNo: gstNo,
        aadharNumber: aadharNumber,
        hasAadharNumber: hasAadharNumber,
        foodLicenseDocumentUrl: foodLicenseDocumentUrl,
        aadharFrontImageUrl: aadharFrontImageUrl,
        aadharBackImageUrl: aadharBackImageUrl,
        userType: userType,
        role: role,
        modules: modules,
      );

  factory RestaurantProfile.fromShop(ShopProfileModel shop) => RestaurantProfile(
        id: shop.id,
        name: shop.name.isNotEmpty ? shop.name : 'Kitchen',
        ownerName: 'Owner',
        phone: shop.contact,
        email: shop.email ?? '',
        address: shop.address,
        openTime: const TimeOfDay(hour: 9, minute: 0),
        closeTime: const TimeOfDay(hour: 21, minute: 0),
        workingDays: const [1, 2, 3, 4, 5, 6, 7],
        avgPrepMinutes: 25,
        isOpen: true,
        logoUrl: shop.logoUrl,
        coverPhotoUrl: shop.coverPhotoUrl,
        restaurantPhone: shop.contact,
        restaurantEmail: shop.email,
        commission: shop.adminCommission,
        tax: shop.tax,
        foodLicenceNo: shop.foodLicenceNo,
        gstNo: shop.gstNo,
        aadharNumber: shop.aadharNumber,
        hasAadharNumber: shop.hasAadharNumber,
        foodLicenseDocumentUrl: shop.foodLicenseDocumentUrl,
        aadharFrontImageUrl: shop.aadharFrontImageUrl,
        aadharBackImageUrl: shop.aadharBackImageUrl,
      );

  RestaurantProfile mergeShop(ShopProfileModel shop) => RestaurantProfile(
        id: shop.id.isNotEmpty ? shop.id : id,
        name: shop.name.isNotEmpty ? shop.name : name,
        ownerName: ownerName,
        phone: shop.contact.isNotEmpty ? shop.contact : phone,
        email: email.isNotEmpty ? email : (shop.email ?? ''),
        address: shop.address.isNotEmpty ? shop.address : address,
        openTime: openTime,
        closeTime: closeTime,
        workingDays: workingDays,
        avgPrepMinutes: avgPrepMinutes,
        isOpen: isOpen,
        logoVariant: logoVariant,
        coverVariant: coverVariant,
        logoUrl: shop.logoUrl ?? logoUrl,
        coverPhotoUrl: shop.coverPhotoUrl ?? coverPhotoUrl,
        restaurantPhone: shop.contact.isNotEmpty ? shop.contact : restaurantPhone,
        restaurantEmail: shop.email ?? restaurantEmail,
        zoneName: zoneName,
        deliveryTime: deliveryTime,
        minimumOrder: minimumOrder,
        deliveryCharge: deliveryCharge,
        commission: shop.adminCommission > 0 ? shop.adminCommission : commission,
        tax: shop.tax,
        avgRating: avgRating,
        ratingCount: ratingCount,
        delivery: delivery,
        takeAway: takeAway,
        scheduleOrder: scheduleOrder,
        tiffinService: tiffinService,
        veg: veg,
        nonVeg: nonVeg,
        freeDelivery: freeDelivery,
        selfDeliverySystem: selfDeliverySystem,
        schedules: schedules,
        orderCount: orderCount,
        todaysOrderCount: todaysOrderCount,
        thisWeekOrderCount: thisWeekOrderCount,
        thisMonthOrderCount: thisMonthOrderCount,
        memberSinceDays: memberSinceDays,
        cashInHands: cashInHands,
        balance: balance,
        totalEarning: totalEarning,
        todaysEarning: todaysEarning,
        thisWeekEarning: thisWeekEarning,
        thisMonthEarning: thisMonthEarning,
        bankName: bankName,
        branch: branch,
        holderName: holderName,
        accountNo: accountNo,
        ifscCode: ifscCode,
        foodLicenceNo: shop.foodLicenceNo ?? foodLicenceNo,
        gstNo: shop.gstNo ?? gstNo,
        aadharNumber: shop.aadharNumber ?? aadharNumber,
        hasAadharNumber: shop.hasAadharNumber || hasAadharNumber,
        foodLicenseDocumentUrl:
            shop.foodLicenseDocumentUrl ?? foodLicenseDocumentUrl,
        aadharFrontImageUrl: shop.aadharFrontImageUrl ?? aadharFrontImageUrl,
        aadharBackImageUrl: shop.aadharBackImageUrl ?? aadharBackImageUrl,
        userType: userType,
        role: role,
        modules: modules,
      );

  factory RestaurantProfile.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map
        ? Map<String, dynamic>.from(json['data'] as Map)
        : json;
    final restaurant = data['restaurants'] is Map
        ? Map<String, dynamic>.from(data['restaurants'] as Map)
        : data['restaurant'] is Map
            ? Map<String, dynamic>.from(data['restaurant'] as Map)
            : data;
    final owner = data['vendor'] is Map
        ? Map<String, dynamic>.from(data['vendor'] as Map)
        : data['owner'] is Map
            ? Map<String, dynamic>.from(data['owner'] as Map)
            : data;

    final ownerFullName =
        '${owner['f_name'] ?? ''} ${owner['l_name'] ?? ''}'.trim();

    final parsedSchedules = <KitchenSchedule>[
      if (restaurant['schedules'] is List)
        for (final item in restaurant['schedules'] as List)
          if (item is Map)
            KitchenSchedule.fromJson(Map<String, dynamic>.from(item)),
    ];

    final rawOpen = restaurant['opening_time']?.toString();
    final rawClose =
        (restaurant['closeing_time'] ?? restaurant['closing_time'])?.toString();

    final openTime = (rawOpen != null && rawOpen.trim().isNotEmpty && rawOpen != 'null')
        ? _parseTimeOfDay(rawOpen)
        : (parsedSchedules.isNotEmpty
            ? parsedSchedules.first.openingTime
            : const TimeOfDay(hour: 9, minute: 0));

    final closeTime = (rawClose != null && rawClose.trim().isNotEmpty && rawClose != 'null')
        ? _parseTimeOfDay(rawClose)
        : (parsedSchedules.isNotEmpty
            ? parsedSchedules.first.closingTime
            : const TimeOfDay(hour: 21, minute: 0));

    final offDays = _parseOffDays(restaurant['off_day']);
    final workingDays = parsedSchedules.isNotEmpty
        ? (parsedSchedules
            .map((s) => s.isoDay)
            .where((d) => !offDays.contains(d))
            .toSet()
            .toList()
          ..sort())
        : _parseWorkingDays(restaurant['off_day']);

    final deliveryTimeStr = _nonEmpty(restaurant['delivery_time']);
    final avgPrep = _asInt(restaurant['avg_prep_minutes']) ??
        _parsePrepMinutes(deliveryTimeStr) ??
        25;

    final zone = restaurant['zone'] is Map
        ? Map<String, dynamic>.from(restaurant['zone'] as Map)
        : null;

    final modulesList = <String>[
      if (data['modules'] is List)
        for (final m in data['modules'] as List)
          if (m != null && m.toString().trim().isNotEmpty) m.toString(),
    ];

    return RestaurantProfile(
      id: (restaurant['id'] ?? data['id'] ?? '').toString(),
      name: (restaurant['name'] ?? data['name'] ?? 'Kitchen').toString(),
      ownerName: ownerFullName.isNotEmpty
          ? ownerFullName
          : (data['owner_name'] ?? 'Owner').toString(),
      phone: (owner['phone'] ?? restaurant['phone'] ?? '').toString(),
      email: (owner['email'] ?? restaurant['email'] ?? '').toString(),
      address: (restaurant['address'] ?? data['address'] ?? '').toString(),
      openTime: openTime,
      closeTime: closeTime,
      workingDays: workingDays,
      avgPrepMinutes: avgPrep,
      isOpen: _asBool(restaurant['active']) || _asBool(restaurant['is_open']),
      logoUrl: ImageUrlHelper.restaurant(
        _nonEmpty(restaurant['logo']) ?? _nonEmpty(data['image']),
      ),
      coverPhotoUrl: ImageUrlHelper.restaurantCover(
        _nonEmpty(restaurant['cover_photo']) ?? _nonEmpty(data['cover_photo']),
      ),
      restaurantPhone: _nonEmpty(restaurant['phone']),
      restaurantEmail: _nonEmpty(restaurant['email']),
      zoneName: _nonEmpty(zone?['name']),
      deliveryTime: deliveryTimeStr,
      minimumOrder: _asDouble(restaurant['minimum_order']),
      deliveryCharge: _asDouble(restaurant['delivery_charge']),
      commission: _asDouble(restaurant['comission'] ?? restaurant['commission']),
      tax: _asDouble(restaurant['tax']),
      avgRating: _asDouble(restaurant['avg_rating']),
      ratingCount: _asInt(
            restaurant['rating_count '] ?? restaurant['rating_count'],
          ) ??
          0,
      delivery: _asBool(restaurant['delivery']),
      takeAway: _asBool(restaurant['take_away']),
      scheduleOrder: _asBool(restaurant['schedule_order']),
      tiffinService: _asBool(restaurant['tiffin_service']),
      veg: _asBool(restaurant['veg']),
      nonVeg: _asBool(restaurant['non_veg']),
      freeDelivery: _asBool(restaurant['free_delivery']),
      selfDeliverySystem: _asBool(restaurant['self_delivery_system']),
      schedules: parsedSchedules,
      orderCount: _asInt(data['order_count'] ?? restaurant['total_order']) ?? 0,
      todaysOrderCount: _asInt(data['todays_order_count']) ?? 0,
      thisWeekOrderCount: _asInt(data['this_week_order_count']) ?? 0,
      thisMonthOrderCount: _asInt(data['this_month_order_count']) ?? 0,
      memberSinceDays: _asInt(data['member_since_days']) ?? 0,
      cashInHands: _asDouble(data['cash_in_hands']),
      balance: _asDouble(data['balance']),
      totalEarning: _asDouble(data['total_earning']),
      todaysEarning: _asDouble(data['todays_earning']),
      thisWeekEarning: _asDouble(data['this_week_earning']),
      thisMonthEarning: _asDouble(data['this_month_earning']),
      bankName: _nonEmpty(data['bank_name']),
      branch: _nonEmpty(data['branch']),
      holderName: _nonEmpty(data['holder_name']),
      accountNo: _nonEmpty(data['account_no']),
      ifscCode: _nonEmpty(data['ifsc_code']),
      foodLicenceNo: _nonEmpty(restaurant['food_licence_no']),
      gstNo: _nonEmpty(restaurant['gst_no']),
      aadharNumber: _nonEmpty(restaurant['aadhar_number']),
      userType: _nonEmpty(data['user_type']),
      role: _nonEmpty(data['role']),
      modules: modulesList,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'name': name,
        'owner_name': ownerName,
        'phone': phone,
        'email': email,
        'address': address,
        'opening_time': _formatTime(openTime),
        'closeing_time': _formatTime(closeTime),
        'working_days': workingDays,
        'avg_prep_minutes': avgPrepMinutes,
        'active': isOpen,
      };

  static TimeOfDay _parseTimeOfDay(String raw) {
    final parts = raw.split(':');
    final h = parts.isNotEmpty ? int.tryParse(parts[0]) ?? 9 : 9;
    final m = parts.length > 1 ? int.tryParse(parts[1]) ?? 0 : 0;
    return TimeOfDay(hour: h.clamp(0, 23), minute: m.clamp(0, 59));
  }

  static String _formatTime(TimeOfDay t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  static Set<int> _parseOffDays(dynamic offDay) {
    if (offDay == null || offDay.toString().trim().isEmpty) {
      return const <int>{};
    }
    return offDay
        .toString()
        .split(',')
        .map((e) => int.tryParse(e.trim()))
        .whereType<int>()
        .toSet();
  }

  static List<int> _parseWorkingDays(dynamic offDay) {
    final offSet = _parseOffDays(offDay);
    return [for (var d = 1; d <= 7; d++) if (!offSet.contains(d)) d];
  }

  static int? _parsePrepMinutes(String? deliveryTime) {
    if (deliveryTime == null) return null;
    final match = RegExp(r'\d+').firstMatch(deliveryTime);
    return match != null ? int.tryParse(match.group(0)!) : null;
  }

  static String? _nonEmpty(dynamic v) {
    if (v == null) return null;
    final s = v.toString().trim();
    if (s.isEmpty || s == 'null') return null;
    return s;
  }

  static bool _asBool(dynamic v) => v == true || v == 1 || v == '1';

  static int? _asInt(dynamic v) {
    if (v is int) return v;
    if (v is num) return v.toInt();
    if (v is String) return int.tryParse(v);
    return null;
  }

  static double _asDouble(dynamic v) {
    if (v is num) return v.toDouble();
    if (v is String) return double.tryParse(v) ?? 0;
    return 0;
  }
}
