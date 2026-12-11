import 'package:get/get.dart';

import '../../features/orders/screens/order_details_screen.dart';
import '../../features/profile/screens/edit_profile_screen.dart';
import '../../features/tiffin/screens/daily_prep_screen.dart';
import '../../features/tiffin/screens/subscription_details_screen.dart';
import '../layout/responsive_shell.dart';
import 'app_routes.dart';

class AppPages {
  AppPages._();

  static final pages = <GetPage>[
    GetPage(name: Routes.shell, page: () => const ResponsiveShell()),
    GetPage(
        name: Routes.orderDetails, page: () => const OrderDetailsScreen()),
    GetPage(
        name: Routes.subscriptionDetails,
        page: () => const SubscriptionDetailsScreen()),
    GetPage(name: Routes.tiffinPrep, page: () => const DailyPrepScreen()),
    GetPage(name: Routes.editProfile, page: () => const EditProfileScreen()),
  ];
}
