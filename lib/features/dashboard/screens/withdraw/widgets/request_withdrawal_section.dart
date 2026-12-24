import 'package:flutter/material.dart';

import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/utils/formatters/price_formatter.dart';
import 'package:burrfy_kitchen/core/widgets/app_button.dart';
import 'package:burrfy_kitchen/core/widgets/app_card.dart';

class RequestWithdrawalSection extends StatelessWidget {
  const RequestWithdrawalSection({
    super.key,
    required this.formKey,
    required this.amountController,
    required this.hasBank,
    required this.hasWalletLoaded,
    required this.availableBalance,
    required this.isSubmitting,
    required this.onSubmit,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController amountController;
  final bool hasBank;
  final bool hasWalletLoaded;
  final double availableBalance;
  final bool isSubmitting;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AppSection(
      title: 'Request Withdrawal',
      icon: Icons.arrow_upward_rounded,
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!hasBank) ...[
              Container(
                padding: const EdgeInsets.all(AppSizes.sm),
                margin: const EdgeInsets.only(bottom: AppSizes.sm),
                decoration: BoxDecoration(
                  color: AppColors.warning.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppSizes.cardRadiusSm),
                  border: Border.all(
                    color: AppColors.warning.withValues(alpha: 0.35),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.info_outline_rounded,
                      color: AppColors.warning,
                      size: 18,
                    ),
                    const SizedBox(width: AppSizes.sm),
                    Expanded(
                      child: Text(
                        'Add your bank info before submitting a withdrawal request.',
                        style: theme.textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            TextFormField(
              controller: amountController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                labelText: 'Withdrawal Amount',
                prefixText: '₹ ',
                hintText: 'Enter amount',
                helperText: hasWalletLoaded
                    ? 'Available: ${PriceFormatter.format(availableBalance)}'
                    : null,
              ),
              validator: (v) {
                final val = double.tryParse((v ?? '').trim());
                if (val == null || val <= 0) {
                  return 'Enter a valid amount greater than 0';
                }
                if (hasWalletLoaded && val > availableBalance) {
                  return 'Amount cannot exceed available balance (${PriceFormatter.format(availableBalance)})';
                }
                return null;
              },
            ),
            if (hasWalletLoaded && availableBalance > 0) ...[
              const SizedBox(height: AppSizes.sm),
              Align(
                alignment: Alignment.centerLeft,
                child: ActionChip(
                  avatar: const Icon(
                    Icons.bolt_rounded,
                    size: 16,
                    color: AppColors.primary,
                  ),
                  label: Text(
                    'Max: ${PriceFormatter.format(availableBalance)}',
                  ),
                  onPressed: () {
                    amountController.text = availableBalance.toStringAsFixed(2);
                  },
                ),
              ),
            ],
            const SizedBox(height: AppSizes.md),
            AppButton(
              label: 'Submit Withdrawal Request',
              icon: Icons.send_rounded,
              expand: true,
              isLoading: isSubmitting,
              onPressed: onSubmit,
            ),
          ],
        ),
      ),
    );
  }
}
