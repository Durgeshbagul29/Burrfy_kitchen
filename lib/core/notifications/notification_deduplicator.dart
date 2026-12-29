import 'notification_channel_config.dart';

/// In-memory deduplicator that suppresses duplicate banners/sounds for the same
/// `(type, order_id)` (or non-order identifier) within a configurable window.
class NotificationDeduplicator {
  NotificationDeduplicator({
    Duration? window,
    DateTime Function()? clock,
  })  : _window = window ?? NotificationChannelConfig.dedupeWindow,
        _clock = clock ?? DateTime.now;

  final Duration _window;
  final DateTime Function() _clock;
  final Map<String, DateTime> _seen = <String, DateTime>{};

  /// Returns `true` if [key] was already seen within [_window].
  /// Otherwise records [key] and returns `false`.
  bool isDuplicate(String key) {
    final now = _clock();
    _prune(now);

    final normalized = key.trim();
    if (normalized.isEmpty) return false;

    final previous = _seen[normalized];
    if (previous != null && now.difference(previous) < _window) {
      return true;
    }

    _seen[normalized] = now;
    return false;
  }

  /// Marks [key] as seen without returning duplicate status.
  void record(String key) {
    final normalized = key.trim();
    if (normalized.isEmpty) return;
    final now = _clock();
    _prune(now);
    _seen[normalized] = now;
  }

  void clear() => _seen.clear();

  void _prune(DateTime now) {
    _seen.removeWhere((_, timestamp) => now.difference(timestamp) >= _window);
  }
}
