import 'dart:typed_data';

import '../../features/profile/models/profile_api_models.dart';
import '../../features/profile/models/restaurant_profile.dart';
import '../network/api_client.dart';
import '../network/api_endpoints.dart';
import '../network/api_response.dart';

/// Handles Phase 1 Profile & Phase 5 Settings, Schedule, Shop & KYC endpoints.
class ProfileService {
  const ProfileService(this._client);

  final ApiClient _client;

  Future<ApiResponse<RestaurantProfile>> getProfile() {
    return _client.get<RestaurantProfile>(
      ApiEndpoints.profile,
      parser: (raw) =>
          RestaurantProfile.fromJson(Map<String, dynamic>.from(raw as Map)),
    );
  }

  Future<ApiResponse<void>> updateProfile(UpdateProfileRequest request) {
    return _client.post<void>(
      ApiEndpoints.updateProfile,
      data: <String, dynamic>{
        ...request.toJson(),
        '_method': 'PUT',
      },
    );
  }

  Future<ApiResponse<void>> toggleActiveStatus({
    bool useVendorEndpoint = false,
  }) {
    return _client.post<void>(
      useVendorEndpoint
          ? ApiEndpoints.vendorToggleActiveStatus
          : ApiEndpoints.toggleActiveStatus,
    );
  }

  Future<ApiResponse<void>> updateBusinessSetup(BusinessSetupRequest request) {
    return _client.post<void>(
      ApiEndpoints.updateBusinessSetup,
      data: <String, dynamic>{
        ...request.toJson(),
        '_method': 'PUT',
      },
    );
  }

  Future<ApiResponse<void>> addScheduleSlot(ScheduleSlotRequest request) {
    return _client.post<void>(
      ApiEndpoints.storeSchedule,
      data: request.toJson(),
    );
  }

  Future<ApiResponse<void>> removeScheduleSlot(dynamic scheduleId) {
    return _client.post<void>(
      ApiEndpoints.deleteSchedule(scheduleId),
      data: const <String, dynamic>{'_method': 'DELETE'},
    );
  }

  Future<ApiResponse<ShopProfileModel>> getShopProfile() {
    return _client.get<ShopProfileModel>(
      ApiEndpoints.shop,
      parser: ShopProfileModel.fromJson,
    );
  }

  Future<ApiResponse<ShopProfileModel>> updateShopProfile(
    UpdateShopRequest request,
  ) {
    return _client.uploadMultipart<ShopProfileModel>(
      ApiEndpoints.shop,
      fields: request.toFormFields(),
      filePaths: request.toFilePaths(),
      parser: ShopProfileModel.fromJson,
    );
  }

  Future<KycDocumentData> fetchKycDocumentByUrl(String url) async {
    final res = await _client.downloadBytesWithType(url);
    return KycDocumentData(bytes: res.bytes, contentType: res.contentType);
  }

  Future<Uint8List> downloadKycDocument({
    required dynamic restaurantId,
    required String kycType,
    required String expires,
    required String signature,
  }) {
    return _client.downloadBytes(
      ApiEndpoints.downloadKycDocument(restaurantId, kycType),
      queryParameters: <String, dynamic>{
        'expires': expires,
        'signature': signature,
      },
    );
  }
}
