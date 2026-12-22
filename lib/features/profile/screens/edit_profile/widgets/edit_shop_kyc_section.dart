import 'package:flutter/material.dart';

import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/widgets/app_card.dart';
import 'package:burrfy_kitchen/core/widgets/app_text_field.dart';

class EditShopKycSection extends StatelessWidget {
  const EditShopKycSection({
    super.key,
    required this.foodLicenceController,
    required this.gstNoController,
    required this.aadharController,
  });

  final TextEditingController foodLicenceController;
  final TextEditingController gstNoController;
  final TextEditingController aadharController;

  @override
  Widget build(BuildContext context) {
    return AppSection(
      title: 'KYC & Compliance',
      icon: Icons.verified_user_outlined,
      child: Column(
        children: [
          AppTextField(
            label: 'Food Licence No.',
            controller: foodLicenceController,
          ),
          const SizedBox(height: AppSizes.borderRadiusXl),
          AppTextField(
            label: 'GST No.',
            controller: gstNoController,
          ),
          const SizedBox(height: AppSizes.borderRadiusXl),
          AppTextField(
            label: 'Aadhar Number',
            controller: aadharController,
            keyboardType: TextInputType.number,
          ),
        ],
      ),
    );
  }
}
