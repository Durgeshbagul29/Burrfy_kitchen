import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:burrfy_kitchen/core/network/api_exceptions.dart';
import 'package:burrfy_kitchen/core/repositories/auth_repository.dart';
import 'package:burrfy_kitchen/core/repositories/profile_repository.dart';
import 'package:burrfy_kitchen/core/widgets/app_snackbar.dart';
import 'package:burrfy_kitchen/features/authentication/models/kitchen_me_response.dart';
import 'package:burrfy_kitchen/features/profile/controllers/app_settings_controller.dart';
import 'package:burrfy_kitchen/features/profile/controllers/kitchen_profile_controller.dart';
import 'package:burrfy_kitchen/features/profile/models/business_setup_request.dart';
import 'package:burrfy_kitchen/features/profile/models/kitchen_profile_parsers.dart';

class BusinessSetupController extends GetxController {
  BusinessSetupController({
    required ProfileRepository profileRepository,
    required AuthRepository authRepository,
  })  : _profileRepo = profileRepository,
        _authRepo = authRepository;

  final ProfileRepository _profileRepo;
  final AuthRepository _authRepo;

  /// Day names ordered 0 = Sunday ... 6 = Saturday.
  static const Map<int, String> dayNames = <int, String>{
    0: 'Sunday',
    1: 'Monday',
    2: 'Tuesday',
    3: 'Wednesday',
    4: 'Thursday',
    5: 'Friday',
    6: 'Saturday',
  };

  // Screen & permission state
  final isLoading = false.obs;
  final hasLoaded = false.obs;
  final hasAccess = true.obs;
  final errorMessage = RxnString();

  // Busy flags
  final isTogglingActive = false.obs;
  final isSavingBasic = false.obs;
  final isSavingTiffin = false.obs;
  final togglingField = RxnString();

  // Live status & restaurant flags
  final active = false.obs;
  final delivery = true.obs;
  final takeAway = true.obs;
  final scheduleOrder = false.obs;
  final tiffinService = false.obs;
  final veg = true.obs;
  final nonVeg = true.obs;
  final selfDeliverySystem = false.obs;

  // Basic settings
  final gstStatus = false.obs;
  final minOrderCtrl = TextEditingController(text: '0');
  final deliveryChargeCtrl = TextEditingController(text: '0');
  final gstCtrl = TextEditingController();

  // Tiffin settings
  final tiffinCancelDaysCtrl = TextEditingController(text: '0');
  /// `null` = no off day (delivers all 7 days); `0`..`6` = Sun..Sat.
  final tiffinOffDay = RxnInt();

  @override
  void onInit() {
    super.onInit();
    loadSetup();
  }

  @override
  void onClose() {
    minOrderCtrl.dispose();
    deliveryChargeCtrl.dispose();
    gstCtrl.dispose();
    tiffinCancelDaysCtrl.dispose();
    super.onClose();
  }

  bool _checkRestaurantSetupAccess(KitchenMeResponse me) {
    final userType = (me.userType ?? me.user?.role ?? '').toLowerCase();
    final isEmployee = userType == 'employee';
    if (!isEmployee) return true;
    return me.modules.contains('restaurant_setup');
  }

  Future<void> loadSetup() async {
    if (isLoading.value) return;
    isLoading.value = true;
    errorMessage.value = null;

    try {
      final me = await _authRepo.fetchAndSaveMe();
      final permitted = _checkRestaurantSetupAccess(me);
      hasAccess.value = permitted;
      if (!permitted) {
        hasLoaded.value = true;
        return;
      }

      if (me.restaurant != null) {
        final r = me.restaurant!;
        active.value = r.active;
        delivery.value = r.delivery;
        takeAway.value = r.takeAway;
        scheduleOrder.value = r.scheduleOrder;
        tiffinService.value = r.tiffinService;
        veg.value = r.veg;
        nonVeg.value = r.nonVeg;
        selfDeliverySystem.value = r.selfDeliverySystem;
        tiffinCancelDaysCtrl.text = r.tiffinCancelDaysInAdvance.toString();
        tiffinOffDay.value = r.tiffinOffDay;
      }

      final profile = await _profileRepo.fetchKitchenProfile();
      if (Get.isRegistered<KitchenProfileController>()) {
        Get.find<KitchenProfileController>().kitchenProfile.value = profile;
      }
      if (Get.isRegistered<AppSettingsController>()) {
        Get.find<AppSettingsController>().kitchenProfile.value = profile;
      }

      final restaurant = profile.restaurant;
      if (restaurant != null) {
        active.value = restaurant.active;
        delivery.value = restaurant.delivery;
        takeAway.value = restaurant.takeAway;
        scheduleOrder.value = restaurant.scheduleOrder;
        tiffinService.value = restaurant.tiffinService;
        veg.value = restaurant.veg;
        nonVeg.value = restaurant.nonVeg;
        selfDeliverySystem.value = restaurant.selfDeliverySystem;
        minOrderCtrl.text = _formatNumber(restaurant.minimumOrder);
        deliveryChargeCtrl.text = _formatNumber(restaurant.deliveryCharge);
        gstStatus.value = restaurant.gstStatus;
        gstCtrl.text = restaurant.gstCode ?? restaurant.gstNo ?? '';
        tiffinCancelDaysCtrl.text =
            restaurant.tiffinCancelDaysInAdvance.toString();
        tiffinOffDay.value = restaurant.tiffinOffDay;
      }

      hasLoaded.value = true;
    } on ApiException catch (e) {
      errorMessage.value = e.message;
    } catch (_) {
      errorMessage.value = 'Could not load kitchen setup details.';
    } finally {
      isLoading.value = false;
    }
  }

  /// Calls `POST /api/v1/kitchen/update-active-status`.
  Future<void> toggleActiveStatus() async {
    if (isTogglingActive.value) return;
    final previous = active.value;
    isTogglingActive.value = true;
    active.value = !previous;

    try {
      final result = await _profileRepo.toggleActiveStatusWithResult();
      final nextActive = result.active ?? !previous;
      active.value = nextActive;
      AppSnackbar.success(
        nextActive ? 'Kitchen Opened' : 'Kitchen Closed',
        result.message ??
            (nextActive
                ? 'Your kitchen is now accepting orders.'
                : 'Your kitchen is temporarily closed.'),
      );
    } on ApiException catch (e) {
      active.value = previous;
      AppSnackbar.error('Update Failed', e.message);
    } catch (_) {
      active.value = previous;
      AppSnackbar.error(
        'Update Failed',
        'Could not update kitchen open/close status.',
      );
    } finally {
      isTogglingActive.value = false;
    }
  }

  /// Partial update for any single service/menu toggle.
  Future<void> updateToggle(String field, bool newValue) async {
    if (togglingField.value != null) return;

    // Client-side guards matching backend 422 rules.
    if (field == 'delivery' && !newValue && !takeAway.value) {
      AppSnackbar.error(
        'Not Allowed',
        'At least one of Delivery or Take Away must remain enabled.',
      );
      return;
    }
    if (field == 'take_away' && !newValue && !delivery.value) {
      AppSnackbar.error(
        'Not Allowed',
        'At least one of Delivery or Take Away must remain enabled.',
      );
      return;
    }
    if (field == 'veg' && !newValue && !nonVeg.value) {
      AppSnackbar.error(
        'Not Allowed',
        'At least one of Veg or Non-Veg must remain enabled.',
      );
      return;
    }
    if (field == 'non_veg' && !newValue && !veg.value) {
      AppSnackbar.error(
        'Not Allowed',
        'At least one of Veg or Non-Veg must remain enabled.',
      );
      return;
    }

    final rx = _toggleRx(field);
    if (rx == null) return;

    final previous = rx.value;
    rx.value = newValue;
    togglingField.value = field;

    try {
      final request = switch (field) {
        'delivery' => BusinessSetupRequest(delivery: newValue),
        'take_away' => BusinessSetupRequest(takeAway: newValue),
        'schedule_order' => BusinessSetupRequest(scheduleOrder: newValue),
        'tiffin_service' => BusinessSetupRequest(tiffinService: newValue),
        'veg' => BusinessSetupRequest(veg: newValue),
        'non_veg' => BusinessSetupRequest(nonVeg: newValue),
        _ => const BusinessSetupRequest(),
      };
      final res = await _profileRepo.updateBusinessSetupWithResult(request);
      _applyRestaurantMap(res.restaurant);
      AppSnackbar.success(
        'Updated',
        res.message ?? 'Kitchen settings updated successfully.',
      );
    } on ApiException catch (e) {
      rx.value = previous;
      AppSnackbar.error('Update Failed', e.message);
    } catch (_) {
      rx.value = previous;
      AppSnackbar.error('Update Failed', 'Could not update setting.');
    } finally {
      togglingField.value = null;
    }
  }

  /// Saves minimum order, delivery charge (if self-delivery), and GST fields.
  Future<void> saveBasicSettings() async {
    if (isSavingBasic.value) return;

    final minOrder = double.tryParse(minOrderCtrl.text.trim());
    if (minOrder == null || minOrder < 0) {
      AppSnackbar.error(
        'Invalid Minimum Order',
        'Please enter a valid number of 0 or greater.',
      );
      return;
    }

    double? deliveryCharge;
    if (selfDeliverySystem.value) {
      deliveryCharge = double.tryParse(deliveryChargeCtrl.text.trim());
      if (deliveryCharge == null || deliveryCharge < 0) {
        AppSnackbar.error(
          'Invalid Delivery Charge',
          'Please enter a valid number of 0 or greater.',
        );
        return;
      }
    }

    final gstText = gstCtrl.text.trim();
    if (gstStatus.value && gstText.isEmpty) {
      AppSnackbar.error(
        'GST Code Required',
        'Please enter your GST code when GST is enabled.',
      );
      return;
    }

    isSavingBasic.value = true;
    try {
      final res = await _profileRepo.updateBusinessSetupWithResult(
        BusinessSetupRequest(
          minimumOrder: minOrder,
          deliveryCharge: selfDeliverySystem.value ? deliveryCharge : null,
          gstStatus: gstStatus.value,
          gst: gstText,
        ),
      );
      _applyRestaurantMap(res.restaurant);
      Get.back();
      AppSnackbar.success(
        'Saved',
        res.message ?? 'Basic settings updated successfully.',
      );
    } on ApiException catch (e) {
      AppSnackbar.error('Save Failed', e.message);
    } catch (_) {
      AppSnackbar.error('Save Failed', 'Could not save basic settings.');
    } finally {
      isSavingBasic.value = false;
    }
  }

  /// Saves tiffin cancel days in advance and tiffin weekly off day.
  Future<void> saveTiffinSettings() async {
    if (isSavingTiffin.value) return;

    final cancelDays = int.tryParse(tiffinCancelDaysCtrl.text.trim());
    if (cancelDays == null || cancelDays < 0 || cancelDays > 365) {
      AppSnackbar.error(
        'Invalid Cancel Days',
        'Enter a whole number between 0 and 365.',
      );
      return;
    }

    isSavingTiffin.value = true;
    try {
      final res = await _profileRepo.updateBusinessSetupWithResult(
        BusinessSetupRequest(
          tiffinCancelDaysInAdvance: cancelDays,
          tiffinOffDay: tiffinOffDay.value,
          includeTiffinOffDay: true,
        ),
      );
      _applyRestaurantMap(res.restaurant);
      Get.back();
      AppSnackbar.success(
        'Saved',
        res.message ?? 'Tiffin settings updated successfully.',
      );
    } on ApiException catch (e) {
      AppSnackbar.error('Save Failed', e.message);
    } catch (_) {
      AppSnackbar.error('Save Failed', 'Could not save tiffin settings.');
    } finally {
      isSavingTiffin.value = false;
    }
  }

  void _applyRestaurantMap(Map<String, dynamic> map) {
    if (map.isEmpty) return;
    if (map.containsKey('active')) active.value = parseBool(map['active']);
    if (map.containsKey('delivery')) {
      delivery.value = parseBool(map['delivery']);
    }
    if (map.containsKey('take_away')) {
      takeAway.value = parseBool(map['take_away']);
    }
    if (map.containsKey('schedule_order')) {
      scheduleOrder.value = parseBool(map['schedule_order']);
    }
    if (map.containsKey('tiffin_service')) {
      tiffinService.value = parseBool(map['tiffin_service']);
    }
    if (map.containsKey('veg')) veg.value = parseBool(map['veg']);
    if (map.containsKey('non_veg')) nonVeg.value = parseBool(map['non_veg']);
    if (map.containsKey('self_delivery_system')) {
      selfDeliverySystem.value = parseBool(map['self_delivery_system']);
    }
    if (map.containsKey('minimum_order')) {
      minOrderCtrl.text = _formatNumber(parseDouble(map['minimum_order']));
    }
    if (map.containsKey('delivery_charge')) {
      deliveryChargeCtrl.text =
          _formatNumber(parseDouble(map['delivery_charge']));
    }
    if (map.containsKey('gst_status')) {
      gstStatus.value = parseBool(map['gst_status']);
    }
    if (map.containsKey('gst_code')) {
      gstCtrl.text = (map['gst_code'] ?? '').toString().trim();
    }
    if (map.containsKey('tiffin_cancel_days_in_advance')) {
      tiffinCancelDaysCtrl.text =
          (parseInt(map['tiffin_cancel_days_in_advance']) ?? 0).toString();
    }
    if (map.containsKey('tiffin_off_day')) {
      tiffinOffDay.value = parseInt(map['tiffin_off_day']);
    }
  }

  RxBool? _toggleRx(String field) => switch (field) {
        'delivery' => delivery,
        'take_away' => takeAway,
        'schedule_order' => scheduleOrder,
        'tiffin_service' => tiffinService,
        'veg' => veg,
        'non_veg' => nonVeg,
        _ => null,
      };

  String _formatNumber(double value) {
    if (value == value.roundToDouble()) return value.toInt().toString();
    return value.toString();
  }
}
