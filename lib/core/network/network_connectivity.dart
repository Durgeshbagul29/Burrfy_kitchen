import 'dart:io';

import 'package:flutter/foundation.dart';

/// Lightweight connectivity probe without extra platform-channel plugins.
class NetworkConnectivity {
  const NetworkConnectivity();

  /// Returns true when the device can resolve a host or is running on web.
  Future<bool> hasConnection({String lookupHost = 'example.com'}) async {
    if (kIsWeb) return true;
    try {
      final result = await InternetAddress.lookup(lookupHost)
          .timeout(const Duration(seconds: 3));
      return result.isNotEmpty && result.first.rawAddress.isNotEmpty;
    } catch (_) {
      return false;
    }
  }
}
