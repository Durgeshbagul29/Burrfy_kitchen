import 'package:get/get.dart';

import '../../../core/network/api_client.dart';
import '../controllers/tiffin_controller.dart';
import '../repositories/subscription_repository.dart';
import '../services/tiffin_service.dart';

class TiffinBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<TiffinService>(
      () => TiffinService(Get.find<ApiClient>()),
      fenix: true,
    );
    Get.lazyPut<SubscriptionRepository>(
      () => ApiSubscriptionRepository(Get.find<TiffinService>()),
      fenix: true,
    );
    Get.lazyPut<TiffinController>(() => TiffinController(Get.find()),
        fenix: true);
  }
}
