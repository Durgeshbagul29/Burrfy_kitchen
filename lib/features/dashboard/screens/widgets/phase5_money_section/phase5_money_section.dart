import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/utils/formatters/price_formatter.dart';
import 'package:burrfy_kitchen/core/utils/helpers/responsive_helper.dart';
import 'package:burrfy_kitchen/core/widgets/app_button.dart';
import 'package:burrfy_kitchen/core/widgets/app_card.dart';
import 'package:burrfy_kitchen/core/widgets/app_empty_state.dart';
import 'package:burrfy_kitchen/core/widgets/app_loader.dart';
import 'package:burrfy_kitchen/core/widgets/app_status_badge.dart';
import '../../../controllers/dashboard_controller.dart';
import '../phase5_settings_sheets/phase5_settings_sheets.dart';
import 'money_tile.dart';
import 'stat_chip.dart';
import 'withdraw_dialog.dart';

class Phase5MoneySection extends StatelessWidget {
  const Phase5MoneySection({super.key});

  Future<void> _showWithdrawDialog(
    BuildContext context,
    DashboardController controller,
  ) async {
    final amount = await showDialog<double>(
      context: context,
      builder: (_) => const WithdrawDialog(),
    );

    if (amount != null && amount > 0) {
      await controller.requestWithdraw(amount);
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<DashboardController>();

    return Obx(() {
      final wallet = controller.wallet.value;
      final info = controller.earningInfo.value;
      final stats = controller.orderStats.value;
      final topFoods = controller.topFoods;
      final withdrawals = controller.withdrawals;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppSection(
            title: 'Wallet & Money',
            icon: Icons.account_balance_wallet_rounded,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ResponsiveWrap(
                  minItemWidth: 140,
                  maxColumns: 4,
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
                      label: 'Lifetime Earning',
                      value: PriceFormatter.format(
                        wallet.totalEarning > 0
                            ? wallet.totalEarning
                            : info.totalEarning,
                      ),
                      color: AppColors.primary,
                    ),
                  ],
                ),
                const SizedBox(height: AppSizes.md),
                Row(
                  children: [
                    Expanded(
                      child: AppButton(
                        label: 'Bank Info',
                        icon: Icons.account_balance_rounded,
                        type: AppButtonType.outlined,
                        onPressed: () => Phase5SettingsSheets.showBankInfoDialog(
                          context,
                          controller,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSizes.sm),
                    Expanded(
                      child: AppButton(
                        label: 'Withdraw',
                        icon: Icons.arrow_upward_rounded,
                        isLoading: controller.isSubmitting.value,
                        onPressed: () => _showWithdrawDialog(context, controller),
                      ),
                    ),
                  ],
                ),
                if (withdrawals.isNotEmpty) ...[
                  const SizedBox(height: AppSizes.md),
                  Text(
                    'Recent Withdrawals',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: AppSizes.sm),
                  for (final w in withdrawals.take(5))
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSizes.xs),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              PriceFormatter.format(w.amount),
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                          ),
                          AppStatusBadge(
                            label: w.status.toUpperCase(),
                            color: w.status.toLowerCase() == 'approved'
                                ? AppColors.success
                                : w.status.toLowerCase() == 'pending'
                                    ? AppColors.warning
                                    : AppColors.textSecondary,
                          ),
                          if (w.status.toLowerCase() == 'pending') ...[
                            const SizedBox(width: AppSizes.sm),
                            TextButton(
                              onPressed: controller.isSubmitting.value
                                  ? null
                                  : () => controller.cancelWithdraw(w.id),
                              child: const Text('Cancel'),
                            ),
                          ],
                        ],
                      ),
                    ),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppSizes.md + AppSizes.xs),
          AppSection(
            title: 'Order Overview & Top Foods',
            icon: Icons.insights_rounded,
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: AppSizes.sm),
              decoration: BoxDecoration(
                border: Border.all(color: Theme.of(context).dividerColor),
                borderRadius: BorderRadius.circular(AppSizes.buttonRadius),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: controller.selectedStatsType.value,
                  isDense: true,
                  items: const [
                    DropdownMenuItem(value: 'overall', child: Text('Overall')),
                    DropdownMenuItem(value: 'today', child: Text('Today')),
                    DropdownMenuItem(
                        value: 'this_week', child: Text('This Week')),
                    DropdownMenuItem(
                        value: 'this_month', child: Text('This Month')),
                  ],
                  onChanged: (v) {
                    if (v != null) controller.changeStatisticsType(v);
                  },
                ),
              ),
            ),
            child: controller.isStatsLoading.value
                ? const SizedBox(height: 120, child: AppLoader())
                : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  spacing: AppSizes.sm,
                  runSpacing: AppSizes.sm,
                  children: [
                    StatChip(label: 'All', count: stats.all),
                    StatChip(label: 'Pending', count: stats.pending),
                    StatChip(label: 'Confirmed', count: stats.confirmed),
                    StatChip(label: 'Cooking', count: stats.cooking),
                    StatChip(label: 'Ready', count: stats.readyForDelivery),
                    StatChip(label: 'Delivered', count: stats.delivered),
                    StatChip(label: 'Refunded', count: stats.refunded),
                  ],
                ),
                const SizedBox(height: AppSizes.md),
                if (topFoods.isEmpty)
                  const AppEmptyState(
                    icon: Icons.fastfood_outlined,
                    title: 'No top foods yet',
                    message: 'Top-selling items will appear here.',
                  )
                else
                  Column(
                    children: [
                      for (final food in topFoods.take(5))
                        ListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          leading: CircleAvatar(
                            backgroundColor:
                                AppColors.primary.withValues(alpha: 0.12),
                            child: const Icon(
                              Icons.restaurant_menu_rounded,
                              color: AppColors.primary,
                              size: 18,
                            ),
                          ),
                          title: Text(
                            food.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          subtitle: Text('${food.orderCount} orders'),
                          trailing: Text(
                            PriceFormatter.format(food.price),
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                    ],
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSizes.md + AppSizes.xs),
          AppSection(
            title: 'Kitchen Settings & Shop',
            icon: Icons.tune_rounded,
            child: ResponsiveWrap(
              minItemWidth: 160,
              maxColumns: 3,
              children: [
                AppButton(
                  label: 'Shop & KYC',
                  icon: Icons.storefront_rounded,
                  type: AppButtonType.outlined,
                  onPressed: () =>
                      Phase5SettingsSheets.showShopProfileSheet(context),
                ),
                AppButton(
                  label: 'Business Setup',
                  icon: Icons.settings_suggest_rounded,
                  type: AppButtonType.outlined,
                  onPressed: () =>
                      Phase5SettingsSheets.showBusinessSetupSheet(context),
                ),
                AppButton(
                  label: 'Schedule Slots',
                  icon: Icons.schedule_rounded,
                  type: AppButtonType.outlined,
                  onPressed: () =>
                      Phase5SettingsSheets.showScheduleSlotsSheet(context),
                ),
              ],
            ),
          ),
        ],
      );
    });
  }
}
