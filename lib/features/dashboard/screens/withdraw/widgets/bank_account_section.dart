import 'package:flutter/material.dart';

import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import 'package:burrfy_kitchen/core/widgets/app_button.dart';
import 'package:burrfy_kitchen/core/widgets/app_card.dart';
import 'package:burrfy_kitchen/core/widgets/app_empty_state.dart';
import '../../../models/bank_info_request.dart';

class BankAccountSection extends StatelessWidget {
  const BankAccountSection({
    super.key,
    required this.bank,
    required this.hasBank,
    required this.isSubmitting,
    required this.onEditBank,
  });

  final BankInfoRequest? bank;
  final bool hasBank;
  final bool isSubmitting;
  final VoidCallback onEditBank;

  String _maskAccount(String accountNo) {
    final clean = accountNo.trim();
    if (clean.length <= 4) return clean;
    return '**** ${clean.substring(clean.length - 4)}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bankInfo = bank;

    return AppSection(
      title: 'Bank Account',
      icon: Icons.account_balance_rounded,
      trailing: TextButton.icon(
        onPressed: isSubmitting ? null : onEditBank,
        icon: Icon(
          hasBank ? Icons.edit_rounded : Icons.add_rounded,
          size: 18,
        ),
        label: Text(hasBank ? 'Edit' : 'Add'),
      ),
      child: hasBank && bankInfo != null
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  bankInfo.bankName,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${bankInfo.holderName} · ${bankInfo.branch}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'A/C: ${_maskAccount(bankInfo.accountNo)}   IFSC: ${bankInfo.ifscCode}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            )
          : AppEmptyState(
              icon: Icons.account_balance_outlined,
              title: 'No bank account added',
              message: 'Add your bank details to receive withdrawal payouts.',
              action: AppButton(
                label: 'Add Bank Info',
                icon: Icons.add_rounded,
                type: AppButtonType.outlined,
                onPressed: onEditBank,
              ),
            ),
    );
  }
}
