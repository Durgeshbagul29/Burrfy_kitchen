import 'package:burrfy_kitchen/core/utils/constants/app_constants.dart';

/// Simulates network latency for mock repositories.
class MockDataService {
  MockDataService._();

  static Future<void> delay([Duration? duration]) =>
      Future<void>.delayed(duration ?? AppConstants.mockDelay);

  static Future<void> shortDelay() => delay(AppConstants.shortDelay);
}
