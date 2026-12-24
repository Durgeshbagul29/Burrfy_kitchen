import 'package:get/get.dart';

import 'package:burrfy_kitchen/core/network/api_exceptions.dart';
import 'package:burrfy_kitchen/core/repositories/profile_repository.dart';
import 'package:burrfy_kitchen/core/widgets/app_snackbar.dart';
import '../models/kitchen_profile_model.dart';

/// Shared controller backing both the Profile Info and Kitchen Info screens
/// using `GET /api/v1/kitchen/profile`.
class KitchenProfileController extends GetxController {
  KitchenProfileController(this._repo);

  final ProfileRepository _repo;

  final kitchenProfile = Rxn<KitchenProfileModel>();
  final isLoading = false.obs;
  final errorMessage = RxnString();

  @override
  void onInit() {
    super.onInit();
    loadProfile();
  }

  Future<void> loadProfile({bool showErrorToast = true}) async {
    if (isLoading.value) return;
    isLoading.value = true;
    errorMessage.value = null;
    try {
      kitchenProfile.value = await _repo.fetchKitchenProfile();
    } on ApiException catch (e) {
      errorMessage.value = e.message;
      if (showErrorToast) {
        AppSnackbar.error('Could not load details', e.message);
      }
    } catch (_) {
      errorMessage.value = 'Could not load profile details. Please try again.';
      if (showErrorToast) {
        AppSnackbar.error('Could not load details', 'Please try again.');
      }
    } finally {
      isLoading.value = false;
    }
  }
}
