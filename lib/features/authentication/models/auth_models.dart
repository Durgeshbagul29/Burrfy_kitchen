/// Request payload for `POST /api/v1/kitchen/auth/login`.
class LoginRequest {
  const LoginRequest({
    required this.email,
    required this.password,
    this.deviceId,
    this.deviceName,
    this.fcmToken,
  });

  final String email;
  final String password;
  final String? deviceId;
  final String? deviceName;
  final String? fcmToken;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'email': email,
        'password': password,
        if (deviceId != null) 'device_id': deviceId,
        if (deviceName != null) 'device_name': deviceName,
        if (fcmToken != null) 'fcm_token': fcmToken,
      };
}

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

/// Authenticated kitchen owner or employee model from `/me` or `/login`.
class KitchenUser {
  const KitchenUser({
    required this.id,
    required this.email,
    this.firstName,
    this.lastName,
    this.phone,
    this.role,
    this.restaurantId,
    this.restaurantName,
    this.permissions = const <String>[],
  });

  final String id;
  final String email;
  final String? firstName;
  final String? lastName;
  final String? phone;
  final String? role;
  final String? restaurantId;
  final String? restaurantName;
  final List<String> permissions;

  String get fullName =>
      [firstName, lastName].whereType<String>().where((s) => s.isNotEmpty).join(' ');

  factory KitchenUser.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map
        ? Map<String, dynamic>.from(json['data'] as Map)
        : json;
    final userMap = data['user'] is Map
        ? Map<String, dynamic>.from(data['user'] as Map)
        : data;
    final restaurantMap = data['restaurant'] is Map
        ? Map<String, dynamic>.from(data['restaurant'] as Map)
        : null;

    final rawPerms = userMap['permissions'] ?? data['permissions'];
    final permissions = rawPerms is List
        ? rawPerms.map((e) => e.toString()).toList()
        : const <String>[];

    return KitchenUser(
      id: (userMap['id'] ?? '').toString(),
      email: (userMap['email'] ?? '').toString(),
      firstName: userMap['f_name']?.toString() ?? userMap['first_name']?.toString(),
      lastName: userMap['l_name']?.toString() ?? userMap['last_name']?.toString(),
      phone: userMap['phone']?.toString(),
      role: userMap['role']?.toString(),
      restaurantId:
          (userMap['restaurant_id'] ?? restaurantMap?['id'])?.toString(),
      restaurantName: restaurantMap?['name']?.toString(),
      permissions: permissions,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'email': email,
        if (firstName != null) 'f_name': firstName,
        if (lastName != null) 'l_name': lastName,
        if (phone != null) 'phone': phone,
        if (role != null) 'role': role,
        if (restaurantId != null) 'restaurant_id': restaurantId,
        if (restaurantName != null) 'restaurant_name': restaurantName,
        'permissions': permissions,
      };
}

class ChangePasswordRequest {
  const ChangePasswordRequest({
    required this.currentPassword,
    required this.password,
    required this.confirmPassword,
  });

  final String currentPassword;
  final String password;
  final String confirmPassword;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'current_password': currentPassword,
        'password': password,
        'confirm_password': confirmPassword,
      };
}

class UpdateFcmTokenRequest {
  const UpdateFcmTokenRequest({
    required this.fcmToken,
    this.deviceId,
    this.deviceName,
  });

  final String fcmToken;
  final String? deviceId;
  final String? deviceName;

  Map<String, dynamic> toJson({bool vendorOnly = false}) => <String, dynamic>{
        'fcm_token': fcmToken,
        if (!vendorOnly && deviceId != null) 'device_id': deviceId,
        if (!vendorOnly && deviceName != null) 'device_name': deviceName,
      };
}

class ForgotPasswordRequest {
  const ForgotPasswordRequest({required this.email});

  final String email;

  Map<String, dynamic> toJson() => <String, dynamic>{'email': email};
}

class VerifyResetTokenRequest {
  const VerifyResetTokenRequest({
    required this.email,
    required this.resetToken,
  });

  final String email;
  final String resetToken;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'email': email,
        'reset_token': resetToken,
      };
}

class ResetPasswordRequest {
  const ResetPasswordRequest({
    required this.email,
    required this.resetToken,
    required this.password,
    required this.confirmPassword,
  });

  final String email;
  final String resetToken;
  final String password;
  final String confirmPassword;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'email': email,
        'reset_token': resetToken,
        'password': password,
        'confirm_password': confirmPassword,
      };
}
