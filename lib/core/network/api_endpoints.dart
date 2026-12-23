/// Centralized API endpoint definitions extracted from the Kitchen App
/// Postman collection, organized by feature/module.
class ApiEndpoints {
  ApiEndpoints._();

  static const String _kitchenPrefix = '/api/v1/kitchen';
  static const String _vendorPrefix = '/api/v1/vendor';

  // ---------------------------------------------------------------------------
  // Authentication & Account (Phase 1)
  // ---------------------------------------------------------------------------
  static const String login = '$_kitchenPrefix/auth/login';
  static const String logout = '$_kitchenPrefix/auth/logout';
  static const String forgotPassword = '$_kitchenPrefix/auth/forgot-password';
  static const String verifyResetToken = '$_kitchenPrefix/auth/verify-token';
  static const String resetPassword = '$_kitchenPrefix/auth/reset-password';
  static const String me = '$_kitchenPrefix/me';
  static const String profile = '$_kitchenPrefix/profile';
  static const String updateProfile = '$_kitchenPrefix/update-profile';
  static const String changePassword = '$_kitchenPrefix/change-password';
  static const String updateFcmToken = '$_kitchenPrefix/update-fcm-token';
  static const String vendorUpdateFcmToken = '$_vendorPrefix/update-fcm-token';

  // ---------------------------------------------------------------------------
  // Notifications (Phase 1)
  // ---------------------------------------------------------------------------
  static const String notifications = '$_kitchenPrefix/notifications';
  static const String vendorNotifications = '$_vendorPrefix/notifications';

  // ---------------------------------------------------------------------------
  // Orders & Alerts (Phase 2)
  // ---------------------------------------------------------------------------
  static const String unseenOrders = '$_kitchenPrefix/orders/unseen';
  static const String markOrdersSeen = '$_kitchenPrefix/orders/mark-seen';
  static const String currentOrders = '$_kitchenPrefix/current-orders';
  static const String allOrders = '$_kitchenPrefix/all-orders';
  static const String completedOrders = '$_kitchenPrefix/completed-orders';
  static const String searchOrders = '$_kitchenPrefix/orders/search';
  static const String orderDetailsLegacy = '$_kitchenPrefix/order-details';
  static const String updateOrderStatus = '$_kitchenPrefix/update-order-status';

  static String orderDetails(dynamic orderId) =>
      '$_kitchenPrefix/orders/$orderId';
  static String orderPaymentReference(dynamic orderId) =>
      '$_kitchenPrefix/orders/$orderId/payment-reference';
  static String orderInvoice(dynamic orderId) =>
      '$_kitchenPrefix/orders/$orderId/invoice';

  // ---------------------------------------------------------------------------
  // Menu: Categories, Attributes, Products, Add-ons & Reviews (Phase 3)
  // ---------------------------------------------------------------------------
  static const String categories = '$_kitchenPrefix/categories';
  static String categoryChildren(dynamic categoryId) =>
      '$_kitchenPrefix/categories/$categoryId/children';

  static const String attributes = '$_kitchenPrefix/attributes';
  static const String vendorAttributes = '$_vendorPrefix/attributes';

  static const String productsList = '$_kitchenPrefix/get-products-list';
  static const String searchProducts = '$_kitchenPrefix/product/search';
  static const String storeProduct = '$_kitchenPrefix/product/store';
  static const String updateProductLegacy = '$_kitchenPrefix/product/update';
  static const String toggleProductStatusLegacy =
      '$_kitchenPrefix/product/status';
  static const String deleteProductLegacy = '$_kitchenPrefix/product/delete';

  static String productDetails(dynamic productId) =>
      '$_kitchenPrefix/product/$productId';
  static String updateProduct(dynamic productId) =>
      '$_kitchenPrefix/product/$productId';
  static String toggleProductStatus(dynamic productId) =>
      '$_kitchenPrefix/product/$productId/status';
  static String notifyProductAvailable(dynamic productId) =>
      '$_kitchenPrefix/product/$productId/notify';
  static String deleteProduct(dynamic productId) =>
      '$_kitchenPrefix/product/$productId';

  static const String addons = '$_kitchenPrefix/addon';
  static const String storeAddon = '$_kitchenPrefix/addon/store';
  static const String updateAddon = '$_kitchenPrefix/addon/update';
  static const String toggleAddonStatus = '$_kitchenPrefix/addon/status';
  static const String deleteAddon = '$_kitchenPrefix/addon/delete';

  static const String vendorAddons = '$_vendorPrefix/addon';
  static const String vendorStoreAddon = '$_vendorPrefix/addon/store';
  static const String vendorUpdateAddon = '$_vendorPrefix/addon/update';
  static const String vendorToggleAddonStatus = '$_vendorPrefix/addon/status';
  static const String vendorDeleteAddon = '$_vendorPrefix/addon/delete';

  static const String productReviews = '$_kitchenPrefix/product/reviews';
  static const String restaurantReviews = '$_kitchenPrefix/reviews';
  static const String vendorProductReviews = '$_vendorPrefix/product/reviews';

  // ---------------------------------------------------------------------------
  // Tiffin Service (Phase 4)
  // ---------------------------------------------------------------------------
  static const String tiffinDurations = '$_kitchenPrefix/tiffin/durations';
  static const String tiffinPlans = '$_kitchenPrefix/tiffin/plans';
  static String tiffinPlanDetails(dynamic planId) =>
      '$_kitchenPrefix/tiffin/plans/$planId';
  static String updateTiffinPlan(dynamic planId) =>
      '$_kitchenPrefix/tiffin/plans/$planId';
  static String deleteTiffinPlan(dynamic planId) =>
      '$_kitchenPrefix/tiffin/plans/$planId';

  static const String tiffinSubscriptions =
      '$_kitchenPrefix/tiffin/subscriptions';
  static String tiffinSubscriptionDetails(dynamic subscriptionId) =>
      '$_kitchenPrefix/tiffin/subscriptions/$subscriptionId';
  static const String tiffinDeliveries = '$_kitchenPrefix/tiffin/deliveries';

  // ---------------------------------------------------------------------------
  // Dashboard, Settings, Shop/KYC & Wallet (Phase 5)
  // ---------------------------------------------------------------------------
  static const String dashboardOrderStats =
      '$_kitchenPrefix/dashboard/order-stats';
  static const String dashboardEarnings = '$_kitchenPrefix/dashboard/earnings';
  static const String dashboardTopFoods = '$_kitchenPrefix/dashboard/top-foods';

  static const String toggleActiveStatus =
      '$_kitchenPrefix/update-active-status';
  static const String vendorToggleActiveStatus =
      '$_vendorPrefix/update-active-status';
  static const String updateBusinessSetup =
      '$_kitchenPrefix/update-business-setup';
  static const String storeSchedule = '$_kitchenPrefix/schedule/store';
  static String deleteSchedule(dynamic scheduleId) =>
      '$_kitchenPrefix/schedule/$scheduleId';

  static const String shop = '$_kitchenPrefix/shop';
  static String downloadKycDocument(dynamic restaurantId, String kycType) =>
      '$_kitchenPrefix/shop/kyc/$restaurantId/$kycType';

  static const String wallet = '$_kitchenPrefix/wallet';
  static const String earningInfo = '$_kitchenPrefix/earning-info';
  static const String updateBankInfo = '$_kitchenPrefix/update-bank-info';
  static const String withdrawList = '$_kitchenPrefix/get-withdraw-list';
  static const String requestWithdraw = '$_kitchenPrefix/request-withdraw';
  static String cancelWithdraw(dynamic withdrawId) =>
      '$_kitchenPrefix/withdraw/$withdrawId';
}
