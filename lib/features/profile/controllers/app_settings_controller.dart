import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:burrfy_kitchen/core/network/api_exceptions.dart';
import 'package:burrfy_kitchen/core/repositories/profile_repository.dart';
import 'package:burrfy_kitchen/core/services/local_storage_service.dart';
import 'package:burrfy_kitchen/core/widgets/app_confirmation_dialog.dart';
import 'package:burrfy_kitchen/core/widgets/app_snackbar.dart';
import 'package:burrfy_kitchen/features/profile/models/kitchen_profile_model.dart';
import 'package:burrfy_kitchen/features/profile/models/kitchen_restaurant_info.dart';
import 'package:burrfy_kitchen/features/profile/models/update_profile_request.dart';
import 'kitchen_profile_controller.dart';
import 'profile_controller.dart';

/// Controller for the App Settings screen.
///
/// Wires together:
/// - Persisted theme preference (`LocalStorageService` + `Get.changeThemeMode`)
/// - Account profile update (`PUT /api/v1/kitchen/update-profile`)
/// - Password change (`POST /api/v1/kitchen/change-password`)
/// - Restaurant active status toggle (`POST /api/v1/kitchen/update-active-status`)
class AppSettingsController extends GetxController {
  AppSettingsController(this._profileRepo);

  final ProfileRepository _profileRepo;

  final themeMode = ThemeMode.light.obs;
  final isLoading = false.obs;
  final isUpdatingProfile = false.obs;
  final isUpdatingPassword = false.obs;
  final isTogglingStatus = false.obs;

  final kitchenProfile = Rxn<KitchenProfileModel>();

  KitchenRestaurantInfo? get restaurant => kitchenProfile.value?.restaurant;

  /// True when the signed-in actor has permission to manage restaurant setup.
  bool get canManageRestaurantSetup {
    final profile = kitchenProfile.value;
    if (profile == null) return true;
    final userType = (profile.userType ?? '').toLowerCase();
    if (userType == 'owner' || userType == 'vendor' || userType.isEmpty) {
      return true;
    }
    return profile.modules.isEmpty ||
        profile.modules.contains('restaurant_setup');
  }

  @override
  void onInit() {
    super.onInit();
    if (Get.isRegistered<LocalStorageService>()) {
      themeMode.value = Get.find<LocalStorageService>().themeMode;
    } else if (Get.isRegistered<ProfileController>()) {
      themeMode.value = Get.find<ProfileController>().themeMode.value;
    }
    loadSettingsData();
  }

  Future<void> loadSettingsData({bool silent = false}) async {
    if (isLoading.value) return;
    isLoading.value = true;
    try {
      final fetched = await _profileRepo.fetchKitchenProfile();
      kitchenProfile.value = fetched;
      if (Get.isRegistered<KitchenProfileController>()) {
        Get.find<KitchenProfileController>().kitchenProfile.value = fetched;
      }
    } on ApiException catch (e) {
      if (!silent) {
        AppSnackbar.error('Could not load settings', e.message);
      }
    } catch (_) {
      if (!silent) {
        AppSnackbar.error(
          'Could not load settings',
          'Please pull down to retry.',
        );
      }
    } finally {
      isLoading.value = false;
    }
  }

  void setThemeMode(ThemeMode mode) {
    themeMode.value = mode;
    if (Get.isRegistered<ProfileController>()) {
      Get.find<ProfileController>().setThemeMode(mode);
    } else {
      Get.changeThemeMode(mode);
      if (Get.isRegistered<LocalStorageService>()) {
        Get.find<LocalStorageService>().setThemeMode(mode);
      }
    }
  }

  Future<bool> updateAccountProfile({
    required String firstName,
    required String lastName,
    required String email,
    required String phone,
  }) async {
    if (isUpdatingProfile.value) return false;
    isUpdatingProfile.value = true;
    try {
      final request = UpdateProfileRequest(
        firstName: firstName.trim(),
        lastName: lastName.trim(),
        email: email.trim(),
        phone: phone.trim(),
      );
      await _profileRepo.updateAccountProfile(request);
      if (Get.isRegistered<LocalStorageService>()) {
        await Get.find<LocalStorageService>().saveUserInfo(
          name: '${request.firstName} ${request.lastName}'.trim(),
          email: request.email,
        );
      }
      await loadSettingsData(silent: true);
      AppSnackbar.success(
        'Profile updated',
        'Your account details have been saved.',
      );
      return true;
    } on ApiException catch (e) {
      AppSnackbar.error('Update failed', e.message);
      return false;
    } catch (_) {
      AppSnackbar.error(
        'Update failed',
        'Could not update account details.',
      );
      return false;
    } finally {
      isUpdatingProfile.value = false;
    }
  }

  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    if (isUpdatingPassword.value) return false;
    isUpdatingPassword.value = true;
    try {
      if (Get.isRegistered<ProfileController>()) {
        return await Get.find<ProfileController>()
            .changePassword(currentPassword, newPassword);
      }
      return false;
    } finally {
      isUpdatingPassword.value = false;
    }
  }

  Future<void> toggleKitchenOpen(bool open) async {
    if (isTogglingStatus.value) return;
    if (!open) {
      final confirmed = await AppConfirmationDialog.show(
        title: 'Close kitchen temporarily?',
        message: 'You will stop receiving new orders until you reopen.',
        confirmText: 'Close Kitchen',
        destructive: true,
        icon: Icons.storefront_outlined,
      );
      if (!confirmed) return;
    }

    isTogglingStatus.value = true;
    try {
      await _profileRepo.toggleActiveStatus();
      await loadSettingsData(silent: true);
      final actualOpen = restaurant?.active ?? open;
      if (Get.isRegistered<ProfileController>()) {
        final pc = Get.find<ProfileController>();
        final current = pc.profile.value;
        if (current != null) {
          pc.profile.value = current.copyWith(isOpen: actualOpen);
        }
      }
      AppSnackbar.info(
        actualOpen ? 'Kitchen is open' : 'Kitchen is closed',
        actualOpen ? 'You are now accepting orders.' : 'New orders are paused.',
      );
    } on ApiException catch (e) {
      AppSnackbar.error('Status update failed', e.message);
    } catch (_) {
      AppSnackbar.error(
        'Status update failed',
        'Could not update kitchen availability.',
      );
    } finally {
      isTogglingStatus.value = false;
    }
  }

  static String themeLabel(ThemeMode mode) => switch (mode) {
        ThemeMode.light => 'Light',
        ThemeMode.dark => 'Dark',
        ThemeMode.system => 'System',
      };
}
