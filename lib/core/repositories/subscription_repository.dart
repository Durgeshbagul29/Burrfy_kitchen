import '../network/api_response.dart';
import '../../features/tiffin/models/daily_tiffin_deliveries_model.dart';
import '../../features/tiffin/models/subscription_model.dart';
import '../../features/tiffin/models/tiffin_duration_model.dart';
import '../../features/tiffin/models/tiffin_plan_model.dart';
import '../../features/tiffin/models/tiffin_plan_request.dart';
import '../services/tiffin_service.dart';

abstract class SubscriptionRepository {
  Future<List<SubscriptionModel>> fetchSubscriptions({
    String status = 'all',
    int limit = 15,
    int offset = 1,
  });
  Future<PaginatedResponse<SubscriptionModel>> fetchSubscriptionsPage({
    String status = 'all',
    int limit = 15,
    int offset = 1,
  });
  Future<SubscriptionModel> fetchSubscriptionDetails(String id);
  Future<SubscriptionModel> save(SubscriptionModel subscription);
  Future<List<TiffinDurationModel>> fetchDurations();
  Future<PaginatedResponse<TiffinPlanModel>> fetchPlans({
    int limit = 15,
    int offset = 1,
  });
  Future<TiffinPlanModel> createPlan(TiffinPlanRequest request);
  Future<TiffinPlanModel> fetchPlanDetails(int planId);
  Future<TiffinPlanModel> updatePlan(int planId, TiffinPlanRequest request);
  Future<void> deletePlan(int planId);
  Future<DailyTiffinDeliveriesModel> fetchDailyDeliveries(String date);
}

class ApiSubscriptionRepository implements SubscriptionRepository {
  ApiSubscriptionRepository(this._service);

  final TiffinService _service;

  @override
  Future<List<SubscriptionModel>> fetchSubscriptions({
    String status = 'all',
    int limit = 15,
    int offset = 1,
  }) async {
    final page = await fetchSubscriptionsPage(
      status: status,
      limit: limit,
      offset: offset,
    );
    return page.items;
  }

  @override
  Future<PaginatedResponse<SubscriptionModel>> fetchSubscriptionsPage({
    String status = 'all',
    int limit = 15,
    int offset = 1,
  }) async {
    final res = await _service.getSubscriptions(
      status: status,
      limit: limit,
      offset: offset,
    );
    return res.data ??
        PaginatedResponse<SubscriptionModel>(
          items: const <SubscriptionModel>[],
          limit: limit,
          offset: offset,
        );
  }

  @override
  Future<SubscriptionModel> fetchSubscriptionDetails(String id) async {
    final res = await _service.getSubscriptionDetails(id);
    return res.data!;
  }

  @override
  Future<SubscriptionModel> save(SubscriptionModel subscription) async {
    // No subscription status mutation endpoint exists in the current Postman
    // collection; return updated local state cleanly.
    return subscription;
  }

  @override
  Future<List<TiffinDurationModel>> fetchDurations() async {
    final res = await _service.getDurations();
    return res.data ?? const <TiffinDurationModel>[];
  }

  @override
  Future<PaginatedResponse<TiffinPlanModel>> fetchPlans({
    int limit = 25,
    int offset = 1,
  }) async {
    final res = await _service.getPlans(limit: limit, offset: offset);
    return res.data ?? const PaginatedResponse<TiffinPlanModel>(items: []);
  }

  @override
  Future<TiffinPlanModel> createPlan(TiffinPlanRequest request) async {
    final res = await _service.createPlan(request);
    return res.data!;
  }

  @override
  Future<TiffinPlanModel> fetchPlanDetails(int planId) async {
    final res = await _service.getPlanDetails(planId);
    return res.data!;
  }

  @override
  Future<TiffinPlanModel> updatePlan(
    int planId,
    TiffinPlanRequest request,
  ) async {
    final hasImage =
        request.imagePath != null && request.imagePath!.trim().isNotEmpty;
    final res = hasImage
        ? await _service.updatePlanMultipart(planId, request)
        : await _service.updatePlanJson(planId, request);
    return res.data!;
  }

  @override
  Future<void> deletePlan(int planId) async {
    await _service.deletePlan(planId);
  }

  @override
  Future<DailyTiffinDeliveriesModel> fetchDailyDeliveries(String date) async {
    final res = await _service.getDailyDeliveries(date);
    return res.data ?? DailyTiffinDeliveriesModel(date: date);
  }
}
