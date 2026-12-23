import 'package:get/get.dart';

import '../../../core/network/api_client.dart';
import '../controllers/menu_controller.dart';
import '../repositories/menu_repository.dart';
import '../services/menu_service.dart';

class MenuBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<MenuService>(
      () => MenuService(Get.find<ApiClient>()),
      fenix: true,
    );
    Get.lazyPut<MenuRepository>(
      () => ApiMenuRepository(Get.find<MenuService>()),
      fenix: true,
    );
    Get.lazyPut<KitchenMenuController>(
      () => KitchenMenuController(Get.find<MenuRepository>()),
      fenix: true,
    );
  }
}
