import 'package:get/get.dart';

import '../../features/authentication/bindings/authentication_binding.dart';
import '../../features/notifications/bindings/notifications_binding.dart';
import '../../features/orders/bindings/orders_binding.dart';
import '../../features/profile/bindings/profile_binding.dart';
import '../../features/tiffin/bindings/tiffin_binding.dart';
import '../layout/navigation_controller.dart';

/// Registers every feature binding once at app start.
class AppBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(NavigationController(), permanent: true);
    AuthenticationBinding().dependencies();
    OrdersBinding().dependencies();
    TiffinBinding().dependencies();
    NotificationsBinding().dependencies();
    ProfileBinding().dependencies();
  }
}
