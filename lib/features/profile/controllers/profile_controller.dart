import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:burrfy_kitchen/core/config/app_config.dart';
import 'package:burrfy_kitchen/core/layout/navigation_controller.dart';
import 'package:burrfy_kitchen/core/network/api_exceptions.dart';
import 'package:burrfy_kitchen/core/routes/app_routes.dart';
import 'package:burrfy_kitchen/core/services/auth_session_service.dart';
import 'package:burrfy_kitchen/core/services/local_storage_service.dart';
import 'package:burrfy_kitchen/features/authentication/models/change_password_request.dart';
import 'package:burrfy_kitchen/features/profile/models/kyc_document_data.dart';
import 'package:burrfy_kitchen/features/profile/models/restaurant_profile.dart';
import 'package:burrfy_kitchen/features/profile/models/update_shop_request.dart';
import 'package:burrfy_kitchen/core/repositories/auth_repository.dart';
import 'kitchen_profile_controller.dart';
import '../../../core/widgets/app_confirmation_dialog.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../../core/repositories/profile_repository.dart';

class ProfileController extends GetxController {
  ProfileController(this._repo);

  final ProfileRepository _repo;

  final profile = Rxn<RestaurantProfile>();
  final isLoading = true.obs;
  final isSaving = false.obs;
  final isDownloadingDoc = false.obs;
  final isLoggingOut = false.obs;
  final isTogglingStatus = false.obs;
  final errorMessage = RxnString();
  final themeMode = ThemeMode.light.obs;

  // Edit Shop Form state
  final editFormKey = GlobalKey<FormState>();
  final shopNameController = TextEditingController();
  final shopPhoneController = TextEditingController();
  final shopAddressController = TextEditingController();
  final shopTaxController = TextEditingController();
  final shopFoodLicenceController = TextEditingController();
  final shopGstNoController = TextEditingController();
  final shopAadharController = TextEditingController();

  // Edit Shop image/document local file paths
  final selectedLogoPath = RxnString();
  final selectedCoverPath = RxnString();
  final selectedAadharFrontPath = RxnString();
  final selectedAadharBackPath = RxnString();
  final selectedFoodLicenseDocPath = RxnString();

  @override
  void onInit() {
    super.onInit();
    if (Get.isRegistered<LocalStorageService>()) {
      themeMode.value = Get.find<LocalStorageService>().themeMode;
    }
    load();
  }

  @override
  void onClose() {
    for (final c in [
      shopNameController,
      shopPhoneController,
      shopAddressController,
      shopTaxController,
      shopFoodLicenceController,
      shopGstNoController,
      shopAadharController,
    ]) {
      c.dispose();
    }
    super.onClose();
  }

  void openEditProfile() {
    final p = profile.value;
    if (p == null) return;
    shopNameController.text = p.name;
    shopPhoneController.text = p.phone;
    shopAddressController.text = p.address;
    shopTaxController.text =
        p.tax % 1 == 0 ? p.tax.toInt().toString() : p.tax.toString();
    shopFoodLicenceController.text = p.foodLicenceNo ?? '';
    shopGstNoController.text = p.gstNo ?? '';
    shopAadharController.text = p.aadharNumber ?? '';
    clearSelectedShopFiles();
    Get.toNamed(Routes.editProfile);
  }

  void clearSelectedShopFiles() {
    selectedLogoPath.value = null;
    selectedCoverPath.value = null;
    selectedAadharFrontPath.value = null;
    selectedAadharBackPath.value = null;
    selectedFoodLicenseDocPath.value = null;
  }

  String? validateRequired(String? v, String label) =>
      (v == null || v.trim().isEmpty) ? '$label is required' : null;

  String? validateAddress(String? v) =>
      (v == null || v.trim().length < 5) ? 'Enter the full address' : null;

  Future<void> submitEditShopForm() async {
    if (!(editFormKey.currentState?.validate() ?? false)) return;
    final ok = await updateShopProfile(
      UpdateShopRequest(
        name: shopNameController.text.trim(),
        address: shopAddressController.text.trim(),
        contact: shopPhoneController.text.trim(),
        tax: shopTaxController.text.trim().isEmpty
            ? '0'
            : shopTaxController.text.trim(),
        foodLicenceNo: shopFoodLicenceController.text.trim(),
        gstNo: shopGstNoController.text.trim(),
        aadharNumber: shopAadharController.text.trim(),
        imagePath: selectedLogoPath.value,
        photoPath: selectedCoverPath.value,
        aadharFrontPath: selectedAadharFrontPath.value,
        aadharBackPath: selectedAadharBackPath.value,
        foodLicenseDocumentPath: selectedFoodLicenseDocPath.value,
      ),
      showSuccessSnackbar: false,
    );
    if (ok) {
      clearSelectedShopFiles();
      if (Get.isSnackbarOpen) Get.closeCurrentSnackbar();
      Get.back<void>();
      AppSnackbar.success('Saved', 'Kitchen data updated successfully!');
    }
  }

  Future<void> load() async {
    isLoading.value = true;
    errorMessage.value = null;
    try {
      final shop = await _repo.fetchShopProfile();
      var loaded = RestaurantProfile.fromShop(shop);
      try {
        final kitchenProfile = await _repo.fetchKitchenProfile();
        final restaurant = kitchenProfile.restaurant;
        if (restaurant != null) {
          loaded = loaded.copyWith(isOpen: restaurant.active);
        }
        if (Get.isRegistered<KitchenProfileController>()) {
          Get.find<KitchenProfileController>().kitchenProfile.value =
              kitchenProfile;
        }
      } catch (_) {
        // Keep shop profile data if kitchen profile status fetch fails.
      }
      profile.value = loaded;
    } on ApiException catch (e) {
      errorMessage.value = e.message;
      AppSnackbar.error('Could not load profile', e.message);
    } catch (_) {
      errorMessage.value = 'Could not load profile. Please try again.';
      AppSnackbar.error('Could not load profile', 'Please try again.');
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> updateShopProfile(
    UpdateShopRequest request, {
    String? message,
    bool showSuccessSnackbar = true,
  }) async {
    isSaving.value = true;
    try {
      final shop = await _repo.updateShopProfile(request);
      final current = profile.value;
      profile.value = current != null
          ? current.mergeShop(shop)
          : RestaurantProfile.fromShop(shop);
      if (showSuccessSnackbar) {
        AppSnackbar.success(
          'Saved',
          message ?? 'Kitchen data updated successfully!',
        );
      }
      return true;
    } on ApiException catch (e) {
      AppSnackbar.error('Update failed', e.message);
      return false;
    } catch (_) {
      AppSnackbar.error('Update failed', 'Could not update shop profile.');
      return false;
    } finally {
      isSaving.value = false;
    }
  }

  Future<KycDocumentData> fetchKycDocument(String url) {
    return _repo.fetchKycDocumentByUrl(url);
  }

  Future<void> downloadKycDocument({
    required String title,
    required KycDocumentData doc,
  }) async {
    if (isDownloadingDoc.value) return;
    isDownloadingDoc.value = true;
    try {
      final allowed = await _repo.requestStoragePermission();
      if (!allowed) {
        AppSnackbar.error(
          'Permission required',
          'Please allow storage permission to save the document.',
        );
        return;
      }
      final savedLocation = await _repo.saveKycDocumentToStorage(
        title: title,
        doc: doc,
      );
      AppSnackbar.success(
        'Downloaded',
        'Saved to internal storage: $savedLocation',
      );
    } catch (_) {
      AppSnackbar.error(
        'Download failed',
        'Could not save document to internal storage.',
      );
    } finally {
      isDownloadingDoc.value = false;
    }
  }

  Future<bool> saveProfile(RestaurantProfile updated, {String? message}) async {
    isSaving.value = true;
    try {
      profile.value = await _repo.saveProfile(updated);
      AppSnackbar.success('Saved', message ?? 'Profile updated successfully.');
      return true;
    } catch (e) {
      AppSnackbar.error('Save failed', 'Could not update profile.');
      return false;
    } finally {
      isSaving.value = false;
    }
  }

  Future<void> setOpen(bool open) async {
    if (isTogglingStatus.value) return;
    if (!open) {
      final ok = await AppConfirmationDialog.show(
        title: 'Close restaurant?',
        message: 'You will stop receiving new orders until you open again.',
        confirmText: 'Close Restaurant',
        destructive: true,
      );
      if (!ok) return;
    }
    isTogglingStatus.value = true;
    try {
      await _repo.toggleActiveStatus();
      var actualOpen = open;
      try {
        final kitchenProfile = await _repo.fetchKitchenProfile();
        final restaurant = kitchenProfile.restaurant;
        if (restaurant != null) {
          actualOpen = restaurant.active;
        }
        if (Get.isRegistered<KitchenProfileController>()) {
          Get.find<KitchenProfileController>().kitchenProfile.value =
              kitchenProfile;
        }
      } catch (_) {
        // Fall back to requested state if refresh fails.
      }
      final current = profile.value;
      if (current != null) {
        profile.value = current.copyWith(isOpen: actualOpen);
      }
      AppSnackbar.info(
        actualOpen ? 'Restaurant is open' : 'Restaurant is closed',
        actualOpen ? 'You are now accepting orders.' : 'New orders are paused.',
      );
    } on ApiException catch (e) {
      AppSnackbar.error('Update failed', e.message);
    } catch (_) {
      AppSnackbar.error('Update failed', 'Could not update restaurant status.');
    } finally {
      isTogglingStatus.value = false;
    }
  }

  Future<void> cycleLogo(int variants) {
    final current = profile.value;
    if (current == null) return Future.value();
    return saveProfile(
      current.copyWith(logoVariant: (current.logoVariant + 1) % variants),
      message: 'Logo updated.',
    );
  }

  Future<void> cycleCover(int variants) {
    final current = profile.value;
    if (current == null) return Future.value();
    return saveProfile(
      current.copyWith(coverVariant: (current.coverVariant + 1) % variants),
      message: 'Cover image updated.',
    );
  }

  void setThemeMode(ThemeMode mode) {
    themeMode.value = mode;
    Get.changeThemeMode(mode);
    if (Get.isRegistered<LocalStorageService>()) {
      Get.find<LocalStorageService>().setThemeMode(mode);
    }
  }

  Future<bool> changePassword(String current, String next) async {
    try {
      if (AppConfig.isBaseUrlConfigured && Get.isRegistered<AuthRepository>()) {
        await Get.find<AuthRepository>().changePassword(
          ChangePasswordRequest(
            currentPassword: current,
            password: next,
            confirmPassword: next,
          ),
        );
      } else {
        await Future<void>.delayed(const Duration(milliseconds: 500));
      }
      AppSnackbar.success('Password changed', 'Your password has been updated.');
      return true;
    } on ApiException catch (e) {
      AppSnackbar.error('Password change failed', e.message);
      return false;
    } catch (_) {
      AppSnackbar.error(
        'Password change failed',
        'Could not update your password.',
      );
      return false;
    }
  }

  Future<void> logout() async {
    if (isLoggingOut.value) return;

    final ok = await AppConfirmationDialog.show(
      title: 'Log out?',
      message: 'You will need to sign in again to manage your kitchen.',
      confirmText: 'Log Out',
      destructive: true,
      icon: Icons.logout_rounded,
    );
    if (!ok || isLoggingOut.value) return;

    isLoggingOut.value = true;
    try {
      if (AppConfig.isBaseUrlConfigured && Get.isRegistered<AuthRepository>()) {
        await Get.find<AuthRepository>().logout();
      } else if (Get.isRegistered<AuthSessionService>()) {
        await Get.find<AuthSessionService>().clearSession();
      }
      _completeLogout('You have been signed out.');
    } on UnauthorizedException {
      if (Get.isRegistered<AuthSessionService>()) {
        await Get.find<AuthSessionService>().clearSession();
      }
      _completeLogout('Your session has expired. Please sign in again.');
    } on ApiException catch (e) {
      AppSnackbar.error('Logout failed', e.message);
    } catch (_) {
      AppSnackbar.error('Logout failed', 'Could not log out. Please try again.');
    } finally {
      isLoggingOut.value = false;
    }
  }

  void _completeLogout(String message) {
    profile.value = null;
    errorMessage.value = null;
    if (Get.isRegistered<KitchenProfileController>()) {
      final kp = Get.find<KitchenProfileController>();
      kp.kitchenProfile.value = null;
      kp.errorMessage.value = null;
    }
    if (Get.isRegistered<NavigationController>()) {
      Get.find<NavigationController>().resetToDashboard();
    }
    if (Get.currentRoute != Routes.login) {
      Get.offAllNamed(Routes.login);
    }
    AppSnackbar.info('Logged out', message);
  }
}
