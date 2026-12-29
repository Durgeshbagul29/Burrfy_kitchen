import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

/// Idempotent Firebase Core initializer.
///
/// Prevents duplicate initialization across startup and background isolates.
class FirebaseInitializer {
  FirebaseInitializer._();

  static bool _initialized = false;

  static bool get isInitialized => _initialized || Firebase.apps.isNotEmpty;

  static Future<bool> ensureInitialized() async {
    if (Firebase.apps.isNotEmpty) {
      _initialized = true;
      return true;
    }

    try {
      await Firebase.initializeApp();
      _initialized = true;
      if (kDebugMode) {
        debugPrint('[Notifications] Firebase initialized.');
      }
      return true;
    } catch (e) {
      _initialized = false;
      if (kDebugMode) {
        debugPrint(
          '[Notifications] Firebase not configured or failed to init: $e',
        );
      }
      return false;
    }
  }
}
