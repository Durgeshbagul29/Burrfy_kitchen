import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/utils/helpers/responsive_helper.dart';
import 'package:burrfy_kitchen/core/widgets/app_button.dart';
import '../../controllers/profile_controller.dart';
import 'widgets/edit_shop_branding_section.dart';
import 'widgets/edit_shop_details_section.dart';
import 'widgets/edit_shop_kyc_section.dart';

class EditProfileScreen extends GetView<ProfileController> {
  const EditProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Shop Profile')),
      body: Obx(() {
        final profile = controller.profile.value;
        if (profile == null) {
          return const Center(child: Text('Shop profile is unavailable.'));
        }

        return SafeArea(
          top: false,
          child: ContentContainer(
            maxWidth: AppSizes.imgXXl * 4,
            child: Form(
              key: controller.editFormKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  EditShopBrandingSection(
                    profile: profile,
                    selectedLogoPath: controller.selectedLogoPath.value,
                    selectedCoverPath: controller.selectedCoverPath.value,
                    onLogoChanged: (path) =>
                        controller.selectedLogoPath.value = path,
                    onCoverChanged: (path) =>
                        controller.selectedCoverPath.value = path,
                  ),
                  const SizedBox(height: AppSizes.md),
                  EditShopDetailsSection(
                    nameController: controller.shopNameController,
                    phoneController: controller.shopPhoneController,
                    addressController: controller.shopAddressController,
                    taxController: controller.shopTaxController,
                    nameValidator: (v) =>
                        controller.validateRequired(v, 'Shop Name'),
                    phoneValidator: (v) =>
                        controller.validateRequired(v, 'Contact Number'),
                    addressValidator: controller.validateAddress,
                  ),
                  const SizedBox(height: AppSizes.md),
                  EditShopKycSection(
                    profile: profile,
                    foodLicenceController:
                        controller.shopFoodLicenceController,
                    gstNoController: controller.shopGstNoController,
                    aadharController: controller.shopAadharController,
                    selectedFoodLicenseDocPath:
                        controller.selectedFoodLicenseDocPath.value,
                    selectedAadharFrontPath:
                        controller.selectedAadharFrontPath.value,
                    selectedAadharBackPath:
                        controller.selectedAadharBackPath.value,
                    onFoodLicenseDocChanged: (path) =>
                        controller.selectedFoodLicenseDocPath.value = path,
                    onAadharFrontChanged: (path) =>
                        controller.selectedAadharFrontPath.value = path,
                    onAadharBackChanged: (path) =>
                        controller.selectedAadharBackPath.value = path,
                  ),
                  const SizedBox(height: AppSizes.md + AppSizes.xs),
                  AppButton(
                    label: 'Save Changes',
                    icon: Icons.check_rounded,
                    expand: true,
                    isLoading: controller.isSaving.value,
                    onPressed: controller.submitEditShopForm,
                  ),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }
}
