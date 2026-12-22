import 'package:flutter/material.dart';

import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/widgets/app_card.dart';
import 'package:burrfy_kitchen/core/widgets/app_text_field.dart';

class EditShopDetailsSection extends StatelessWidget {
  const EditShopDetailsSection({
    super.key,
    required this.nameController,
    required this.phoneController,
    required this.addressController,
    required this.taxController,
    required this.nameValidator,
    required this.phoneValidator,
    required this.addressValidator,
  });

  final TextEditingController nameController;
  final TextEditingController phoneController;
  final TextEditingController addressController;
  final TextEditingController taxController;
  final FormFieldValidator<String> nameValidator;
  final FormFieldValidator<String> phoneValidator;
  final FormFieldValidator<String> addressValidator;

  @override
  Widget build(BuildContext context) {
    return AppSection(
      title: 'Shop Details',
      icon: Icons.storefront_rounded,
      child: Column(
        children: [
          AppTextField(
            label: 'Shop Name',
            controller: nameController,
            validator: nameValidator,
          ),
          const SizedBox(height: AppSizes.borderRadiusXl),
          AppTextField(
            label: 'Contact Number',
            controller: phoneController,
            keyboardType: TextInputType.phone,
            validator: phoneValidator,
          ),
          const SizedBox(height: AppSizes.borderRadiusXl),
          AppTextField(
            label: 'Shop Address',
            controller: addressController,
            maxLines: 3,
            validator: addressValidator,
          ),
          const SizedBox(height: AppSizes.borderRadiusXl),
          AppTextField(
            label: 'Tax (%)',
            controller: taxController,
            keyboardType: const TextInputType.numberWithOptions(
              decimal: true,
            ),
          ),
        ],
      ),
    );
  }
}
