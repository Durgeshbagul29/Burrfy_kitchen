import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../routes/app_routes.dart';
import '../utils/popups/loaders.dart';
import '../widgets/no_internet_screen.dart';
import 'network_connectivity.dart';

/// Monitors real-time network connectivity status across the app.
/// - Verifies actual internet reachability (not just Wi-Fi/mobile icon state).
/// - Displays [NoInternetScreen] when connectivity is lost (including at startup
///   or when an API request fails due to no internet).
/// - Automatically dismisses [NoInternetScreen] and returns to the previous
///   screen as soon as internet connectivity is restored.
class NetworkManager extends GetxController {
  static NetworkManager get instance => Get.isRegistered<NetworkManager>()
      ? Get.find<NetworkManager>()
      : Get.put<NetworkManager>(NetworkManager(), permanent: true);

  final Connectivity _connectivity = Connectivity();
  final NetworkConnectivity _probe = const NetworkConnectivity();

  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;
  Timer? _offlineDebounceTimer;
  Timer? _reconnectPollTimer;
  Route<void>? _noInternetRoute;
  bool _isChecking = false;

  final Rx<ConnectivityResult> _connectionStatus = ConnectivityResult.none.obs;
  final RxBool _hasInternet = true.obs;

  ConnectivityResult get connectionStatus => _connectionStatus.value;
  bool get hasInternet => _hasInternet.value;
  bool get isNoInternetVisible => _noInternetRoute != null;

  @override
  void onInit() {
    super.onInit();
    try {
      _connectivitySubscription = _connectivity.onConnectivityChanged.listen(
        (List<ConnectivityResult> results) {
          final result = results.firstWhere(
            (r) => r != ConnectivityResult.none,
            orElse: () => ConnectivityResult.none,
          );
          if (kDebugMode) {
            debugPrint('[NetworkManager] onConnectivityChanged -> $results');
          }
          _updateConnectionStatus(result);
        },
        onError: (Object error) {
          if (kDebugMode) {
            debugPrint('[NetworkManager] stream error: $error');
          }
        },
      );
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _checkInitialConnection();
      });
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[NetworkManager] init error: $e');
      }
    }
  }

  /// Checks actual internet connectivity once after startup so the offline
  /// screen also appears if the app launches without internet.
  Future<void> _checkInitialConnection() async {
    final connected = await isConnected();
    _hasInternet.value = connected;
    if (!connected) {
      await _showNoInternetIfStillOffline();
    }
  }

  /// Called by [ApiClient] when a request fails with a connection error and
  /// no internet reachability is detected at runtime.
  void notifyConnectionLost() {
    if (kDebugMode) {
      debugPrint('[NetworkManager] notifyConnectionLost() from API client');
    }
    _hasInternet.value = false;
    _offlineDebounceTimer?.cancel();
    _offlineDebounceTimer = Timer(
      const Duration(milliseconds: 150),
      _showNoInternetIfStillOffline,
    );
  }

  /// Handles connectivity stream updates safely after routing settles.
  Future<void> _updateConnectionStatus(ConnectivityResult result) async {
    _connectionStatus.value = result;

    if (result == ConnectivityResult.none) {
      _hasInternet.value = false;
      _offlineDebounceTimer?.cancel();
      _offlineDebounceTimer = Timer(
        const Duration(milliseconds: 300),
        _showNoInternetIfStillOffline,
      );
    } else {
      // Interface came back up (Wi-Fi/mobile) — verify actual internet reachability.
      _offlineDebounceTimer?.cancel();
      _offlineDebounceTimer = null;

      final connected = await _hasRealInternet();
      _hasInternet.value = connected;
      if (connected) {
        _dismissNoInternetScreen(showBackOnline: true);
      } else {
        // Connected to router/tower with no internet access.
        _offlineDebounceTimer = Timer(
          const Duration(milliseconds: 500),
          _showNoInternetIfStillOffline,
        );
      }
    }
  }

  Future<void> _showNoInternetIfStillOffline() async {
    final navigator = Get.key.currentState;
    if (navigator == null || !navigator.mounted) return;

    // Avoid navigating before the initial route is mounted.
    if (Get.currentRoute.isEmpty) return;

    final connected = await isConnected();
    _hasInternet.value = connected;
    if (connected) {
      _dismissNoInternetScreen(showBackOnline: false);
      return;
    }

    if (_noInternetRoute != null || Get.currentRoute == Routes.noInternet) {
      _startReconnectPolling();
      return;
    }

    if (kDebugMode) {
      debugPrint('[NetworkManager] Pushing NoInternetScreen');
    }

    final route = GetPageRoute<void>(
      settings: const RouteSettings(name: Routes.noInternet),
      page: () => NoInternetScreen(onRetry: _handleRetry),
    );
    _noInternetRoute = route;
    _startReconnectPolling();

    try {
      await navigator.push<void>(route);
    } finally {
      _stopReconnectPolling();
      if (identical(_noInternetRoute, route)) {
        _noInternetRoute = null;
      }
    }
  }

  /// Polls actual internet reachability only while [NoInternetScreen] is open
  /// so the screen auto-dismisses reliably once internet returns.
  void _startReconnectPolling() {
    if (_reconnectPollTimer != null) return;
    _reconnectPollTimer = Timer.periodic(
      const Duration(seconds: 2),
      (_) async {
        if (_noInternetRoute == null) {
          _stopReconnectPolling();
          return;
        }
        if (_isChecking) return;
        _isChecking = true;
        try {
          final reconnected = await isConnected();
          _hasInternet.value = reconnected;
          if (reconnected) {
            if (kDebugMode) {
              debugPrint('[NetworkManager] Reconnected (poll) -> dismissing');
            }
            _dismissNoInternetScreen(showBackOnline: true);
          }
        } finally {
          _isChecking = false;
        }
      },
    );
  }

  void _stopReconnectPolling() {
    _reconnectPollTimer?.cancel();
    _reconnectPollTimer = null;
  }

  Future<void> _handleRetry() async {
    final reconnected = await isConnected();
    _hasInternet.value = reconnected;
    if (reconnected) {
      _dismissNoInternetScreen(showBackOnline: true);
    } else {
      AppLoaders.warningSnackBar(
        title: 'Still Offline',
        message: 'Unable to reconnect. Please verify your internet settings.',
      );
    }
  }

  void _dismissNoInternetScreen({required bool showBackOnline}) {
    _stopReconnectPolling();
    final route = _noInternetRoute;
    if (route == null) return;
    _noInternetRoute = null;

    if (Get.isSnackbarOpen) {
      Get.closeAllSnackbars();
    }

    final navigator = Get.key.currentState;
    if (navigator != null && navigator.mounted && route.isActive) {
      if (route.isCurrent) {
        navigator.pop();
      } else {
        navigator.removeRoute(route);
      }
    }

    if (showBackOnline) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        AppLoaders.successSnackBar(
          title: 'Back Online',
          message: 'Your connection has been restored.',
        );
      });
    }
  }

  Future<bool> _hasRealInternet() async {
    return _probe.hasConnection();
  }

  /// Checks whether the device has **actual** internet connectivity.
  /// First checks `connectivity_plus` for an active interface, then verifies
  /// DNS reachability via [NetworkConnectivity.hasConnection].
  Future<bool> isConnected() async {
    try {
      final results = await _connectivity.checkConnectivity();
      final hasInterface =
          results.any((result) => result != ConnectivityResult.none);
      if (!hasInterface) {
        return false;
      }
      // Verify actual internet access (handles Wi-Fi/mobile with no internet).
      return await _hasRealInternet();
    } on MissingPluginException {
      if (kDebugMode) {
        debugPrint(
          '[NetworkManager] connectivity_plus not registered (rebuild app); using DNS probe.',
        );
      }
      return await _hasRealInternet();
    } on PlatformException {
      return await _hasRealInternet();
    } catch (_) {
      return await _hasRealInternet();
    }
  }

  @override
  void onClose() {
    _offlineDebounceTimer?.cancel();
    _stopReconnectPolling();
    _connectivitySubscription?.cancel();
    super.onClose();
  }
}
