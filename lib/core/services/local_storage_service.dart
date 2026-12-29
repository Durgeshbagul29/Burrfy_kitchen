import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:burrfy_kitchen/features/authentication/models/kitchen_base_url_keys.dart';
import 'package:burrfy_kitchen/features/authentication/models/kitchen_me_response.dart';
import 'package:burrfy_kitchen/features/authentication/models/kitchen_restaurant_info.dart';
import 'package:burrfy_kitchen/features/authentication/models/kitchen_settings.dart';

/// Persists non-sensitive local preferences and user metadata.
///
/// Sensitive credentials (passwords, auth tokens) must never be stored here.
class LocalStorageService extends GetxService {
  LocalStorageService({SharedPreferences? prefs}) : _prefs = prefs;

  static const String _keyOnboardingCompleted = 'onboarding_completed';
  static const String _keyUserEmail = 'user_email';
  static const String _keyUserName = 'user_name';
  static const String _keyRestaurantId = 'restaurant_id';
  static const String _keyUserType = 'user_type';
  static const String _keyUserRole = 'user_role';
  static const String _keyUserModules = 'user_modules';
  static const String _keyUserImage = 'user_image';
  static const String _keyZoneWiseTopic = 'zone_wise_topic';
  static const String _keyBaseUrls = 'kitchen_base_urls';
  static const String _keyRestaurantInfo = 'kitchen_restaurant_info';
  static const String _keyKitchenSettings = 'kitchen_settings';
  static const String _keyFcmToken = 'fcm_token';
  static const String _keyLastRegisteredFcmToken = 'last_registered_fcm_token';
  static const String _keySubscribedZoneTopic = 'subscribed_zone_topic';
  static const String _keyDeviceId = 'device_id';
  static const String _keyThemeMode = 'app_theme_mode';

  SharedPreferences? _prefs;
  bool _initialized = false;

  bool get isInitialized => _initialized;

  /// Initializes [SharedPreferences] once. Safe to call multiple times.
  Future<LocalStorageService> init() async {
    if (_initialized && _prefs != null) return this;
    try {
      _prefs ??= await SharedPreferences.getInstance();
      _initialized = true;
    } catch (_) {
      _initialized = false;
    }
    return this;
  }

  bool get onboardingCompleted {
    try {
      return _prefs?.getBool(_keyOnboardingCompleted) ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<void> setOnboardingCompleted(bool value) async {
    try {
      await _prefs?.setBool(_keyOnboardingCompleted, value);
    } catch (_) {
      // Fail safely without blocking user flow.
    }
  }

  String? get userEmail => _readString(_keyUserEmail);
  String? get userName => _readString(_keyUserName);
  String? get restaurantId => _readString(_keyRestaurantId);
  String? get userType => _readString(_keyUserType);
  String? get userRole => _readString(_keyUserRole);
  String? get userImage => _readString(_keyUserImage);
  String? get zoneWiseTopic => _readString(_keyZoneWiseTopic);

  Map<String, String> get baseUrls {
    try {
      final raw = _prefs?.getString(_keyBaseUrls);
      if (raw == null || raw.isEmpty) return const <String, String>{};
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return const <String, String>{};
      final result = <String, String>{};
      decoded.forEach((key, value) {
        final str = value?.toString().trim();
        if (str != null && str.isNotEmpty) {
          result[key.toString()] = str;
        }
      });
      return result;
    } catch (_) {
      return const <String, String>{};
    }
  }

  String? getBaseUrl(String key) => baseUrls[key];

  String? get productImageUrl => getBaseUrl(KitchenBaseUrlKeys.productImageUrl);
  String? get customerImageUrl =>
      getBaseUrl(KitchenBaseUrlKeys.customerImageUrl);
  String? get bannerImageUrl => getBaseUrl(KitchenBaseUrlKeys.bannerImageUrl);
  String? get categoryImageUrl =>
      getBaseUrl(KitchenBaseUrlKeys.categoryImageUrl);
  String? get reviewImageUrl => getBaseUrl(KitchenBaseUrlKeys.reviewImageUrl);
  String? get notificationImageUrl =>
      getBaseUrl(KitchenBaseUrlKeys.notificationImageUrl);
  String? get restaurantImageUrl =>
      getBaseUrl(KitchenBaseUrlKeys.restaurantImageUrl);
  String? get vendorImageUrl => getBaseUrl(KitchenBaseUrlKeys.vendorImageUrl);
  String? get restaurantCoverPhotoUrl =>
      getBaseUrl(KitchenBaseUrlKeys.restaurantCoverPhotoUrl);
  String? get deliveryManImageUrl =>
      getBaseUrl(KitchenBaseUrlKeys.deliveryManImageUrl);
  String? get chatImageUrl => getBaseUrl(KitchenBaseUrlKeys.chatImageUrl);
  String? get campaignImageUrl =>
      getBaseUrl(KitchenBaseUrlKeys.campaignImageUrl);
  String? get businessLogoUrl => getBaseUrl(KitchenBaseUrlKeys.businessLogoUrl);
  String? get ticketImageUrl => getBaseUrl(KitchenBaseUrlKeys.ticketImageUrl);
  String? get tiffinImageUrl => getBaseUrl(KitchenBaseUrlKeys.tiffinImageUrl);

  KitchenRestaurantInfo? get savedRestaurantInfo {
    try {
      final raw = _prefs?.getString(_keyRestaurantInfo);
      if (raw == null || raw.isEmpty) return null;
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return null;
      return KitchenRestaurantInfo.fromJson(
        Map<String, dynamic>.from(decoded),
      );
    } catch (_) {
      return null;
    }
  }

  KitchenSettings? get savedKitchenSettings {
    try {
      final raw = _prefs?.getString(_keyKitchenSettings);
      if (raw == null || raw.isEmpty) return null;
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return null;
      return KitchenSettings.fromJson(Map<String, dynamic>.from(decoded));
    } catch (_) {
      return null;
    }
  }

  Future<void> saveKitchenMe(KitchenMeResponse me) async {
    try {
      await saveUserInfo(
        email: me.user?.email,
        name: me.user?.fullName,
        restaurantId: me.restaurant?.id.toString() ?? me.user?.restaurantId,
        userType: me.userType,
        role: me.user?.role,
        modules: me.modules,
        zoneWiseTopic: me.restaurant?.zoneWiseTopic,
      );
      if (me.userImage != null && me.userImage!.trim().isNotEmpty) {
        await _prefs?.setString(_keyUserImage, me.userImage!.trim());
      } else {
        await _prefs?.remove(_keyUserImage);
      }
      if (me.baseUrls.isNotEmpty) {
        await _prefs?.setString(_keyBaseUrls, jsonEncode(me.baseUrls));
      }
      if (me.restaurant != null) {
        await _prefs?.setString(
          _keyRestaurantInfo,
          jsonEncode(me.restaurant!.toJson()),
        );
      }
      if (me.settings != null) {
        await _prefs?.setString(
          _keyKitchenSettings,
          jsonEncode(me.settings!.toJson()),
        );
      }
    } catch (_) {
      // Fail safely.
    }
  }
  ThemeMode get themeMode {
    final raw = _readString(_keyThemeMode);
    return switch (raw) {
      'dark' => ThemeMode.dark,
      'system' => ThemeMode.system,
      _ => ThemeMode.light,
    };
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    try {
      final value = switch (mode) {
        ThemeMode.dark => 'dark',
        ThemeMode.system => 'system',
        ThemeMode.light => 'light',
      };
      await _prefs?.setString(_keyThemeMode, value);
    } catch (_) {
      // Fail safely without blocking user flow.
    }
  }

  String? get fcmToken => _readString(_keyFcmToken);
  String? get lastRegisteredFcmToken => _readString(_keyLastRegisteredFcmToken);
  String? get subscribedZoneTopic => _readString(_keySubscribedZoneTopic);
  String? get deviceId => _readString(_keyDeviceId);

  Future<void> setFcmToken(String token) async {
    try {
      await _prefs?.setString(_keyFcmToken, token);
    } catch (_) {
      // Fail safely.
    }
  }

  Future<void> setLastRegisteredFcmToken(String? token) async {
    try {
      if (token == null || token.trim().isEmpty) {
        await _prefs?.remove(_keyLastRegisteredFcmToken);
      } else {
        await _prefs?.setString(_keyLastRegisteredFcmToken, token.trim());
      }
    } catch (_) {
      // Fail safely.
    }
  }

  Future<void> setSubscribedZoneTopic(String? topic) async {
    try {
      if (topic == null || topic.trim().isEmpty) {
        await _prefs?.remove(_keySubscribedZoneTopic);
      } else {
        await _prefs?.setString(_keySubscribedZoneTopic, topic.trim());
      }
    } catch (_) {
      // Fail safely.
    }
  }

  Future<void> setDeviceId(String id) async {
    try {
      await _prefs?.setString(_keyDeviceId, id);
    } catch (_) {
      // Fail safely.
    }
  }
  List<String> get userModules {
    try {
      return _prefs?.getStringList(_keyUserModules) ?? const <String>[];
    } catch (_) {
      return const <String>[];
    }
  }

  /// True when at least one piece of authenticated user metadata is stored locally.
  bool get hasUserSessionData =>
      restaurantId != null ||
      userEmail != null ||
      userRole != null ||
      userType != null;

  Future<void> saveUserInfo({
    String? email,
    String? name,
    String? restaurantId,
    String? userType,
    String? role,
    List<String>? modules,
    String? zoneWiseTopic,
  }) async {
    try {
      if (email != null && email.trim().isNotEmpty) {
        await _prefs?.setString(_keyUserEmail, email.trim());
      }
      if (name != null && name.trim().isNotEmpty) {
        await _prefs?.setString(_keyUserName, name.trim());
      }
      if (restaurantId != null && restaurantId.trim().isNotEmpty) {
        await _prefs?.setString(_keyRestaurantId, restaurantId.trim());
      }
      if (userType != null && userType.trim().isNotEmpty) {
        await _prefs?.setString(_keyUserType, userType.trim());
      }
      if (role != null && role.trim().isNotEmpty) {
        await _prefs?.setString(_keyUserRole, role.trim());
      }
      if (modules != null) {
        await _prefs?.setStringList(_keyUserModules, modules);
      }
      if (zoneWiseTopic != null && zoneWiseTopic.trim().isNotEmpty) {
        await _prefs?.setString(_keyZoneWiseTopic, zoneWiseTopic.trim());
      }
    } catch (_) {
      // Fail safely.
    }
  }

  /// Clears user-specific metadata on logout while keeping onboarding status.
  Future<void> clearUserInfo() async {
    try {
      await _prefs?.remove(_keyUserEmail);
      await _prefs?.remove(_keyUserName);
      await _prefs?.remove(_keyRestaurantId);
      await _prefs?.remove(_keyUserType);
      await _prefs?.remove(_keyUserRole);
      await _prefs?.remove(_keyUserModules);
      await _prefs?.remove(_keyUserImage);
      await _prefs?.remove(_keyZoneWiseTopic);
      await _prefs?.remove(_keySubscribedZoneTopic);
      await _prefs?.remove(_keyLastRegisteredFcmToken);
      await _prefs?.remove(_keyBaseUrls);
      await _prefs?.remove(_keyRestaurantInfo);
      await _prefs?.remove(_keyKitchenSettings);
    } catch (_) {
      // Fail safely.
    }
  }

  String? _readString(String key) {
    try {
      final value = _prefs?.getString(key);
      return (value == null || value.isEmpty) ? null : value;
    } catch (_) {
      return null;
    }
  }
}
