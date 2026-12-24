import 'kitchen_restaurant_info.dart';
import 'kitchen_settings.dart';
import 'kitchen_user.dart';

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

  static String? _nonEmpty(dynamic v) {
    if (v == null) return null;
    final s = v.toString().trim();
    if (s.isEmpty || s == 'null') return null;
    return s;
  }
}
