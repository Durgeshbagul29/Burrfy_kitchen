import '../../features/notifications/models/notification_model.dart';
import '../network/api_response.dart';
import '../services/notification_service.dart';

abstract class NotificationRepository {
  Future<PaginatedResponse<NotificationModel>> fetchNotificationsPage({
    int limit = 25,
    int offset = 1,
  });

  Future<List<NotificationModel>> fetchNotifications({
    int limit = 25,
    int offset = 1,
  });

  Future<List<NotificationModel>> fetchVendorNotifications();
  Future<void> save(NotificationModel notification);
  Future<void> delete(String id);
}

class ApiNotificationRepository implements NotificationRepository {
  ApiNotificationRepository(this._service);

  final NotificationService _service;
  final Map<String, bool> _localReadOverrides = <String, bool>{};
  final Set<String> _locallyDismissed = <String>{};

  @override
  Future<PaginatedResponse<NotificationModel>> fetchNotificationsPage({
    int limit = 25,
    int offset = 1,
  }) async {
    final response = await _service.getNotifications(
      limit: limit,
      offset: offset,
    );
    final page = response.data;
    final rawItems = page?.items ?? const <NotificationModel>[];
    final filtered = rawItems
        .where((n) => !_locallyDismissed.contains(n.id))
        .map((n) => _localReadOverrides.containsKey(n.id)
            ? n.copyWith(isRead: _localReadOverrides[n.id])
            : n)
        .toList();

    return PaginatedResponse<NotificationModel>(
      items: filtered,
      totalSize: page?.totalSize ?? filtered.length,
      limit: page?.limit ?? limit,
      offset: page?.offset ?? offset,
    );
  }

  @override
  Future<List<NotificationModel>> fetchNotifications({
    int limit = 25,
    int offset = 1,
  }) async {
    final page = await fetchNotificationsPage(limit: limit, offset: offset);
    return page.items;
  }

  @override
  Future<List<NotificationModel>> fetchVendorNotifications() async {
    final response = await _service.getVendorNotifications();
    return response.data?.items ?? const <NotificationModel>[];
  }

  @override
  Future<void> save(NotificationModel notification) async {
    _localReadOverrides[notification.id] = notification.isRead;
  }

  @override
  Future<void> delete(String id) async {
    _locallyDismissed.add(id);
  }
}
