import 'package:get/get.dart';

import '../../../core/widgets/app_confirmation_dialog.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../models/subscription_model.dart';
import '../repositories/subscription_repository.dart';

class TiffinController extends GetxController {
  TiffinController(this._repo);

  final SubscriptionRepository _repo;

  final subscriptions = <SubscriptionModel>[].obs;
  final isLoading = true.obs;
  final selectedStatus = Rxn<SubscriptionStatus>();
  final searchQuery = ''.obs;

  /// Keys of completed daily-prep rows: "<meal>_<subscriptionId>".
  final completedPrep = <String>{}.obs;

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    isLoading.value = true;
    try {
      subscriptions.assignAll(await _repo.fetchSubscriptions());
    } catch (e) {
      AppSnackbar.error('Could not load subscriptions', 'Please try again.');
    } finally {
      isLoading.value = false;
    }
  }

  SubscriptionModel? byId(String id) =>
      subscriptions.firstWhereOrNull((s) => s.id == id);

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
          s.phone.contains(q) ||
          s.planName.toLowerCase().contains(q);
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
      case SubscriptionAction.approve:
        updated = s.copyWith(
            status: SubscriptionStatus.active,
            history: [...s.history, SubscriptionHistoryEntry('Subscription approved', now)]);
      case SubscriptionAction.reject:
        updated = s.copyWith(
            status: SubscriptionStatus.cancelled,
            history: [...s.history, SubscriptionHistoryEntry('Request rejected by kitchen', now)]);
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
}
