import 'package:get/get.dart';

import '../../../core/network/api_client.dart';
import '../../../core/services/auth_session_service.dart';
import '../controllers/forgot_password_controller.dart';
import '../controllers/login_controller.dart';
import '../controllers/onboarding_controller.dart';
import '../repositories/auth_repository.dart';
import '../services/auth_service.dart';

class AuthenticationBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AuthService>(
      () => AuthService(Get.find<ApiClient>()),
      fenix: true,
    );
    Get.lazyPut<AuthRepository>(
      () => ApiAuthRepository(
        Get.find<AuthService>(),
        Get.find<AuthSessionService>(),
      ),
      fenix: true,
    );
    Get.lazyPut<OnBoardingController>(() => OnBoardingController(), fenix: true);
    Get.lazyPut<LoginController>(() => LoginController(), fenix: true);
    Get.lazyPut<ForgotPasswordController>(
      () => ForgotPasswordController(),
      fenix: true,
    );
  }
}
