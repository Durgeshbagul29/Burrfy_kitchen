import 'package:get/get.dart';

import '../../config/app_config.dart';
import '../../services/local_storage_service.dart';
import 'package:burrfy_kitchen/features/authentication/models/kitchen_base_url_keys.dart';

/// Resolves relative image filenames returned by APIs into full URLs using
/// the `base_urls` saved locally from `GET /api/v1/kitchen/me`.
class ImageUrlHelper {
  ImageUrlHelper._();

  static String? resolve(
    String? raw, {
    required String baseUrlKey,
    String? fallbackSubFolder,
  }) {
    final cleanedRaw = raw?.trim();
    if (cleanedRaw == null || cleanedRaw.isEmpty || cleanedRaw == 'null') {
      return null;
    }
    if (cleanedRaw.startsWith('http://') || cleanedRaw.startsWith('https://')) {
      return cleanedRaw;
    }

    final cleanPath = cleanedRaw.replaceAll(RegExp(r'^/+'), '');

    String? savedBase;
    if (Get.isRegistered<LocalStorageService>()) {
      savedBase = Get.find<LocalStorageService>().getBaseUrl(baseUrlKey);
    }

    if (savedBase != null && savedBase.isNotEmpty) {
      final normalizedBase = savedBase.replaceAll(RegExp(r'/+$'), '');
      if (cleanPath.startsWith('storage/')) {
        final origin = _extractOrigin(normalizedBase);
        if (origin != null) return '$origin/$cleanPath';
      }
      return '$normalizedBase/$cleanPath';
    }

    // Safe fallback if /kitchen/me base_urls haven't been saved yet.
    final fallbackOrigin = AppConfig.baseUrl.replaceAll(RegExp(r'/+$'), '');
    if (fallbackOrigin.isEmpty) return cleanedRaw;
    if (cleanPath.startsWith('storage/')) {
      return '$fallbackOrigin/$cleanPath';
    }
    if (fallbackSubFolder != null && fallbackSubFolder.isNotEmpty) {
      final folder = fallbackSubFolder.replaceAll(RegExp(r'^/+|/+$'), '');
      return '$fallbackOrigin/storage/app/public/$folder/$cleanPath';
    }
    return '$fallbackOrigin/$cleanPath';
  }

  static String? product(String? raw) => resolve(
        raw,
        baseUrlKey: KitchenBaseUrlKeys.productImageUrl,
        fallbackSubFolder: 'product',
      );

  static String? customer(String? raw) => resolve(
        raw,
        baseUrlKey: KitchenBaseUrlKeys.customerImageUrl,
        fallbackSubFolder: 'profile',
      );

  static String? banner(String? raw) => resolve(
        raw,
        baseUrlKey: KitchenBaseUrlKeys.bannerImageUrl,
        fallbackSubFolder: 'banner',
      );

  static String? category(String? raw) => resolve(
        raw,
        baseUrlKey: KitchenBaseUrlKeys.categoryImageUrl,
        fallbackSubFolder: 'category',
      );

  static String? review(String? raw) => resolve(
        raw,
        baseUrlKey: KitchenBaseUrlKeys.reviewImageUrl,
        fallbackSubFolder: 'review',
      );

  static String? notification(String? raw) => resolve(
        raw,
        baseUrlKey: KitchenBaseUrlKeys.notificationImageUrl,
        fallbackSubFolder: 'notification',
      );

  static String? restaurant(String? raw) => resolve(
        raw,
        baseUrlKey: KitchenBaseUrlKeys.restaurantImageUrl,
        fallbackSubFolder: 'restaurant',
      );

  static String? vendor(String? raw) => resolve(
        raw,
        baseUrlKey: KitchenBaseUrlKeys.vendorImageUrl,
        fallbackSubFolder: 'vendor',
      );

  static String? restaurantCover(String? raw) => resolve(
        raw,
        baseUrlKey: KitchenBaseUrlKeys.restaurantCoverPhotoUrl,
        fallbackSubFolder: 'restaurant/cover',
      );

  static String? deliveryMan(String? raw) => resolve(
        raw,
        baseUrlKey: KitchenBaseUrlKeys.deliveryManImageUrl,
        fallbackSubFolder: 'delivery-man',
      );

  static String? chat(String? raw) => resolve(
        raw,
        baseUrlKey: KitchenBaseUrlKeys.chatImageUrl,
        fallbackSubFolder: 'conversation',
      );

  static String? campaign(String? raw) => resolve(
        raw,
        baseUrlKey: KitchenBaseUrlKeys.campaignImageUrl,
        fallbackSubFolder: 'campaign',
      );

  static String? businessLogo(String? raw) => resolve(
        raw,
        baseUrlKey: KitchenBaseUrlKeys.businessLogoUrl,
        fallbackSubFolder: 'business',
      );

  static String? ticket(String? raw) => resolve(
        raw,
        baseUrlKey: KitchenBaseUrlKeys.ticketImageUrl,
        fallbackSubFolder: 'support_tickets',
      );

  static String? tiffin(String? raw) => resolve(
        raw,
        baseUrlKey: KitchenBaseUrlKeys.tiffinImageUrl,
        fallbackSubFolder: 'tiffin',
      );

  static String? _extractOrigin(String url) {
    final uri = Uri.tryParse(url);
    if (uri == null || !uri.hasScheme || uri.host.isEmpty) return null;
    return uri.hasPort
        ? '${uri.scheme}://${uri.host}:${uri.port}'
        : '${uri.scheme}://${uri.host}';
  }
}
