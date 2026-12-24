import '../../features/tiffin/models/daily_tiffin_deliveries_model.dart';
import '../../features/tiffin/models/subscription_model.dart';
import '../../features/tiffin/models/tiffin_duration_model.dart';
import '../../features/tiffin/models/tiffin_plan_model.dart';
import '../../features/tiffin/models/tiffin_plan_request.dart';
import '../network/api_client.dart';
import '../network/api_endpoints.dart';
import '../network/api_response.dart';

/// Handles all Phase 4 Tiffin Service API endpoints via [ApiClient].
class TiffinService {
  const TiffinService(this._client);

  final ApiClient _client;

  Future<ApiResponse<List<TiffinDurationModel>>> getDurations() {
    return _client.get<List<TiffinDurationModel>>(
      ApiEndpoints.tiffinDurations,
      parser: (raw) => PaginatedResponse<TiffinDurationModel>.fromJson(
        raw,
        itemParser: TiffinDurationModel.fromJson,
        listKeys: const ['durations', 'data', 'items'],
      ).items,
    );
  }

  Future<ApiResponse<PaginatedResponse<TiffinPlanModel>>> getPlans({
    int limit = 25,
    int offset = 1,
  }) {
    return _client.get<PaginatedResponse<TiffinPlanModel>>(
      ApiEndpoints.tiffinPlans,
      queryParameters: <String, dynamic>{'limit': limit, 'offset': offset},
      parser: (raw) => PaginatedResponse<TiffinPlanModel>.fromJson(
        raw,
        itemParser: TiffinPlanModel.fromJson,
        listKeys: const ['plans', 'data', 'items'],
      ),
    );
  }

  Future<ApiResponse<TiffinPlanModel>> createPlan(TiffinPlanRequest request) {
    final hasImage =
        request.imagePath != null && request.imagePath!.trim().isNotEmpty;
    return _client.uploadMultipart<TiffinPlanModel>(
      ApiEndpoints.tiffinPlans,
      fields: request.toFormFields(),
      filePaths: hasImage
          ? <String, String>{'image': request.imagePath!.trim()}
          : null,
      parser: _parsePlan,
    );
  }

  Future<ApiResponse<TiffinPlanModel>> getPlanDetails(dynamic planId) {
    return _client.get<TiffinPlanModel>(
      ApiEndpoints.tiffinPlanDetails(planId),
      parser: _parsePlan,
    );
  }

  Future<ApiResponse<TiffinPlanModel>> updatePlanMultipart(
    dynamic planId,
    TiffinPlanRequest request,
  ) {
    final hasImage =
        request.imagePath != null && request.imagePath!.trim().isNotEmpty;
    return _client.uploadMultipart<TiffinPlanModel>(
      ApiEndpoints.updateTiffinPlan(planId),
      fields: request.toFormFields(),
      filePaths: hasImage
          ? <String, String>{'image': request.imagePath!.trim()}
          : null,
      parser: _parsePlan,
    );
  }

  Future<ApiResponse<TiffinPlanModel>> updatePlanJson(
    dynamic planId,
    TiffinPlanRequest request,
  ) {
    return _client.post<TiffinPlanModel>(
      ApiEndpoints.updateTiffinPlan(planId),
      data: <String, dynamic>{
        ...request.toJson(),
        '_method': 'PUT',
      },
      parser: _parsePlan,
    );
  }

  Future<ApiResponse<void>> deletePlan(dynamic planId) {
    return _client.post<void>(
      ApiEndpoints.deleteTiffinPlan(planId),
      data: const <String, dynamic>{'_method': 'DELETE'},
    );
  }

  Future<ApiResponse<PaginatedResponse<SubscriptionModel>>> getSubscriptions({
    String status = 'all',
    int limit = 25,
    int offset = 1,
  }) {
    return _client.get<PaginatedResponse<SubscriptionModel>>(
      ApiEndpoints.tiffinSubscriptions,
      queryParameters: <String, dynamic>{
        'status': status,
        'limit': limit,
        'offset': offset,
      },
      parser: (raw) => PaginatedResponse<SubscriptionModel>.fromJson(
        raw,
        itemParser: SubscriptionModel.fromJson,
        listKeys: const ['subscriptions', 'data', 'items'],
      ),
    );
  }

  Future<ApiResponse<SubscriptionModel>> getSubscriptionDetails(
    dynamic subscriptionId,
  ) {
    return _client.get<SubscriptionModel>(
      ApiEndpoints.tiffinSubscriptionDetails(subscriptionId),
      parser: (raw) {
        final map = raw is Map<String, dynamic>
            ? raw
            : Map<String, dynamic>.from(raw as Map);
        final inner = map['subscription'] is Map
            ? Map<String, dynamic>.from(map['subscription'] as Map)
            : map['data'] is Map
                ? Map<String, dynamic>.from(map['data'] as Map)
                : map;
        return SubscriptionModel.fromJson(inner);
      },
    );
  }

  Future<ApiResponse<DailyTiffinDeliveriesModel>> getDailyDeliveries(
    String date,
  ) {
    return _client.get<DailyTiffinDeliveriesModel>(
      ApiEndpoints.tiffinDeliveries,
      queryParameters: <String, dynamic>{'date': date},
      parser: (raw) => DailyTiffinDeliveriesModel.fromJson(raw, date),
    );
  }

  TiffinPlanModel _parsePlan(dynamic raw) {
    final map = raw is Map<String, dynamic>
        ? raw
        : Map<String, dynamic>.from(raw as Map);
    final inner = map['plan'] is Map
        ? Map<String, dynamic>.from(map['plan'] as Map)
        : map['data'] is Map
            ? Map<String, dynamic>.from(map['data'] as Map)
            : map;
    return TiffinPlanModel.fromJson(inner);
  }
}
