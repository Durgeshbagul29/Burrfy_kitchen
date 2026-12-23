import 'package:get/get.dart';

import '../../../core/network/api_client.dart';
import '../controllers/notifications_controller.dart';
import '../repositories/notification_repository.dart';
import '../services/notification_service.dart';

class NotificationsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<NotificationService>(
      () => NotificationService(Get.find<ApiClient>()),
      fenix: true,
    );
    Get.lazyPut<NotificationRepository>(
      () => ApiNotificationRepository(Get.find<NotificationService>()),
      fenix: true,
    );
    Get.lazyPut<NotificationsController>(
        () => NotificationsController(Get.find()),
        fenix: true);
  }
}
