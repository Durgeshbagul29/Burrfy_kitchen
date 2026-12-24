import 'package:flutter/material.dart';

import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import 'package:burrfy_kitchen/core/widgets/app_card.dart';
import '../../../models/kitchen_profile_model.dart';

class KitchenInfoBankCard extends StatelessWidget {
  const KitchenInfoBankCard({super.key, required this.profile});

  final KitchenProfileModel profile;

  @override
  Widget build(BuildContext context) {
    return AppSection(
      title: 'Bank Information',
      icon: Icons.account_balance_outlined,
      child: profile.hasBankInfo
          ? Column(
              children: [
                InfoRow(
                  label: 'Account Holder',
                  value: profile.holderName ?? '-',
                ),
                InfoRow(label: 'Bank Name', value: profile.bankName ?? '-'),
                InfoRow(label: 'Branch', value: profile.branch ?? '-'),
                InfoRow(
                  label: 'Account Number',
                  value: profile.accountNo ?? '-',
                  bold: true,
                ),
                InfoRow(
                  label: 'IFSC Code',
                  value: profile.ifscCode ?? '-',
                  bold: true,
                ),
              ],
            )
          : Text(
              'No bank details added yet.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
            ),
    );
  }
}
