import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persists non-sensitive local preferences and user metadata.
///
/// Sensitive credentials (passwords, auth tokens) must never be stored here.
class LocalStorageService extends GetxService {
  LocalStorageService({SharedPreferences? prefs}) : _prefs = prefs;

  static const String _keyOnboardingCompleted = 'onboarding_completed';
  static const String _keyUserEmail = 'user_email';
  static const String _keyUserName = 'user_name';
  static const String _keyRestaurantId = 'restaurant_id';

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

  Future<void> saveUserInfo({
    String? email,
    String? name,
    String? restaurantId,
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
