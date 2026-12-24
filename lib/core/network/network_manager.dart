import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../routes/app_routes.dart';
import '../utils/popups/loaders.dart';
import '../widgets/no_internet_screen.dart';

/// Monitors real-time network connectivity status across the app.
/// - Displays [NoInternetScreen] when connectivity is lost.
/// - Automatically dismisses it and shows a toast when connectivity returns.
/// - Provides [isConnected] for manual connectivity checks.
class NetworkManager extends GetxController {
  static NetworkManager get instance => Get.isRegistered<NetworkManager>()
      ? Get.find<NetworkManager>()
      : Get.put<NetworkManager>(NetworkManager(), permanent: true);

  final Connectivity _connectivity = Connectivity();
  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;
  final Rx<ConnectivityResult> _connectionStatus = ConnectivityResult.none.obs;
  bool _isNoInternetVisible = false;

  ConnectivityResult get connectionStatus => _connectionStatus.value;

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
          _updateConnectionStatus(result);
        },
        onError: (_) {},
      );
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _checkInitialConnection();
      });
    } catch (_) {
      // Ignore platform channel errors in isolated test environments.
    }
  }

  /// Checks connectivity once after startup so the offline screen also shows
  /// when the app launches without a network connection.
  Future<void> _checkInitialConnection() async {
    final connected = await isConnected();
    if (!connected) {
      await _updateConnectionStatus(ConnectivityResult.none);
    }
  }

  /// Handles connectivity updates and user feedback safely after app routing settles.
  Future<void> _updateConnectionStatus(ConnectivityResult result) async {
    _connectionStatus.value = result;

    if (result == ConnectivityResult.none) {
      Future.delayed(const Duration(milliseconds: 300), () async {
        final navigatorState = Get.key.currentState;
        if (navigatorState == null || !navigatorState.mounted) return;

        // Avoid navigating before the initial route is mounted.
        final currentRoute = Get.currentRoute;
        if (currentRoute.isEmpty) return;

        final connected = await isConnected();
        if (connected) return;

        if (Get.currentRoute != Routes.noInternet && !_isNoInternetVisible) {
          _isNoInternetVisible = true;
          try {
            await Get.to(
              () => NoInternetScreen(
                onRetry: () async {
                  final reconnected = await isConnected();
                  if (reconnected) {
                    if (Get.currentRoute == Routes.noInternet) {
                      Get.back();
                    }
                  } else {
                    AppLoaders.warningSnackBar(
                      title: 'Still Offline',
                      message:
                          'Unable to reconnect. Please verify your internet settings.',
                    );
                  }
                },
              ),
              routeName: Routes.noInternet,
            );
          } finally {
            _isNoInternetVisible = false;
          }
        }
      });
    } else {
      if (Get.currentRoute == Routes.noInternet) {
        Get.back();
        AppLoaders.successSnackBar(
          title: 'Back Online',
          message: 'Your connection has been restored.',
        );
      }
    }
  }

  /// Manually checks if the device has an active internet connection.
  Future<bool> isConnected() async {
    try {
      final results = await _connectivity.checkConnectivity();
      return results.any((result) => result != ConnectivityResult.none);
    } on PlatformException catch (_) {
      return false;
    } catch (_) {
      return false;
    }
  }

  @override
  void onClose() {
    _connectivitySubscription?.cancel();
    super.onClose();
  }
}
