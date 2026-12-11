import '../../../core/services/mock_data_service.dart';
import '../../../data/mock/mock_notifications.dart';
import '../models/notification_model.dart';

abstract class NotificationRepository {
  Future<List<NotificationModel>> fetchNotifications();
  Future<void> save(NotificationModel notification);
  Future<void> delete(String id);
}

class MockNotificationRepository implements NotificationRepository {
  final List<NotificationModel> _items = buildMockNotifications();

  @override
  Future<List<NotificationModel>> fetchNotifications() async {
    await MockDataService.delay();
    return List.of(_items);
  }

  @override
  Future<void> save(NotificationModel notification) async {
    final i = _items.indexWhere((n) => n.id == notification.id);
    if (i != -1) _items[i] = notification;
  }

  @override
  Future<void> delete(String id) async {
    await MockDataService.shortDelay();
    _items.removeWhere((n) => n.id == id);
  }
}
