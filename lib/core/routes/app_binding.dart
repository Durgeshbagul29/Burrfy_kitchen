import 'package:get/get.dart';

import '../../features/authentication/bindings/authentication_binding.dart';
import '../../features/dashboard/bindings/dashboard_binding.dart';
import '../../features/menu/bindings/menu_binding.dart';
import '../../features/notifications/bindings/notifications_binding.dart';
import '../../features/orders/bindings/orders_binding.dart';
import '../../features/profile/bindings/profile_binding.dart';
import '../../features/tiffin/bindings/tiffin_binding.dart';
import '../controllers/startup_controller.dart';
import '../layout/navigation_controller.dart';
import '../network/api_client.dart';
import '../network/network_manager.dart';
import '../services/auth_session_service.dart';
import '../services/local_storage_service.dart';
import '../services/push_notification_service.dart';

/// Registers every feature binding once at app start.
class AppBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<NetworkManager>()) {
      Get.put(NetworkManager(), permanent: true);
    }
    if (!Get.isRegistered<LocalStorageService>()) {
      Get.put(LocalStorageService(), permanent: true);
    }
    if (!Get.isRegistered<AuthSessionService>()) {
      Get.put(AuthSessionService(), permanent: true);
    }
    if (!Get.isRegistered<ApiClient>()) {
      Get.put(ApiClient(), permanent: true);
    }
    if (!Get.isRegistered<StartupController>()) {
      Get.put(StartupController(), permanent: true);
    }

    if (!Get.isRegistered<NavigationController>()) {
      Get.put(NavigationController(), permanent: true);
    }
    AuthenticationBinding().dependencies();
    DashboardBinding().dependencies();
    MenuBinding().dependencies();
    OrdersBinding().dependencies();
    TiffinBinding().dependencies();
    NotificationsBinding().dependencies();
    ProfileBinding().dependencies();

    PushNotificationService().syncFcmTokenWithBackend();
  }
}
