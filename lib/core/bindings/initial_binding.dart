import 'package:get/get.dart';

import '../../features/authentication/controllers/forgot_password_controller.dart';
import '../../features/authentication/controllers/login_controller.dart';
import '../../features/authentication/controllers/onboarding_controller.dart';
import '../repositories/auth_repository.dart';
import '../../features/dashboard/controllers/dashboard_controller.dart';
import '../repositories/dashboard_repository.dart';
import '../../features/menu/controllers/menu_controller.dart';
import '../repositories/menu_repository.dart';
import '../../features/notifications/controllers/notifications_controller.dart';
import '../repositories/notification_repository.dart';
import '../../features/orders/controllers/order_search_controller.dart';
import '../../features/orders/controllers/orders_controller.dart';
import '../repositories/order_repository.dart';
import '../../features/profile/controllers/app_settings_controller.dart';
import '../../features/profile/controllers/kitchen_profile_controller.dart';
import '../../features/profile/controllers/kitchen_reviews_controller.dart';
import '../../features/profile/controllers/profile_controller.dart';
import '../repositories/profile_repository.dart';
import '../../features/tiffin/controllers/tiffin_controller.dart';
import '../repositories/subscription_repository.dart';
import '../controllers/startup_controller.dart';
import '../layout/navigation_controller.dart';
import '../network/api_client.dart';
import '../network/network_manager.dart';
import '../notifications/fcm_service.dart';
import '../notifications/order_polling_service.dart';
import '../services/auth_service.dart';
import '../services/auth_session_service.dart';
import '../services/dashboard_service.dart';
import '../services/local_storage_service.dart';
import '../services/menu_service.dart';
import '../services/notification_service.dart';
import '../services/order_service.dart';
import '../services/profile_service.dart';
import '../services/tiffin_service.dart';

/// Centralized root binding that registers all core services, feature services,
/// repositories, and lazy-loaded controllers once at app start.
class InitialBinding extends Bindings {
  @override
  void dependencies() {
    // -------------------------------------------------------------------------
    // Core infrastructure (guarded to avoid duplicates after bootstrap())
    // ApiClient must be registered before services/repositories that depend on it.
    // -------------------------------------------------------------------------
    if (!Get.isRegistered<NetworkManager>()) {
      Get.put<NetworkManager>(NetworkManager(), permanent: true);
    }
    if (!Get.isRegistered<LocalStorageService>()) {
      Get.put<LocalStorageService>(LocalStorageService(), permanent: true);
    }
    if (!Get.isRegistered<AuthSessionService>()) {
      Get.put<AuthSessionService>(AuthSessionService(), permanent: true);
    }
    if (!Get.isRegistered<ApiClient>()) {
      Get.put<ApiClient>(ApiClient(), permanent: true);
    }
    if (!Get.isRegistered<StartupController>()) {
      Get.put<StartupController>(StartupController(), permanent: true);
    }
    if (!Get.isRegistered<NavigationController>()) {
      Get.put<NavigationController>(NavigationController(), permanent: true);
    }

    // -------------------------------------------------------------------------
    // Feature services (lazy-loaded, depend on ApiClient)
    // -------------------------------------------------------------------------
    Get.lazyPut<AuthService>(
      () => AuthService(Get.find<ApiClient>()),
      fenix: true,
    );
    Get.lazyPut<DashboardService>(
      () => DashboardService(Get.find<ApiClient>()),
      fenix: true,
    );
    Get.lazyPut<MenuService>(
      () => MenuService(Get.find<ApiClient>()),
      fenix: true,
    );
    Get.lazyPut<OrderService>(
      () => OrderService(Get.find<ApiClient>()),
      fenix: true,
    );
    Get.lazyPut<TiffinService>(
      () => TiffinService(Get.find<ApiClient>()),
      fenix: true,
    );
    Get.lazyPut<NotificationService>(
      () => NotificationService(Get.find<ApiClient>()),
      fenix: true,
    );
    Get.lazyPut<ProfileService>(
      () => ProfileService(Get.find<ApiClient>()),
      fenix: true,
    );

    // -------------------------------------------------------------------------
    // Repositories (lazy-loaded, depend on feature services)
    // -------------------------------------------------------------------------
    Get.lazyPut<AuthRepository>(
      () => ApiAuthRepository(
        Get.find<AuthService>(),
        Get.find<AuthSessionService>(),
      ),
      fenix: true,
    );
    Get.lazyPut<DashboardRepository>(
      () => ApiDashboardRepository(Get.find<DashboardService>()),
      fenix: true,
    );
    Get.lazyPut<MenuRepository>(
      () => ApiMenuRepository(Get.find<MenuService>()),
      fenix: true,
    );
    Get.lazyPut<OrderRepository>(
      () => ApiOrderRepository(Get.find<OrderService>()),
      fenix: true,
    );
    Get.lazyPut<SubscriptionRepository>(
      () => ApiSubscriptionRepository(Get.find<TiffinService>()),
      fenix: true,
    );
    Get.lazyPut<NotificationRepository>(
      () => ApiNotificationRepository(Get.find<NotificationService>()),
      fenix: true,
    );
    Get.lazyPut<ProfileRepository>(
      () => ApiProfileRepository(Get.find<ProfileService>()),
      fenix: true,
    );

    // -------------------------------------------------------------------------
    // Controllers (lazy-loaded on first Get.find() call)
    // -------------------------------------------------------------------------
    // Authentication
    Get.lazyPut<OnBoardingController>(
      () => OnBoardingController(),
      fenix: true,
    );
    Get.lazyPut<LoginController>(
      () => LoginController(),
      fenix: true,
    );
    Get.lazyPut<ForgotPasswordController>(
      () => ForgotPasswordController(),
      fenix: true,
    );

    // Main feature controllers
    Get.lazyPut<DashboardController>(
      () => DashboardController(Get.find<DashboardRepository>()),
      fenix: true,
    );
    Get.lazyPut<KitchenMenuController>(
      () => KitchenMenuController(Get.find<MenuRepository>()),
      fenix: true,
    );
    Get.lazyPut<OrdersController>(
      () => OrdersController(Get.find<OrderRepository>()),
      fenix: true,
    );
    Get.lazyPut<TiffinController>(
      () => TiffinController(Get.find<SubscriptionRepository>()),
      fenix: true,
    );
    Get.lazyPut<NotificationsController>(
      () => NotificationsController(Get.find<NotificationRepository>()),
      fenix: true,
    );
    Get.lazyPut<ProfileController>(
      () => ProfileController(Get.find<ProfileRepository>()),
      fenix: true,
    );

    // Screen-specific controllers (instantiated only when their screens open)
    Get.lazyPut<OrderSearchController>(
      () => OrderSearchController(Get.find<OrderRepository>()),
      fenix: true,
    );
    Get.lazyPut<KitchenProfileController>(
      () => KitchenProfileController(Get.find<ProfileRepository>()),
      fenix: true,
    );
    Get.lazyPut<KitchenReviewsController>(
      () => KitchenReviewsController(Get.find<MenuRepository>()),
      fenix: true,
    );
    Get.lazyPut<AppSettingsController>(
      () => AppSettingsController(Get.find<ProfileRepository>()),
      fenix: true,
    );

    if (!Get.isRegistered<OrderPollingService>()) {
      Get.put<OrderPollingService>(
        FcmService().orderPollingService,
        permanent: true,
      );
    }

    // On app startup, synchronize FCM token & broadcast topics only when logged in.
    final fcm = FcmService();
    if (Get.find<AuthSessionService>().isAuthenticated.value) {
      fcm.syncFcmTokenWithBackend();
      fcm.topicManager.syncTopics();
    }
  }
}
