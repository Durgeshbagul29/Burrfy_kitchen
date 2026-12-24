import 'package:flutter/material.dart';

import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import 'package:burrfy_kitchen/core/utils/formatters/price_formatter.dart';
import 'package:burrfy_kitchen/core/utils/helpers/responsive_helper.dart';
import 'package:burrfy_kitchen/core/widgets/app_button.dart';
import 'package:burrfy_kitchen/core/widgets/app_card.dart';
import 'package:burrfy_kitchen/core/widgets/app_empty_state.dart';
import '../../../models/wallet_summary_model.dart';
import '../../widgets/phase5_money_section/money_tile.dart';

class WalletSummarySection extends StatelessWidget {
  const WalletSummarySection({
    super.key,
    required this.wallet,
    required this.walletError,
    required this.hasWalletLoaded,
    required this.onRetry,
  });

  final WalletSummaryModel wallet;
  final String? walletError;
  final bool hasWalletLoaded;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return AppSection(
      title: 'Wallet Summary',
      icon: Icons.account_balance_wallet_rounded,
      child: (walletError != null && !hasWalletLoaded)
          ? AppEmptyState(
              icon: Icons.error_outline_rounded,
              title: 'Could not load wallet',
              message: walletError!,
              action: AppButton(
                label: 'Retry',
                icon: Icons.refresh_rounded,
                onPressed: onRetry,
              ),
            )
          : ResponsiveWrap(
              minItemWidth: 145,
              maxColumns: 3,
              children: [
                MoneyTile(
                  label: 'Available Balance',
                  value: PriceFormatter.format(wallet.balance),
                  color: AppColors.success,
                ),
                MoneyTile(
                  label: 'Pending Withdraw',
                  value: PriceFormatter.format(wallet.pendingWithdraw),
                  color: AppColors.warning,
                ),
                MoneyTile(
                  label: 'Total Withdrawn',
                  value: PriceFormatter.format(wallet.totalWithdrawn),
                  color: AppColors.info,
                ),
                MoneyTile(
                  label: 'Collected Cash',
                  value: PriceFormatter.format(wallet.collectedCash),
                  color: AppColors.secondary,
                ),
                MoneyTile(
                  label: 'Lifetime Earning',
                  value: PriceFormatter.format(wallet.totalEarning),
                  color: AppColors.primary,
                ),
              ],
            ),
    );
  }
}
