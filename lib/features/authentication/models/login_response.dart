import 'kitchen_user.dart';

/// Response model for `POST /api/v1/kitchen/auth/login`.
class LoginResponse {
  const LoginResponse({
    required this.token,
    this.tokenType = 'Bearer',
    this.expiresAt,
    this.user,
    this.userType,
    this.role,
    this.modules = const <String>[],
    this.restaurantId,
    this.zoneWiseTopic,
    this.message,
  });

  final String token;
  final String tokenType;
  final DateTime? expiresAt;
  final KitchenUser? user;
  final String? userType;
  final String? role;
  final List<String> modules;
  final String? restaurantId;
  final String? zoneWiseTopic;
  final String? message;

  factory LoginResponse.fromJson(dynamic json) {
    final map = json is Map<String, dynamic>
        ? json
        : Map<String, dynamic>.from(json as Map);
    final data = map['data'] is Map
        ? Map<String, dynamic>.from(map['data'] as Map)
        : map;

    final rawToken = (data['token'] ??
            data['access_token'] ??
            map['token'] ??
            map['access_token'] ??
            '')
        .toString();

    DateTime? expiresAt;
    final rawExpiry = data['expires_at'] ?? map['expires_at'];
    if (rawExpiry is String && rawExpiry.isNotEmpty) {
      expiresAt = DateTime.tryParse(rawExpiry);
    } else if (data['expires_in'] is num) {
      expiresAt = DateTime.now()
          .toUtc()
          .add(Duration(seconds: (data['expires_in'] as num).toInt()));
    }

    final rawUser = data['user'] ?? data['vendor'] ?? data['employee'];
    final parsedUser = rawUser is Map
        ? KitchenUser.fromJson(Map<String, dynamic>.from(rawUser))
        : null;

    final rawModules = data['modules'] ?? map['modules'];
    final modules = rawModules is List
        ? rawModules.map((e) => e.toString()).toList()
        : const <String>[];

    final rawRestaurantId =
        data['restaurant_id'] ?? map['restaurant_id'] ?? parsedUser?.restaurantId;

    return LoginResponse(
      token: rawToken,
      tokenType: (data['token_type'] ?? 'Bearer').toString(),
      expiresAt: expiresAt,
      user: parsedUser,
      userType: (data['user_type'] ?? map['user_type'])?.toString(),
      role: (data['role'] ?? map['role'] ?? parsedUser?.role)?.toString(),
      modules: modules,
      restaurantId: rawRestaurantId?.toString(),
      zoneWiseTopic:
          (data['zone_wise_topic'] ?? map['zone_wise_topic'])?.toString(),
      message: map['message']?.toString(),
    );
  }
}
