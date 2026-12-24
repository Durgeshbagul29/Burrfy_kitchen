import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/utils/formatters/date_formatter.dart';
import 'package:burrfy_kitchen/core/utils/formatters/price_formatter.dart';
import 'package:burrfy_kitchen/core/utils/helpers/responsive_helper.dart';
import 'package:burrfy_kitchen/core/widgets/app_button.dart';
import 'package:burrfy_kitchen/core/widgets/app_card.dart';
import 'package:burrfy_kitchen/core/widgets/app_confirmation_dialog.dart';
import 'package:burrfy_kitchen/core/widgets/app_empty_state.dart';
import 'package:burrfy_kitchen/core/widgets/app_loader.dart';
import 'package:burrfy_kitchen/core/widgets/app_status_badge.dart';
import '../controllers/dashboard_controller.dart';
import 'package:burrfy_kitchen/features/dashboard/models/withdraw_item_model.dart';
import 'widgets/phase5_money_section/money_tile.dart';
import 'widgets/phase5_settings_sheets/phase5_settings_sheets.dart';

class WithdrawScreen extends StatefulWidget {
  const WithdrawScreen({super.key});

  @override
  State<WithdrawScreen> createState() => _WithdrawScreenState();
}

class _WithdrawScreenState extends State<WithdrawScreen> {
  final _controller = Get.find<DashboardController>();
  final _formKey = GlobalKey<FormState>();
  final _amountCtrl = TextEditingController();
  String _selectedFilter = 'all';

  @override
  void initState() {
    super.initState();
    _controller.refreshWalletAndWithdrawals();
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    super.dispose();
  }

  Future<void> _submitWithdraw() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final amount = double.tryParse(_amountCtrl.text.trim());
    if (amount == null || amount <= 0) return;

    final ok = await _controller.requestWithdraw(amount);
    if (ok && mounted) {
      _amountCtrl.clear();
      FocusScope.of(context).unfocus();
    }
  }

  Future<void> _confirmCancel(WithdrawItemModel item) async {
    final confirmed = await AppConfirmationDialog.show(
      title: 'Cancel withdrawal?',
      message:
          'Cancel your pending withdrawal request #${item.id} for ${PriceFormatter.format(item.amount)}?',
      confirmText: 'Yes, Cancel',
      destructive: true,
      icon: Icons.cancel_outlined,
    );
    if (!confirmed) return;
    await _controller.cancelWithdraw(item.id);
  }

  Color _statusColor(String status) {
    final s = status.toLowerCase();
    if (s == 'approved' || s == 'completed' || s == 'paid') {
      return AppColors.success;
    }
    if (s == 'pending') return AppColors.warning;
    if (s == 'denied' || s == 'rejected' || s == 'cancelled') {
      return AppColors.error;
    }
    return AppColors.textSecondary;
  }

  String _maskAccount(String accountNo) {
    final clean = accountNo.trim();
    if (clean.length <= 4) return clean;
    return 'â€¢â€¢â€¢â€¢ ${clean.substring(clean.length - 4)}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Withdrawals'),
        actions: [
          Obx(() => IconButton(
                tooltip: 'Refresh',
                onPressed: _controller.isWithdrawalsLoading.value
                    ? null
                    : _controller.refreshWalletAndWithdrawals,
                icon: const Icon(Icons.refresh_rounded),
              )),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Obx(() {
          final isInitialLoading = _controller.isWithdrawalsLoading.value &&
              !_controller.hasWalletLoaded.value &&
              !_controller.hasWithdrawalsLoaded.value;

          if (isInitialLoading) {
            return const Center(child: AppLoader());
          }

        final wallet = _controller.wallet.value;
        final bank = wallet.bankInfo;
        final hasBank = wallet.hasBankInfo ||
            (bank != null &&
                bank.accountNo.trim().isNotEmpty &&
                bank.bankName.trim().isNotEmpty);

        final allItems = _controller.withdrawals;
        final statuses = <String>{
          'all',
          ...allItems.map((w) => w.status.toLowerCase()),
        }.toList();

        final activeFilter =
            statuses.contains(_selectedFilter) ? _selectedFilter : 'all';
        final filtered = activeFilter == 'all'
            ? allItems
            : allItems
                .where((w) => w.status.toLowerCase() == activeFilter)
                .toList();

        return RefreshIndicator(
          onRefresh: _controller.refreshWalletAndWithdrawals,
          child: ContentContainer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 1. Wallet summary
                AppSection(
                  title: 'Wallet Summary',
                  icon: Icons.account_balance_wallet_rounded,
                  child: (_controller.walletError.value != null &&
                          !_controller.hasWalletLoaded.value)
                      ? AppEmptyState(
                          icon: Icons.error_outline_rounded,
                          title: 'Could not load wallet',
                          message: _controller.walletError.value!,
                          action: AppButton(
                            label: 'Retry',
                            icon: Icons.refresh_rounded,
                            onPressed: _controller.refreshWalletAndWithdrawals,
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
                              value:
                                  PriceFormatter.format(wallet.pendingWithdraw),
                              color: AppColors.warning,
                            ),
                            MoneyTile(
                              label: 'Total Withdrawn',
                              value:
                                  PriceFormatter.format(wallet.totalWithdrawn),
                              color: AppColors.info,
                            ),
                            MoneyTile(
                              label: 'Collected Cash',
                              value:
                                  PriceFormatter.format(wallet.collectedCash),
                              color: AppColors.secondary,
                            ),
                            MoneyTile(
                              label: 'Lifetime Earning',
                              value: PriceFormatter.format(wallet.totalEarning),
                              color: AppColors.primary,
                            ),
                          ],
                        ),
                ),
                const SizedBox(height: AppSizes.md),

                // 2. Bank account info
                AppSection(
                  title: 'Bank Account',
                  icon: Icons.account_balance_rounded,
                  trailing: TextButton.icon(
                    onPressed: _controller.isSubmitting.value
                        ? null
                        : () => Phase5SettingsSheets.showBankInfoDialog(
                              context,
                              _controller,
                            ),
                    icon: Icon(
                      hasBank ? Icons.edit_rounded : Icons.add_rounded,
                      size: 18,
                    ),
                    label: Text(hasBank ? 'Edit' : 'Add'),
                  ),
                  child: hasBank && bank != null
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              bank.bankName,
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${bank.holderName} Â· ${bank.branch}',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'A/C: ${_maskAccount(bank.accountNo)}   IFSC: ${bank.ifscCode}',
                              style: theme.textTheme.bodySmall?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        )
                      : AppEmptyState(
                          icon: Icons.account_balance_outlined,
                          title: 'No bank account added',
                          message:
                              'Add your bank details to receive withdrawal payouts.',
                          action: AppButton(
                            label: 'Add Bank Info',
                            icon: Icons.add_rounded,
                            type: AppButtonType.outlined,
                            onPressed: () =>
                                Phase5SettingsSheets.showBankInfoDialog(
                              context,
                              _controller,
                            ),
                          ),
                        ),
                ),
                const SizedBox(height: AppSizes.md),

                // 3. Request withdrawal form
                AppSection(
                  title: 'Request Withdrawal',
                  icon: Icons.arrow_upward_rounded,
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (!hasBank) ...[
                          Container(
                            padding: const EdgeInsets.all(AppSizes.sm),
                            margin: const EdgeInsets.only(bottom: AppSizes.sm),
                            decoration: BoxDecoration(
                              color: AppColors.warning.withValues(alpha: 0.1),
                              borderRadius:
                                  BorderRadius.circular(AppSizes.cardRadiusSm),
                              border: Border.all(
                                color:
                                    AppColors.warning.withValues(alpha: 0.35),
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
                          controller: _amountCtrl,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: InputDecoration(
                            labelText: 'Withdrawal Amount',
                            prefixText: 'â‚¹ ',
                            hintText: 'Enter amount',
                            helperText: _controller.hasWalletLoaded.value
                                ? 'Available: ${PriceFormatter.format(wallet.balance)}'
                                : null,
                          ),
                          validator: (v) {
                            final val = double.tryParse((v ?? '').trim());
                            if (val == null || val <= 0) {
                              return 'Enter a valid amount greater than 0';
                            }
                            if (_controller.hasWalletLoaded.value &&
                                val > wallet.balance) {
                              return 'Amount cannot exceed available balance (${PriceFormatter.format(wallet.balance)})';
                            }
                            return null;
                          },
                        ),
                        if (_controller.hasWalletLoaded.value &&
                            wallet.balance > 0) ...[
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
                                'Max: ${PriceFormatter.format(wallet.balance)}',
                              ),
                              onPressed: () {
                                _amountCtrl.text =
                                    wallet.balance.toStringAsFixed(2);
                              },
                            ),
                          ),
                        ],
                        const SizedBox(height: AppSizes.md),
                        AppButton(
                          label: 'Submit Withdrawal Request',
                          icon: Icons.send_rounded,
                          expand: true,
                          isLoading: _controller.isSubmitting.value,
                          onPressed: _submitWithdraw,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSizes.md),

                // 4. Withdrawal history
                AppSection(
                  title: 'Withdrawal History',
                  icon: Icons.history_rounded,
                  trailing: Text(
                    '${_controller.totalWithdrawals.value > 0 ? _controller.totalWithdrawals.value : allItems.length} total',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (_controller.withdrawalsError.value != null &&
                          !_controller.hasWithdrawalsLoaded.value)
                        AppEmptyState(
                          icon: Icons.error_outline_rounded,
                          title: 'Could not load withdrawals',
                          message: _controller.withdrawalsError.value!,
                          action: AppButton(
                            label: 'Retry',
                            icon: Icons.refresh_rounded,
                            onPressed: _controller.refreshWalletAndWithdrawals,
                          ),
                        )
                      else ...[
                        if (allItems.isNotEmpty) ...[
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: [
                                for (final status in statuses)
                                  Padding(
                                    padding: const EdgeInsets.only(
                                      right: AppSizes.sm,
                                    ),
                                    child: ChoiceChip(
                                      label: Text(
                                        status == 'all'
                                            ? 'All'
                                            : status[0].toUpperCase() +
                                                status.substring(1),
                                      ),
                                      selected: activeFilter == status,
                                      onSelected: (_) => setState(
                                        () => _selectedFilter = status,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          const SizedBox(height: AppSizes.md),
                        ],
                        if (filtered.isEmpty)
                          const AppEmptyState(
                            icon: Icons.payments_outlined,
                            title: 'No withdrawal requests',
                            message:
                                'Your withdrawal requests and payout status will appear here.',
                          )
                        else
                          Column(
                            children: [
                              for (var i = 0; i < filtered.length; i++) ...[
                                _WithdrawalRow(
                                  item: filtered[i],
                                  color: _statusColor(filtered[i].status),
                                  isSubmitting: _controller.isSubmitting.value,
                                  onCancel: () => _confirmCancel(filtered[i]),
                                ),
                                if (i < filtered.length - 1)
                                  Divider(
                                    height: AppSizes.md,
                                    color: theme.dividerColor,
                                  ),
                              ],
                            ],
                          ),
                        if (_controller.hasMoreWithdrawals.value) ...[
                          const SizedBox(height: AppSizes.md),
                          AppButton(
                            label: 'Load More',
                            type: AppButtonType.outlined,
                            isLoading: _controller.isWithdrawalsLoadingMore.value,
                            onPressed: _controller.loadMoreWithdrawals,
                          ),
                        ],
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      }),
      ),
    );
  }
}

class _WithdrawalRow extends StatelessWidget {
  const _WithdrawalRow({
    required this.item,
    required this.color,
    required this.isSubmitting,
    required this.onCancel,
  });

  final WithdrawItemModel item;
  final Color color;
  final bool isSubmitting;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isPending = item.status.toLowerCase() == 'pending';

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(AppSizes.cardRadiusSm),
          ),
          child: Icon(
            isPending
                ? Icons.schedule_rounded
                : item.status.toLowerCase() == 'approved'
                    ? Icons.check_circle_outline_rounded
                    : Icons.receipt_long_rounded,
            color: color,
            size: 20,
          ),
        ),
        const SizedBox(width: AppSizes.sm + AppSizes.xs),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    PriceFormatter.format(item.amount),
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(width: AppSizes.sm),
                  Text(
                    '#${item.id}',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
              if (item.requestedAt != null) ...[
                const SizedBox(height: 2),
                Text(
                  DateFormatter.dateTime(item.requestedAt!),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
              if (item.transactionNote != null &&
                  item.transactionNote!.trim().isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  item.transactionNote!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(width: AppSizes.sm),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            AppStatusBadge(
              label: item.status.toUpperCase(),
              color: color,
            ),
            if (isPending) ...[
              const SizedBox(height: 4),
              TextButton(
                onPressed: isSubmitting ? null : onCancel,
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.error,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.sm,
                    vertical: 2,
                  ),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text('Cancel'),
              ),
            ],
          ],
        ),
      ],
    );
  }
}
