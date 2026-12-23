import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../../../core/network/api_response.dart';
import '../models/notification_model.dart';

/// Handles notification API calls via [ApiClient].
class NotificationService {
  const NotificationService(this._client);

  final ApiClient _client;

  Future<ApiResponse<PaginatedResponse<NotificationModel>>> getNotifications({
    int limit = 25,
    int offset = 1,
  }) {
    return _client.get<PaginatedResponse<NotificationModel>>(
      ApiEndpoints.notifications,
      queryParameters: <String, dynamic>{
        'limit': limit,
        'offset': offset,
      },
      parser: (raw) => PaginatedResponse<NotificationModel>.fromJson(
        raw,
        itemParser: NotificationModel.fromJson,
        listKeys: const ['notifications', 'data', 'items'],
      ),
    );
  }

  Future<ApiResponse<PaginatedResponse<NotificationModel>>>
      getVendorNotifications() {
    return _client.get<PaginatedResponse<NotificationModel>>(
      ApiEndpoints.vendorNotifications,
      parser: (raw) => PaginatedResponse<NotificationModel>.fromJson(
        raw,
        itemParser: NotificationModel.fromJson,
        listKeys: const ['notifications', 'data', 'items'],
      ),
    );
  }
}
