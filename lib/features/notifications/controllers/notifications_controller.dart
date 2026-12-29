import 'package:get/get.dart';

import '../../../core/network/api_exceptions.dart';
import '../../../core/repositories/notification_repository.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/widgets/app_confirmation_dialog.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../models/notification_model.dart';

class NotificationsController extends GetxController {
  NotificationsController(this._repo);

  final NotificationRepository _repo;

  static const List<int> availableLimits = <int>[10, 25, 50, 100];

  final items = <NotificationModel>[].obs;
  final isLoading = true.obs;
  final errorMessage = RxnString();

  // Manual pagination state matching API `{total_size, limit, offset}`.
  final pageLimit = 25.obs;
  final currentPage = 1.obs;
  final totalSize = 0.obs;

  /// 0 = All, 1 = Unread, 2 = Read
  final filter = 0.obs;
  bool _isSilentRefreshing = false;

  @override
  void onInit() {
    super.onInit();
    load();
  }

  int get totalPages {
    final limit = pageLimit.value > 0 ? pageLimit.value : 25;
    final total = totalSize.value;
    if (total <= 0) return 1;
    return (total / limit).ceil().clamp(1, 9999);
  }

  bool get canGoPrevious => currentPage.value > 1 && !isLoading.value;
  bool get canGoNext => currentPage.value < totalPages && !isLoading.value;

  int get rangeStart {
    if (items.isEmpty || totalSize.value == 0) return 0;
    return ((currentPage.value - 1) * pageLimit.value) + 1;
  }

  int get rangeEnd {
    if (items.isEmpty) return 0;
    final raw = rangeStart + items.length - 1;
    return totalSize.value > 0 ? raw.clamp(0, totalSize.value) : raw;
  }

  Future<void> load({int? limit, int? offset, bool silent = false}) async {
    if (silent && (isLoading.value || _isSilentRefreshing)) return;
    final targetLimit = limit ?? pageLimit.value;
    final targetOffset = offset ?? currentPage.value;

    if (silent) {
      _isSilentRefreshing = true;
    } else {
      isLoading.value = true;
      errorMessage.value = null;
    }
    try {
      final page = await _repo.fetchNotificationsPage(
        limit: targetLimit,
        offset: targetOffset,
      );
      items.assignAll(page.items);
      totalSize.value =
          page.totalSize > 0 ? page.totalSize : page.items.length;
      pageLimit.value = page.limit > 0 ? page.limit : targetLimit;
      currentPage.value = page.offset > 0 ? page.offset : targetOffset;
    } on ApiException catch (e) {
      if (!silent) {
        errorMessage.value = e.message;
        AppSnackbar.error('Could not load notifications', e.message);
      }
    } catch (_) {
      if (!silent) {
        errorMessage.value = 'Could not load notifications. Please try again.';
        AppSnackbar.error('Could not load notifications', 'Please try again.');
      }
    } finally {
      if (silent) {
        _isSilentRefreshing = false;
      } else {
        isLoading.value = false;
      }
    }
  }

  /// Manually changes the `limit` query parameter and resets to page 1.
  Future<void> changeLimit(int newLimit) async {
    if (newLimit == pageLimit.value) return;
    pageLimit.value = newLimit;
    currentPage.value = 1;
    await load(limit: newLimit, offset: 1);
  }

  /// Manually jumps to a specific 1-indexed page (`offset`).
  Future<void> goToPage(int page) async {
    final clamped = page.clamp(1, totalPages);
    if (clamped == currentPage.value && !isLoading.value) return;
    currentPage.value = clamped;
    await load(limit: pageLimit.value, offset: clamped);
  }

  Future<void> previousPage() => goToPage(currentPage.value - 1);
  Future<void> nextPage() => goToPage(currentPage.value + 1);

  int get unreadCount => items.where((n) => !n.isRead).length;
  int get readCount => items.length - unreadCount;

  List<NotificationModel> get filtered => switch (filter.value) {
        1 => items.where((n) => !n.isRead).toList(),
        2 => items.where((n) => n.isRead).toList(),
        _ => items.toList(),
      };

  Future<void> setRead(String id, bool read) async {
    final i = items.indexWhere((n) => n.id == id);
    if (i == -1) return;
    final updated = items[i].copyWith(isRead: read);
    items[i] = updated;
    await _repo.save(updated);
  }

  Future<void> markAllRead() async {
    if (unreadCount == 0) {
      AppSnackbar.info('All caught up', 'There are no unread notifications.');
      return;
    }
    for (var i = 0; i < items.length; i++) {
      if (!items[i].isRead) {
        final updated = items[i].copyWith(isRead: true);
        items[i] = updated;
        await _repo.save(updated);
      }
    }
    AppSnackbar.success('Done', 'All notifications marked as read.');
  }

  Future<void> clear(String id) async {
    final ok = await AppConfirmationDialog.show(
      title: 'Clear notification?',
      message: 'This notification will be removed from your list.',
      confirmText: 'Clear',
      destructive: true,
    );
    if (!ok) return;
    await _repo.delete(id);
    items.removeWhere((n) => n.id == id);
    if (totalSize.value > 0) totalSize.value = totalSize.value - 1;
    AppSnackbar.success('Cleared', 'Notification removed.');
  }

  Future<void> open(NotificationModel n) async {
    if (!n.isRead) await setRead(n.id, true);

    if (n.type.isOrderRelated && n.orderId.isNotEmpty) {
      Get.toNamed(
        Routes.orderDetails,
        arguments: <String, dynamic>{
          'order_id': n.orderId,
          if (n.isScheduled) 'scheduled': true,
        },
      );
      return;
    }

    if (n.type.isWithdrawRelated) {
      Get.toNamed(Routes.withdraw);
      return;
    }

    if (n.type.isTiffinPlanRelated) {
      Get.toNamed(
        Routes.tiffinPlans,
        arguments: n.planId.isNotEmpty
            ? <String, dynamic>{'plan_id': n.planId}
            : null,
      );
      return;
    }

    if (n.type.isTiffinSubscriptionRelated && n.subscriptionId.isNotEmpty) {
      Get.toNamed(Routes.subscriptionDetails, arguments: n.subscriptionId);
      return;
    }

    if (n.orderId.isNotEmpty) {
      Get.toNamed(Routes.orderDetails, arguments: n.orderId);
      return;
    }
    if (n.subscriptionId.isNotEmpty) {
      Get.toNamed(Routes.subscriptionDetails, arguments: n.subscriptionId);
    }
  }
}
