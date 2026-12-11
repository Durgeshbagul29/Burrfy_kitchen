import 'package:get/get.dart';

import '../controllers/notifications_controller.dart';
import '../repositories/notification_repository.dart';

class NotificationsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<NotificationRepository>(() => MockNotificationRepository(),
        fenix: true);
    Get.lazyPut<NotificationsController>(
        () => NotificationsController(Get.find()),
        fenix: true);
  }
}
