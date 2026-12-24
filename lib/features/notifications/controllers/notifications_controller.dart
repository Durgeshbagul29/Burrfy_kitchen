import 'package:get/get.dart';

import '../../../core/network/api_exceptions.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/widgets/app_confirmation_dialog.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../models/notification_model.dart';
import '../../../core/repositories/notification_repository.dart';

class NotificationsController extends GetxController {
  NotificationsController(this._repo);

  final NotificationRepository _repo;

  final items = <NotificationModel>[].obs;
  final isLoading = true.obs;
  final errorMessage = RxnString();

  /// 0 = All, 1 = Unread, 2 = Read
  final filter = 0.obs;

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    isLoading.value = true;
    errorMessage.value = null;
    try {
      items.assignAll(await _repo.fetchNotifications());
    } on ApiException catch (e) {
      errorMessage.value = e.message;
      AppSnackbar.error('Could not load notifications', e.message);
    } catch (_) {
      errorMessage.value = 'Could not load notifications. Please try again.';
      AppSnackbar.error('Could not load notifications', 'Please try again.');
    } finally {
      isLoading.value = false;
    }
  }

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
    AppSnackbar.success('Cleared', 'Notification removed.');
  }

  Future<void> open(NotificationModel n) async {
    if (!n.isRead) await setRead(n.id, true);
    if (n.type.isOrderRelated) {
      Get.toNamed(Routes.orderDetails, arguments: n.referenceId);
    } else {
      Get.toNamed(Routes.subscriptionDetails, arguments: n.referenceId);
    }
  }
}
