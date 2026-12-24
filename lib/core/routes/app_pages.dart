import 'package:get/get.dart';

import '../../features/authentication/screens/forgot_password/forgot_password_screen.dart';
import '../../features/authentication/screens/forgot_password/reset_password_screen.dart';
import '../../features/authentication/screens/login/login_screen.dart';
import '../../features/authentication/screens/onboarding/onboarding_screen.dart';
import '../../features/dashboard/screens/withdraw_screen.dart';
import '../../features/menu/repositories/menu_repository.dart';
import '../../features/menu/screens/menu/menu_screen.dart';
import '../../features/notifications/screens/notifications_screen.dart';
import '../../features/orders/controllers/order_search_controller.dart';
import '../../features/orders/repositories/order_repository.dart';
import '../../features/orders/screens/order_details/order_details_screen.dart';
import '../../features/orders/screens/order_search/order_search_screen.dart';
import '../../features/profile/controllers/kitchen_reviews_controller.dart';
import '../../features/profile/screens/edit_profile/edit_profile_screen.dart';
import '../../features/profile/screens/kitchen_reviews/kitchen_reviews_screen.dart';
import '../../features/tiffin/screens/daily_prep/daily_prep_screen.dart';
import '../../features/tiffin/screens/subscription_details/subscription_details_screen.dart';
import '../../features/tiffin/screens/tiffin_plans/tiffin_plans_screen.dart';
import '../../navigation_menu.dart';
import 'app_routes.dart';

class AppPages {
  AppPages._();

  static final pages = <GetPage>[
    GetPage(name: Routes.onboarding, page: () => const OnBoardingScreen()),
    GetPage(name: Routes.login, page: () => const LoginScreen()),
    GetPage(
        name: Routes.forgotPassword, page: () => const ForgotPasswordScreen()),
    GetPage(
        name: Routes.resetPassword, page: () => const ResetPasswordScreen()),
    GetPage(name: Routes.shell, page: () => const NavigationMenu()),
    GetPage(
      name: Routes.orderSearch,
      page: () => const OrderSearchScreen(),
      binding: BindingsBuilder(() {
        Get.lazyPut<OrderSearchController>(
          () => OrderSearchController(Get.find<OrderRepository>()),
        );
      }),
    ),
    GetPage(
        name: Routes.orderDetails, page: () => const OrderDetailsScreen()),
    GetPage(
        name: Routes.subscriptionDetails,
        page: () => const SubscriptionDetailsScreen()),
    GetPage(name: Routes.tiffinPrep, page: () => const DailyPrepScreen()),
    GetPage(name: Routes.tiffinPlans, page: () => const TiffinPlansScreen()),
    GetPage(name: Routes.menu, page: () => const MenuScreen()),
    GetPage(
        name: Routes.notifications, page: () => const NotificationsScreen()),
    GetPage(name: Routes.editProfile, page: () => const EditProfileScreen()),
    GetPage(name: Routes.withdraw, page: () => const WithdrawScreen()),
    GetPage(
      name: Routes.kitchenReviews,
      page: () => const KitchenReviewsScreen(),
      binding: BindingsBuilder(() {
        Get.lazyPut<KitchenReviewsController>(
          () => KitchenReviewsController(Get.find<MenuRepository>()),
        );
      }),
    ),
  ];
}
