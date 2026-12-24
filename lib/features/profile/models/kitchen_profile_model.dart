import 'package:burrfy_kitchen/core/utils/helpers/image_url_helper.dart';
import 'kitchen_profile_parsers.dart';
import 'kitchen_restaurant_info.dart';

/// Full response model for `GET /api/v1/kitchen/profile`.
///
/// Note: `base_urls` from the API payload are used internally only to resolve
/// image URLs (vendor avatar, kitchen logo, cover photo) and are never exposed
/// for display in the UI.
class KitchenProfileModel {
  const KitchenProfileModel({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.phone,
    required this.email,
    this.avatarUrl,
    this.coverPhotoUrl,
    this.bankName,
    this.branch,
    this.holderName,
    this.accountNo,
    this.ifscCode,
    required this.status,
    this.createdAt,
    this.updatedAt,
    this.userType,
    this.role,
    this.modules = const <String>[],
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
    this.restaurant,
  });

  final int id;
  final String firstName;
  final String lastName;
  final String phone;
  final String email;
  final String? avatarUrl;
  final String? coverPhotoUrl;

  final String? bankName;
  final String? branch;
  final String? holderName;
  final String? accountNo;
  final String? ifscCode;

  final int status;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String? userType;
  final String? role;
  final List<String> modules;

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

  final KitchenRestaurantInfo? restaurant;

  String get fullName {
    final name = '$firstName $lastName'.trim();
    return name.isNotEmpty ? name : 'Kitchen Owner';
  }

  bool get isActive => status == 1;

  bool get hasBankInfo =>
      (bankName != null && bankName!.isNotEmpty) ||
      (accountNo != null && accountNo!.isNotEmpty) ||
      (ifscCode != null && ifscCode!.isNotEmpty) ||
      (holderName != null && holderName!.isNotEmpty);

  String get displayRole {
    final raw = (role ?? userType ?? '').trim();
    if (raw.isEmpty) return 'Owner';
    return raw
        .split(RegExp(r'[_\s-]+'))
        .where((w) => w.isNotEmpty)
        .map((w) => '${w[0].toUpperCase()}${w.substring(1).toLowerCase()}')
        .join(' ');
  }

  factory KitchenProfileModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map
        ? Map<String, dynamic>.from(json['data'] as Map)
        : json;

    final baseUrls = data['base_urls'] is Map
        ? Map<String, dynamic>.from(data['base_urls'] as Map)
        : const <String, dynamic>{};

    final rawImage = nonEmptyString(data['image']);
    final rawCover = nonEmptyString(data['cover_photo']);

    final resolvedAvatar = resolveProfileUrl(
          rawImage,
          baseUrls['vendor_image_url']?.toString(),
        ) ??
        ImageUrlHelper.vendor(rawImage) ??
        ImageUrlHelper.restaurant(rawImage);

    final resolvedCover = resolveProfileUrl(
          rawCover,
          baseUrls['restaurant_cover_photo_url']?.toString(),
        ) ??
        ImageUrlHelper.restaurantCover(rawCover);

    final restaurantMap = data['restaurants'] is Map
        ? Map<String, dynamic>.from(data['restaurants'] as Map)
        : (data['restaurant'] is Map
            ? Map<String, dynamic>.from(data['restaurant'] as Map)
            : null);

    final modules = <String>[
      if (data['modules'] is List)
        for (final item in data['modules'] as List)
          if (nonEmptyString(item) != null) item.toString().trim(),
    ];

    return KitchenProfileModel(
      id: parseInt(data['id']) ?? 0,
      firstName: (data['f_name'] ?? '').toString().trim(),
      lastName: (data['l_name'] ?? '').toString().trim(),
      phone: (data['phone'] ?? '').toString().trim(),
      email: (data['email'] ?? '').toString().trim(),
      avatarUrl: resolvedAvatar,
      coverPhotoUrl: resolvedCover,
      bankName: nonEmptyString(data['bank_name']),
      branch: nonEmptyString(data['branch']),
      holderName: nonEmptyString(data['holder_name']),
      accountNo: nonEmptyString(data['account_no']),
      ifscCode: nonEmptyString(data['ifsc_code']),
      status: parseInt(data['status']) ?? 0,
      createdAt: parseDateTime(data['created_at']),
      updatedAt: parseDateTime(data['updated_at']),
      userType: nonEmptyString(data['user_type']),
      role: nonEmptyString(data['role']),
      modules: modules,
      orderCount: parseInt(data['order_count']) ?? 0,
      todaysOrderCount: parseInt(data['todays_order_count']) ?? 0,
      thisWeekOrderCount: parseInt(data['this_week_order_count']) ?? 0,
      thisMonthOrderCount: parseInt(data['this_month_order_count']) ?? 0,
      memberSinceDays: parseInt(data['member_since_days']) ?? 0,
      cashInHands: parseDouble(data['cash_in_hands']),
      balance: parseDouble(data['balance']),
      totalEarning: parseDouble(data['total_earning']),
      todaysEarning: parseDouble(data['todays_earning']),
      thisWeekEarning: parseDouble(data['this_week_earning']),
      thisMonthEarning: parseDouble(data['this_month_earning']),
      restaurant: restaurantMap != null
          ? KitchenRestaurantInfo.fromJson(
              restaurantMap,
              restaurantImageBase: baseUrls['restaurant_image_url']?.toString(),
              coverImageBase:
                  baseUrls['restaurant_cover_photo_url']?.toString(),
            )
          : null,
    );
  }
}
