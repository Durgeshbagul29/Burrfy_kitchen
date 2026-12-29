import 'package:get/get.dart';

import '../../../core/network/api_exceptions.dart';
import '../../../core/widgets/app_confirmation_dialog.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../models/daily_tiffin_deliveries_model.dart';
import '../models/subscription_enums.dart';
import '../models/subscription_history_entry.dart';
import '../models/subscription_model.dart';
import '../models/tiffin_duration_model.dart';
import '../models/tiffin_plan_model.dart';
import '../models/tiffin_plan_request.dart';
import '../../../core/repositories/subscription_repository.dart';

class TiffinController extends GetxController {
  TiffinController(this._repo);

  final SubscriptionRepository _repo;

  static const int pageSize = 15;
  static const int plansPageSize = 10;

  final subscriptions = <SubscriptionModel>[].obs;
  final isLoading = true.obs;
  final isLoadingMore = false.obs;
  final hasMore = false.obs;
  final totalSubscriptions = 0.obs;
  final errorMessage = RxnString();
  final selectedStatus = Rxn<SubscriptionStatus>();
  final searchQuery = ''.obs;

  final selectedSubscription = Rxn<SubscriptionModel>();
  final isDetailsLoading = false.obs;
  final detailsError = RxnString();

  // ---- Phase 4: Durations & Plans CRUD ----
  final durations = <TiffinDurationModel>[].obs;
  final plans = <TiffinPlanModel>[].obs;
  final isPlansLoading = false.obs;
  final isPlansLoadingMore = false.obs;
  final hasMorePlans = false.obs;
  final totalPlans = 0.obs;
  final plansError = RxnString();
  final isPlanSaving = false.obs;
  int _plansOffset = 1;

  // ---- Phase 4: Daily Deliveries ----
  final deliveryDate = DateTime.now().obs;
  final dailyDeliveries = Rxn<DailyTiffinDeliveriesModel>();
  final isDeliveriesLoading = false.obs;
  final deliveriesError = RxnString();

  final completedPrep = <String>{}.obs;

  int _currentOffset = 1;
  bool _isSilentRefreshing = false;
  bool _isSilentPlansRefreshing = false;

  @override
  void onInit() {
    super.onInit();
    load();
  }

  String get _apiStatus => selectedStatus.value?.apiValue ?? 'all';

  Future<void> load({bool silent = false}) async {
    if (silent && (isLoading.value || _isSilentRefreshing)) return;

    if (silent) {
      _isSilentRefreshing = true;
    } else {
      isLoading.value = true;
      isLoadingMore.value = false;
      errorMessage.value = null;
      _currentOffset = 1;
    }
    try {
      final page = await _repo.fetchSubscriptionsPage(
        status: _apiStatus,
        limit: pageSize,
        offset: 1,
      );
      if (silent && _currentOffset > 1) {
        final incomingIds = page.items.map((s) => s.id).toSet();
        final remaining =
            subscriptions.where((s) => !incomingIds.contains(s.id)).toList();
        subscriptions.assignAll([...page.items, ...remaining]);
      } else {
        subscriptions.assignAll(page.items);
      }
      totalSubscriptions.value =
          page.totalSize > 0 ? page.totalSize : page.items.length;
      hasMore.value = _computeHasMore(
        fetchedCount: page.items.length,
        totalSize: page.totalSize,
      );
    } on ApiException catch (e) {
      if (!silent) {
        errorMessage.value = e.message;
        AppSnackbar.error('Could not load subscriptions', e.message);
      }
    } catch (_) {
      if (!silent) {
        errorMessage.value = 'Could not load subscriptions. Please try again.';
        AppSnackbar.error('Could not load subscriptions', 'Please try again.');
      }
    } finally {
      if (silent) {
        _isSilentRefreshing = false;
      } else {
        isLoading.value = false;
      }
    }
  }

  Future<void> loadMore() async {
    if (isLoading.value || isLoadingMore.value || !hasMore.value) return;
    isLoadingMore.value = true;
    final nextOffset = _currentOffset + 1;
    try {
      final page = await _repo.fetchSubscriptionsPage(
        status: _apiStatus,
        limit: pageSize,
        offset: nextOffset,
      );
      _currentOffset = nextOffset;
      final existingIds = subscriptions.map((s) => s.id).toSet();
      final newItems =
          page.items.where((s) => !existingIds.contains(s.id)).toList();
      subscriptions.addAll(newItems);
      totalSubscriptions.value =
          page.totalSize > 0 ? page.totalSize : subscriptions.length;
      hasMore.value = newItems.isNotEmpty &&
          _computeHasMore(
            fetchedCount: page.items.length,
            totalSize: page.totalSize,
          );
    } on ApiException catch (e) {
      AppSnackbar.error('Could not load more subscriptions', e.message);
    } catch (_) {
      AppSnackbar.error(
        'Could not load more subscriptions',
        'Please try again.',
      );
    } finally {
      isLoadingMore.value = false;
    }
  }

  bool _computeHasMore({
    required int fetchedCount,
    required int totalSize,
  }) {
    if (fetchedCount < pageSize) return false;
    if (totalSize > 0) return subscriptions.length < totalSize;
    return true;
  }

  void selectStatus(SubscriptionStatus? status) {
    if (selectedStatus.value == status) return;
    selectedStatus.value = status;
    load();
  }

  SubscriptionModel? byId(String id) =>
      subscriptions.firstWhereOrNull((s) => s.id == id);

  Future<void> loadSubscriptionDetails(String id, {bool silent = false}) async {
    if (!silent) {
      isDetailsLoading.value = true;
      detailsError.value = null;
      selectedSubscription.value = byId(id);
    }
    try {
      final detailed = await _repo.fetchSubscriptionDetails(id);
      if (selectedSubscription.value?.id == id || !silent) {
        selectedSubscription.value = detailed;
      }
      final idx = subscriptions.indexWhere((s) => s.id == id);
      if (idx != -1) subscriptions[idx] = detailed;
    } on ApiException catch (e) {
      if (!silent) {
        detailsError.value = e.message;
        if (selectedSubscription.value == null) {
          AppSnackbar.error('Could not load subscription details', e.message);
        }
      }
    } catch (_) {
      if (!silent) {
        detailsError.value =
            'Could not load subscription details. Please try again.';
        if (selectedSubscription.value == null) {
          AppSnackbar.error(
            'Could not load subscription details',
            'Please try again.',
          );
        }
      }
    } finally {
      if (!silent) {
        isDetailsLoading.value = false;
      }
    }
  }

  int countOf(SubscriptionStatus s) =>
      subscriptions.where((x) => x.status == s).length;

  List<SubscriptionModel> get filtered {
    final q = searchQuery.value.trim().toLowerCase();
    final status = selectedStatus.value;
    return subscriptions.where((s) {
      if (status != null && s.status != status) return false;
      if (q.isEmpty) return true;
      return s.id.toLowerCase().contains(q) ||
          s.customerName.toLowerCase().contains(q) ||
          s.phone.toLowerCase().contains(q) ||
          s.planName.toLowerCase().contains(q) ||
          s.durationLabel.toLowerCase().contains(q);
    }).toList();
  }

  Future<void> requestAction(String id, SubscriptionAction action) async {
    final s = byId(id);
    if (s == null) return;
    if (!action.isAllowedFor(s)) {
      AppSnackbar.error('Action not allowed',
          'A ${s.status.label.toLowerCase()} subscription cannot be ${action.label.toLowerCase()}d.');
      return;
    }
    final ok = await AppConfirmationDialog.show(
      title: '${action == SubscriptionAction.cancel ? 'Cancel' : action.label} subscription?',
      message: action.confirmMessage(s),
      confirmText: action == SubscriptionAction.cancel ? 'Yes, Cancel' : action.label,
      destructive: action.destructive,
    );
    if (!ok) return;

    final now = DateTime.now();
    SubscriptionModel updated;
    switch (action) {
      case SubscriptionAction.pause:
        updated = s.copyWith(
            status: SubscriptionStatus.paused,
            history: [...s.history, SubscriptionHistoryEntry('Subscription paused', now)]);
      case SubscriptionAction.resume:
        updated = s.copyWith(
            status: SubscriptionStatus.active,
            history: [...s.history, SubscriptionHistoryEntry('Subscription resumed', now)]);
      case SubscriptionAction.renew:
        final base = s.status == SubscriptionStatus.expired ? now : s.endDate;
        updated = s.copyWith(
            status: SubscriptionStatus.active,
            endDate: base.add(Duration(days: s.durationDays)),
            history: [...s.history, SubscriptionHistoryEntry('Renewed for ${s.durationDays} days', now)]);
      case SubscriptionAction.cancel:
        updated = s.copyWith(
            status: SubscriptionStatus.cancelled,
            history: [...s.history, SubscriptionHistoryEntry('Subscription cancelled', now)]);
    }
    try {
      final saved = await _repo.save(updated);
      final i = subscriptions.indexWhere((x) => x.id == id);
      if (i != -1) subscriptions[i] = saved;
      AppSnackbar.success(action.label.split(' ').first, action.successMessage);
    } catch (e) {
      AppSnackbar.error('Update failed', 'Could not update subscription $id.');
    }
  }

  // ---- Daily kitchen preparation ----

  List<SubscriptionModel> prepFor(MealType meal) => subscriptions
      .where((s) => s.status == SubscriptionStatus.active && s.meals.contains(meal))
      .toList();

  String _key(MealType m, String id) => '${m.name}_$id';

  bool isPrepDone(MealType m, String id) => completedPrep.contains(_key(m, id));

  void togglePrep(MealType m, String id) {
    final k = _key(m, id);
    if (!completedPrep.add(k)) completedPrep.remove(k);
  }

  // ---- Phase 4: Durations (GET) ----

  Future<void> loadDurations() async {
    try {
      durations.assignAll(await _repo.fetchDurations());
    } on ApiException catch (e) {
      AppSnackbar.error('Could not load durations', e.message);
    } catch (_) {
      AppSnackbar.error('Could not load durations', 'Please try again.');
    }
  }

  // ---- Phase 4: Plans CRUD (GET / POST / PUT / DELETE) ----

  Future<void> loadPlans({bool silent = false}) async {
    if (silent && (isPlansLoading.value || _isSilentPlansRefreshing)) return;

    if (silent) {
      _isSilentPlansRefreshing = true;
    } else {
      isPlansLoading.value = true;
      isPlansLoadingMore.value = false;
      plansError.value = null;
      _plansOffset = 1;
    }
    try {
      final page =
          await _repo.fetchPlans(limit: plansPageSize, offset: 1);
      if (silent && _plansOffset > 1) {
        final incomingIds = page.items.map((p) => p.id).toSet();
        final remaining =
            plans.where((p) => !incomingIds.contains(p.id)).toList();
        plans.assignAll([...page.items, ...remaining]);
      } else {
        plans.assignAll(page.items);
      }
      totalPlans.value =
          page.totalSize > 0 ? page.totalSize : page.items.length;
      hasMorePlans.value = page.items.length >= plansPageSize &&
          (page.totalSize <= 0 || plans.length < page.totalSize);
    } on ApiException catch (e) {
      if (!silent) {
        plansError.value = e.message;
        AppSnackbar.error('Could not load plans', e.message);
      }
    } catch (_) {
      if (!silent) {
        plansError.value = 'Could not load tiffin plans. Please try again.';
        AppSnackbar.error('Could not load plans', 'Please try again.');
      }
    } finally {
      if (silent) {
        _isSilentPlansRefreshing = false;
      } else {
        isPlansLoading.value = false;
      }
    }
  }

  Future<void> loadMorePlans() async {
    if (isPlansLoading.value || isPlansLoadingMore.value || !hasMorePlans.value) {
      return;
    }
    isPlansLoadingMore.value = true;
    final nextOffset = _plansOffset + 1;
    try {
      final page =
          await _repo.fetchPlans(limit: plansPageSize, offset: nextOffset);
      _plansOffset = nextOffset;
      final existingIds = plans.map((p) => p.id).toSet();
      final newItems =
          page.items.where((p) => !existingIds.contains(p.id)).toList();
      plans.addAll(newItems);
      totalPlans.value = page.totalSize > 0 ? page.totalSize : plans.length;
      hasMorePlans.value = newItems.isNotEmpty &&
          page.items.length >= plansPageSize &&
          (page.totalSize <= 0 || plans.length < page.totalSize);
    } on ApiException catch (e) {
      AppSnackbar.error('Could not load more plans', e.message);
    } catch (_) {
      AppSnackbar.error('Could not load more plans', 'Please try again.');
    } finally {
      isPlansLoadingMore.value = false;
    }
  }

  Future<TiffinPlanModel?> fetchPlanDetails(int planId) async {
    try {
      final plan = await _repo.fetchPlanDetails(planId);
      final idx = plans.indexWhere((p) => p.id == planId);
      if (idx != -1) plans[idx] = plan;
      return plan;
    } on ApiException catch (e) {
      AppSnackbar.error('Could not load plan', e.message);
      return null;
    } catch (_) {
      AppSnackbar.error('Could not load plan', 'Please try again.');
      return null;
    }
  }

  Future<bool> createPlan(TiffinPlanRequest request) async {
    isPlanSaving.value = true;
    try {
      final created = await _repo.createPlan(request);
      plans.insert(0, created);
      totalPlans.value = totalPlans.value + 1;
      AppSnackbar.success(
        'Plan created',
        '${created.name} submitted for approval.',
      );
      return true;
    } on ApiException catch (e) {
      AppSnackbar.error('Create failed', e.message);
      return false;
    } catch (_) {
      AppSnackbar.error('Create failed', 'Could not create tiffin plan.');
      return false;
    } finally {
      isPlanSaving.value = false;
    }
  }

  Future<bool> updatePlan(int planId, TiffinPlanRequest request) async {
    isPlanSaving.value = true;
    try {
      final updated = await _repo.updatePlan(planId, request);
      final idx = plans.indexWhere((p) => p.id == planId);
      if (idx != -1) plans[idx] = updated;
      AppSnackbar.success(
        'Plan updated',
        '${updated.name} updated and sent for re-approval.',
      );
      return true;
    } on ApiException catch (e) {
      AppSnackbar.error('Update failed', e.message);
      return false;
    } catch (_) {
      AppSnackbar.error('Update failed', 'Could not update tiffin plan.');
      return false;
    } finally {
      isPlanSaving.value = false;
    }
  }

  Future<void> deletePlan(TiffinPlanModel plan) async {
    final ok = await AppConfirmationDialog.show(
      title: 'Delete plan?',
      message:
          'Delete "${plan.name}"? Plans with active or paused subscriptions cannot be deleted.',
      confirmText: 'Delete',
      destructive: true,
    );
    if (!ok) return;

    try {
      await _repo.deletePlan(plan.id);
      plans.removeWhere((p) => p.id == plan.id);
      if (totalPlans.value > 0) totalPlans.value = totalPlans.value - 1;
      AppSnackbar.success('Plan deleted', '"${plan.name}" has been deleted.');
    } on ApiException catch (e) {
      AppSnackbar.error('Delete failed', e.message);
    } catch (_) {
      AppSnackbar.error('Delete failed', 'Could not delete "${plan.name}".');
    }
  }

  // ---- Phase 4: Daily Deliveries (GET) ----

  String formatApiDate(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  Future<void> loadDailyDeliveries([DateTime? date]) async {
    if (date != null) deliveryDate.value = date;
    final dateStr = formatApiDate(deliveryDate.value);
    isDeliveriesLoading.value = true;
    deliveriesError.value = null;
    try {
      dailyDeliveries.value = await _repo.fetchDailyDeliveries(dateStr);
    } on ApiException catch (e) {
      deliveriesError.value = e.message;
      AppSnackbar.error('Could not load deliveries', e.message);
    } catch (_) {
      deliveriesError.value = 'Could not load daily deliveries.';
      AppSnackbar.error('Could not load deliveries', 'Please try again.');
    } finally {
      isDeliveriesLoading.value = false;
    }
  }
}
