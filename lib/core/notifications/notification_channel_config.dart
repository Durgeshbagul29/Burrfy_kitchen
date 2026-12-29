/// Shared Android notification channel and push configuration constants.
///
/// Matches the backend FCM HTTP v1 payload contract exactly.
class NotificationChannelConfig {
  NotificationChannelConfig._();

  /// Must match `android.notification.channel_id` sent by the server.
  static const String channelId = 'stackfood';

  static const String channelName = 'Kitchen Alerts & Orders';

  static const String channelDescription =
      'High-priority alerts for incoming orders, tiffin updates, and kitchen notices.';

  /// Must match `android.notification.sound` and `android/app/src/main/res/raw/notification.*`.
  static const String soundResourceName = 'notification';

  /// Global broadcast topic for all restaurant/kitchen devices.
  static const String allZoneRestaurantTopic = 'all_zone_restaurant';

  /// In-memory deduplication window for overlapping FCM / polling alerts.
  static const Duration dedupeWindow = Duration(seconds: 45);

  /// Fallback order polling interval while the app is active in foreground.
  static const Duration orderPollInterval = Duration(seconds: 12);

  /// Backend validation limit on `fcm_token` (`max:255`).
  static const int maxFcmTokenLength = 255;

  /// Masks an FCM token so complete tokens are never written to logs.
  static String maskToken(String? token) {
    if (token == null || token.trim().isEmpty) return '<empty>';
    final trimmed = token.trim();
    if (trimmed.length <= 12) return '***(${trimmed.length} chars)';
    return '${trimmed.substring(0, 6)}...${trimmed.substring(trimmed.length - 4)} (${trimmed.length} chars)';
  }
}
