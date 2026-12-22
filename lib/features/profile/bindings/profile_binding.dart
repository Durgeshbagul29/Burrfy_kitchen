import 'package:get/get.dart';

import '../../../core/network/api_client.dart';
import '../controllers/profile_controller.dart';
import '../repositories/profile_repository.dart';
import '../services/profile_service.dart';

class ProfileBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ProfileService>(
      () => ProfileService(Get.find<ApiClient>()),
      fenix: true,
    );
    Get.lazyPut<ProfileRepository>(
      () => ApiProfileRepository(Get.find<ProfileService>()),
      fenix: true,
    );
    Get.lazyPut<ProfileController>(() => ProfileController(Get.find()),
        fenix: true);
  }
}
