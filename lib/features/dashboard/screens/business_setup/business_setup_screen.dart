import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:burrfy_kitchen/core/repositories/auth_repository.dart';
import 'package:burrfy_kitchen/core/repositories/profile_repository.dart';
import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/utils/helpers/responsive_helper.dart';
import 'package:burrfy_kitchen/core/widgets/app_button.dart';
import 'package:burrfy_kitchen/core/widgets/app_empty_state.dart';
import 'package:burrfy_kitchen/core/widgets/app_loader.dart';
import 'package:burrfy_kitchen/features/dashboard/controllers/business_setup_controller.dart';
import 'widgets/basic_settings_section.dart';
import 'widgets/kitchen_live_status_card.dart';
import 'widgets/service_menu_toggles_section.dart';
import 'widgets/tiffin_settings_section.dart';

class BusinessSetupScreen extends StatefulWidget {
  const BusinessSetupScreen({super.key});

  @override
  State<BusinessSetupScreen> createState() => _BusinessSetupScreenState();
}

class _BusinessSetupScreenState extends State<BusinessSetupScreen> {
  late final BusinessSetupController _controller;

  @override
  void initState() {
    super.initState();
    _controller = Get.put(
      BusinessSetupController(
        profileRepository: Get.find<ProfileRepository>(),
        authRepository: Get.find<AuthRepository>(),
      ),
    );
  }

  @override
  void dispose() {
    if (Get.isRegistered<BusinessSetupController>()) {
      Get.delete<BusinessSetupController>();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Restaurant Setup'),
        actions: [
          Obx(
            () => IconButton(
              tooltip: 'Refresh',
              onPressed:
                  _controller.isLoading.value ? null : _controller.loadSetup,
              icon: const Icon(Icons.refresh_rounded),
            ),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Obx(() {
          if (_controller.isLoading.value && !_controller.hasLoaded.value) {
            return const Center(child: AppLoader());
          }

          if (!_controller.hasAccess.value) {
            return const Center(
              child: AppEmptyState(
                icon: Icons.lock_outline_rounded,
                title: 'Access Restricted',
                message:
                    'You do not have permission to manage Restaurant Setup.',
              ),
            );
          }

          if (_controller.errorMessage.value != null &&
              !_controller.hasLoaded.value) {
            return Center(
              child: AppEmptyState(
                icon: Icons.error_outline_rounded,
                title: 'Could not load setup',
                message: _controller.errorMessage.value!,
                action: AppButton(
                  label: 'Retry',
                  icon: Icons.refresh_rounded,
                  onPressed: _controller.loadSetup,
                ),
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: _controller.loadSetup,
            child: ContentContainer(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  KitchenLiveStatusCard(
                    isActive: _controller.active.value,
                    isUpdating: _controller.isTogglingActive.value,
                    onToggle: _controller.toggleActiveStatus,
                  ),
                  const SizedBox(height: AppSizes.md),
                  ServiceMenuTogglesSection(
                    delivery: _controller.delivery.value,
                    takeAway: _controller.takeAway.value,
                    scheduleOrder: _controller.scheduleOrder.value,
                    tiffinService: _controller.tiffinService.value,
                    veg: _controller.veg.value,
                    nonVeg: _controller.nonVeg.value,
                    togglingField: _controller.togglingField.value,
                    onToggle: _controller.updateToggle,
                  ),
                  const SizedBox(height: AppSizes.md),
                  BasicSettingsSection(
                    minOrderCtrl: _controller.minOrderCtrl,
                    deliveryChargeCtrl: _controller.deliveryChargeCtrl,
                    gstCtrl: _controller.gstCtrl,
                    selfDeliverySystem: _controller.selfDeliverySystem.value,
                    gstStatus: _controller.gstStatus.value,
                    isSaving: _controller.isSavingBasic.value,
                    onGstStatusChanged: (v) =>
                        _controller.gstStatus.value = v,
                    onSave: _controller.saveBasicSettings,
                  ),
                  if (_controller.tiffinService.value) ...[
                    const SizedBox(height: AppSizes.md),
                    TiffinSettingsSection(
                      cancelDaysCtrl: _controller.tiffinCancelDaysCtrl,
                      tiffinOffDay: _controller.tiffinOffDay.value,
                      dayNames: BusinessSetupController.dayNames,
                      isSaving: _controller.isSavingTiffin.value,
                      onOffDayChanged: (v) =>
                          _controller.tiffinOffDay.value = v,
                      onSave: _controller.saveTiffinSettings,
                    ),
                  ],
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}
