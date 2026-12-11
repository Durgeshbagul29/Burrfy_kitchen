import 'package:get/get.dart';

import '../controllers/tiffin_controller.dart';
import '../repositories/subscription_repository.dart';

class TiffinBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<SubscriptionRepository>(() => MockSubscriptionRepository(),
        fenix: true);
    Get.lazyPut<TiffinController>(() => TiffinController(Get.find()),
        fenix: true);
  }
}
