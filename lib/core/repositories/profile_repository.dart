import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

import 'package:burrfy_kitchen/features/dashboard/models/business_setup_models.dart';
import 'package:burrfy_kitchen/features/profile/models/business_setup_request.dart';
import 'package:burrfy_kitchen/features/profile/models/kitchen_profile_model.dart';
import 'package:burrfy_kitchen/features/profile/models/kyc_document_data.dart';
import 'package:burrfy_kitchen/features/profile/models/restaurant_profile.dart';
import 'package:burrfy_kitchen/features/profile/models/schedule_slot_request.dart';
import 'package:burrfy_kitchen/features/profile/models/shop_profile_model.dart';
import 'package:burrfy_kitchen/features/profile/models/update_profile_request.dart';
import 'package:burrfy_kitchen/features/profile/models/update_shop_request.dart';
import '../services/profile_service.dart';

abstract class ProfileRepository {
  Future<RestaurantProfile> fetchProfile();
  Future<KitchenProfileModel> fetchKitchenProfile();
  Future<RestaurantProfile> saveProfile(RestaurantProfile profile);
  Future<void> updateAccountProfile(UpdateProfileRequest request);
  Future<void> toggleActiveStatus({bool useVendorEndpoint = false});
  Future<ActiveStatusResponse> toggleActiveStatusWithResult({
    bool useVendorEndpoint = false,
  });
  Future<void> updateBusinessSetup(BusinessSetupRequest request);
  Future<BusinessSetupResponse> updateBusinessSetupWithResult(
    BusinessSetupRequest request,
  );
  Future<void> addScheduleSlot(ScheduleSlotRequest request);
  Future<StoreScheduleResponse> addScheduleSlotWithResult(
    ScheduleSlotRequest request,
  );
  Future<void> removeScheduleSlot(int scheduleId);
  Future<String?> deleteScheduleSlot(int scheduleId);
  Future<ShopProfileModel> fetchShopProfile();
  Future<ShopProfileModel> updateShopProfile(UpdateShopRequest request);
  Future<KycDocumentData> fetchKycDocumentByUrl(String url);
  Future<bool> requestStoragePermission();
  Future<String> saveKycDocumentToStorage({
    required String title,
    required KycDocumentData doc,
  });
  Future<Uint8List> downloadKycDocument({
    required dynamic restaurantId,
    required String kycType,
    required String expires,
    required String signature,
  });
}

class ApiProfileRepository implements ProfileRepository {
  ApiProfileRepository(this._service);

  static const _storageChannel = MethodChannel('burrfy_kitchen/storage');

  final ProfileService _service;

  @override
  Future<RestaurantProfile> fetchProfile() async {
    final res = await _service.getProfile();
    return res.data!;
  }

  @override
  Future<KitchenProfileModel> fetchKitchenProfile() async {
    final res = await _service.getKitchenProfile();
    return res.data!;
  }

  @override
  Future<RestaurantProfile> saveProfile(RestaurantProfile profile) async {
    final parts = profile.ownerName.trim().split(RegExp(r'\s+'));
    final firstName = parts.isNotEmpty ? parts.first : 'Kitchen';
    final lastName = parts.length > 1 ? parts.sublist(1).join(' ') : 'Owner';

    await _service.updateProfile(
      UpdateProfileRequest(
        firstName: firstName,
        lastName: lastName,
        email: profile.email,
        phone: profile.phone,
      ),
    );
    return profile;
  }

  @override
  Future<void> updateAccountProfile(UpdateProfileRequest request) async {
    await _service.updateProfile(request);
  }

  @override
  Future<void> toggleActiveStatus({bool useVendorEndpoint = false}) async {
    await _service.toggleActiveStatus(useVendorEndpoint: useVendorEndpoint);
  }

  @override
  Future<ActiveStatusResponse> toggleActiveStatusWithResult({
    bool useVendorEndpoint = false,
  }) async {
    final res = await _service.toggleActiveStatusWithResult(
      useVendorEndpoint: useVendorEndpoint,
    );
    return res.data ?? const ActiveStatusResponse(active: false);
  }

  @override
  Future<void> updateBusinessSetup(BusinessSetupRequest request) async {
    await _service.updateBusinessSetup(request);
  }

  @override
  Future<BusinessSetupResponse> updateBusinessSetupWithResult(
    BusinessSetupRequest request,
  ) async {
    final res = await _service.updateBusinessSetupWithResult(request);
    return res.data ?? BusinessSetupResponse(message: res.message);
  }

  @override
  Future<void> addScheduleSlot(ScheduleSlotRequest request) async {
    await _service.addScheduleSlot(request);
  }

  @override
  Future<StoreScheduleResponse> addScheduleSlotWithResult(
    ScheduleSlotRequest request,
  ) async {
    final res = await _service.addScheduleSlotWithResult(request);
    return res.data ?? StoreScheduleResponse(message: res.message);
  }

  @override
  Future<void> removeScheduleSlot(int scheduleId) async {
    await _service.removeScheduleSlot(scheduleId);
  }

  @override
  Future<String?> deleteScheduleSlot(int scheduleId) async {
    final res = await _service.deleteScheduleSlot(scheduleId);
    return res.message;
  }

  @override
  Future<ShopProfileModel> fetchShopProfile() async {
    final res = await _service.getShopProfile();
    return res.data!;
  }

  @override
  Future<ShopProfileModel> updateShopProfile(UpdateShopRequest request) async {
    final res = await _service.updateShopProfile(request);
    return res.data!;
  }

  @override
  Future<KycDocumentData> fetchKycDocumentByUrl(String url) {
    return _service.fetchKycDocumentByUrl(url);
  }

  @override
  Future<bool> requestStoragePermission() async {
    if (!Platform.isAndroid) return true;
    final granted = await _storageChannel.invokeMethod<bool>(
      'requestStoragePermission',
    );
    return granted == true;
  }

  @override
  Future<String> saveKycDocumentToStorage({
    required String title,
    required KycDocumentData doc,
  }) async {
    final ext = doc.isPdf
        ? 'pdf'
        : (doc.contentType.contains('png') ? 'png' : 'jpg');
    final safeName = title
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '_');
    final fileName =
        '${safeName}_${DateTime.now().millisecondsSinceEpoch}.$ext';

    if (Platform.isAndroid) {
      final mimeType = doc.contentType.isNotEmpty
          ? doc.contentType.split(';').first.trim()
          : (doc.isPdf ? 'application/pdf' : 'image/jpeg');
      final savedPath = await _storageChannel.invokeMethod<String>(
        'saveToDownloads',
        <String, dynamic>{
          'fileName': fileName,
          'mimeType': mimeType,
          'bytes': doc.bytes,
        },
      );
      if (savedPath != null && savedPath.isNotEmpty) {
        return savedPath;
      }
    }

    final dir = await getDownloadsDirectory() ??
        await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/$fileName');
    await file.writeAsBytes(doc.bytes, flush: true);
    return file.path;
  }

  @override
  Future<Uint8List> downloadKycDocument({
    required dynamic restaurantId,
    required String kycType,
    required String expires,
    required String signature,
  }) {
    return _service.downloadKycDocument(
      restaurantId: restaurantId,
      kycType: kycType,
      expires: expires,
      signature: signature,
    );
  }
}
