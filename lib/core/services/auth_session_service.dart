import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';

import '../layout/navigation_controller.dart';
import '../notifications/fcm_service.dart';
import '../routes/app_routes.dart';
import '../widgets/app_snackbar.dart';
import 'local_storage_service.dart';

/// Reason why a user session was terminated.
enum SessionEndReason {
  expired,
  suspended,
  logout,
}

/// Manages the authenticated session using secure token storage.
///
/// Login state is derived strictly from a valid, non-expired token AND
/// persisted local user metadata.
class AuthSessionService extends GetxService {
  AuthSessionService({
    FlutterSecureStorage? secureStorage,
    LocalStorageService? localStorage,
  })  : _secureStorage = secureStorage ?? const FlutterSecureStorage(),
        _localStorageOverride = localStorage;

  static const String _keyAuthToken = 'auth_token';
  static const String _keyTokenExpiresAt = 'auth_token_expires_at';

  final FlutterSecureStorage _secureStorage;
  final LocalStorageService? _localStorageOverride;

  LocalStorageService get _localStorage =>
      _localStorageOverride ?? Get.find<LocalStorageService>();

  /// Reactive authentication state derived from token and local user data validation.
  final isAuthenticated = false.obs;

  /// Reads and validates any persisted token and local user data.
  Future<bool> restoreAndValidateSession() async {
    try {
      await _localStorage.init();
      final token = await _secureStorage.read(key: _keyAuthToken);
      final expiresAtRaw = await _secureStorage.read(key: _keyTokenExpiresAt);

      if (!_isTokenValid(token, expiresAtRaw) ||
          !_localStorage.hasUserSessionData) {
        await clearSession();
        return false;
      }

      isAuthenticated.value = true;
      return true;
    } catch (_) {
      isAuthenticated.value = false;
      return false;
    }
  }

  /// Saves a new authenticated session token and non-sensitive user metadata.
  Future<void> saveSession({
    required String token,
    required DateTime expiresAt,
    String? email,
    String? name,
    String? restaurantId,
    String? userType,
    String? role,
    List<String>? modules,
    String? zoneWiseTopic,
  }) async {
    final trimmedToken = token.trim();
    final utcExpiry = expiresAt.toUtc();
    if (trimmedToken.isEmpty || !utcExpiry.isAfter(DateTime.now().toUtc())) {
      await clearSession();
      return;
    }

    try {
      await _localStorage.init();
      await _secureStorage.write(key: _keyAuthToken, value: trimmedToken);
      await _secureStorage.write(
        key: _keyTokenExpiresAt,
        value: utcExpiry.toIso8601String(),
      );
      await _localStorage.saveUserInfo(
        email: email,
        name: name,
        restaurantId: restaurantId,
        userType: userType,
        role: role,
        modules: modules,
        zoneWiseTopic: zoneWiseTopic,
      );
      isAuthenticated.value = true;
    } catch (_) {
      isAuthenticated.value = false;
      rethrow;
    }
  }

  /// Returns the current token only if the session and local user data are valid, or null otherwise.
  Future<String?> getValidToken() async {
    final valid = await restoreAndValidateSession();
    if (!valid) return null;
    try {
      return await _secureStorage.read(key: _keyAuthToken);
    } catch (_) {
      return null;
    }
  }

  /// Clears the secure token and user-specific metadata on logout or expiry.
  /// Preserves onboarding completion in [LocalStorageService].
  Future<void> clearSession() async {
    try {
      await _secureStorage.delete(key: _keyAuthToken);
      await _secureStorage.delete(key: _keyTokenExpiresAt);
    } catch (_) {
      // Fail safely on secure storage delete errors.
    }
    await _localStorage.init();
    await _localStorage.clearUserInfo();
    isAuthenticated.value = false;
  }

  /// Ends the session, unsubscribes FCM topics, stops order polling, and
  /// redirects the user to [Routes.login] with an appropriate notice.
  Future<void> forceLogout({
    SessionEndReason reason = SessionEndReason.expired,
    String? customMessage,
  }) async {
    try {
      await FcmService().onSessionEnded();
    } catch (_) {
      // Never block logout on FCM/topic teardown errors.
    }
    await clearSession();
    if (Get.isRegistered<NavigationController>()) {
      Get.find<NavigationController>().resetToDashboard();
    }
    if (Get.key.currentState != null && Get.currentRoute != Routes.login) {
      Get.offAllNamed(Routes.login);
    }
    if (Get.key.currentState != null) {
      if (reason == SessionEndReason.suspended) {
        AppSnackbar.error(
          'Account Suspended',
          customMessage ??
              'Your kitchen account is inactive or suspended. Please contact admin.',
        );
      } else if (reason == SessionEndReason.expired) {
        AppSnackbar.info(
          'Session Expired',
          customMessage ?? 'Your session has expired. Please sign in again.',
        );
      }
    }
  }

  bool _isTokenValid(String? token, String? expiresAtRaw) {
    if (token == null || token.trim().isEmpty) return false;
    if (expiresAtRaw == null || expiresAtRaw.trim().isEmpty) return false;

    final expiresAt = DateTime.tryParse(expiresAtRaw.trim());
    if (expiresAt == null) return false;

    return expiresAt.toUtc().isAfter(DateTime.now().toUtc());
  }
}
