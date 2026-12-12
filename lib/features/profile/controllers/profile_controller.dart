import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:burrfy_kitchen/core/layout/navigation_controller.dart';
import 'package:burrfy_kitchen/core/routes/app_routes.dart';
import 'package:burrfy_kitchen/core/services/auth_session_service.dart';
import '../../../core/widgets/app_confirmation_dialog.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../../data/mock/mock_restaurant_profile.dart';
import '../models/restaurant_profile.dart';
import '../repositories/profile_repository.dart';

class ProfileController extends GetxController {
  ProfileController(this._repo);

  final ProfileRepository _repo;

  // Starts with mock data so the shell can render before the "fetch" completes.
  final profile = buildMockProfile().obs;
  final isLoading = true.obs;
  final isSaving = false.obs;
  final themeMode = ThemeMode.light.obs;

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    isLoading.value = true;
    try {
      profile.value = await _repo.fetchProfile();
    } catch (e) {
      AppSnackbar.error('Could not load profile', 'Please try again.');
    } finally {
      isLoading.value = false;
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
    if (!open) {
      final ok = await AppConfirmationDialog.show(
        title: 'Close restaurant?',
        message: 'You will stop receiving new orders until you open again.',
        confirmText: 'Close Restaurant',
        destructive: true,
      );
      if (!ok) return;
    }
    profile.value = await _repo.saveProfile(profile.value.copyWith(isOpen: open));
    AppSnackbar.info(open ? 'Restaurant is open' : 'Restaurant is closed',
        open ? 'You are now accepting orders.' : 'New orders are paused.');
  }

  Future<void> cycleLogo(int variants) => saveProfile(
      profile.value.copyWith(logoVariant: (profile.value.logoVariant + 1) % variants),
      message: 'Logo updated.');

  Future<void> cycleCover(int variants) => saveProfile(
      profile.value.copyWith(coverVariant: (profile.value.coverVariant + 1) % variants),
      message: 'Cover image updated.');

  void setThemeMode(ThemeMode mode) {
    themeMode.value = mode;
    Get.changeThemeMode(mode);
  }

  Future<void> changePassword(String current, String next) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    AppSnackbar.success('Password changed', 'Your password has been updated.');
  }

  Future<void> logout() async {
    final ok = await AppConfirmationDialog.show(
      title: 'Log out?',
      message: 'You will need to sign in again to manage your kitchen.',
      confirmText: 'Log Out',
      destructive: true,
      icon: Icons.logout_rounded,
    );
    if (ok) {
      if (Get.isRegistered<AuthSessionService>()) {
        await Get.find<AuthSessionService>().clearSession();
      }
      if (Get.isRegistered<NavigationController>()) {
        Get.find<NavigationController>().resetToDashboard();
      }
      Get.offAllNamed(Routes.login);
      AppSnackbar.info('Logged out', 'You have been signed out.');
    }
  }
}
