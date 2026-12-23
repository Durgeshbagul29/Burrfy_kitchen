import 'package:get/get.dart';

import '../config/app_config.dart';
import '../network/api_client.dart';
import '../routes/app_routes.dart';
import '../services/auth_session_service.dart';
import '../services/local_storage_service.dart';

/// Centralized controller responsible for app startup initialization,
/// session restoration, and determining the initial route without flashes.
class StartupController extends GetxController {
  StartupController({
    LocalStorageService? localStorage,
    AuthSessionService? authSession,
  })  : _localStorageOverride = localStorage,
        _authSessionOverride = authSession;

  final LocalStorageService? _localStorageOverride;
  final AuthSessionService? _authSessionOverride;

  LocalStorageService get _localStorage =>
      _localStorageOverride ?? Get.find<LocalStorageService>();
  AuthSessionService get _authSession =>
      _authSessionOverride ?? Get.find<AuthSessionService>();

  String? _resolvedInitialRoute;
  bool _hasNavigated = false;

  String get initialRoute => _resolvedInitialRoute ?? Routes.onboarding;
  bool get hasValidSession => _authSession.isAuthenticated.value;
  bool get isGuestMode => !_authSession.isAuthenticated.value;

  /// Registers core storage/session services once and resolves the initial route.
  static Future<String> bootstrap() async {
    AppConfig.validate();
    if (!Get.isRegistered<LocalStorageService>()) {
      Get.put(LocalStorageService(), permanent: true);
    }
    if (!Get.isRegistered<AuthSessionService>()) {
      Get.put(AuthSessionService(), permanent: true);
    }
    if (!Get.isRegistered<ApiClient>()) {
      Get.put(ApiClient(), permanent: true);
    }
    final controller = Get.isRegistered<StartupController>()
        ? Get.find<StartupController>()
        : Get.put(StartupController(), permanent: true);

    return controller.resolveInitialRoute();
  }

  /// Initializes storage, checks onboarding & session state, and returns
  /// the exact initial route so the app launches without intermediate flashes.
  Future<String> resolveInitialRoute() async {
    if (_resolvedInitialRoute != null) {
      return _resolvedInitialRoute!;
    }

    var onboardingCompleted = false;
    var hasValidSession = false;

    try {
      await _localStorage.init();
      onboardingCompleted = _localStorage.onboardingCompleted;
    } catch (_) {
      onboardingCompleted = false;
    }

    try {
      hasValidSession = await _authSession.restoreAndValidateSession();
    } catch (_) {
      hasValidSession = false;
    }

    if (!onboardingCompleted) {
      _resolvedInitialRoute = Routes.onboarding;
    } else if (hasValidSession) {
      _resolvedInitialRoute = Routes.shell;
    } else {
      _resolvedInitialRoute = Routes.login;
    }

    return _resolvedInitialRoute!;
  }

  /// Navigates once to the resolved destination if invoked post-mount.
  Future<void> navigateOnce() async {
    if (_hasNavigated) return;
    final route = await resolveInitialRoute();
    if (_hasNavigated) return;
    _hasNavigated = true;
    Get.offAllNamed(route);
  }
}
