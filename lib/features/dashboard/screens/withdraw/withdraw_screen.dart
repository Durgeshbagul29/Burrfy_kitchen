import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/utils/formatters/price_formatter.dart';
import 'package:burrfy_kitchen/core/utils/helpers/responsive_helper.dart';
import 'package:burrfy_kitchen/core/widgets/app_confirmation_dialog.dart';
import 'package:burrfy_kitchen/core/widgets/app_loader.dart';
import '../../controllers/dashboard_controller.dart';
import '../../models/withdraw_item_model.dart';
import '../widgets/phase5_settings_sheets/phase5_settings_sheets.dart';
import 'widgets/bank_account_section.dart';
import 'widgets/request_withdrawal_section.dart';
import 'widgets/wallet_summary_section.dart';
import 'widgets/withdrawal_history_section.dart';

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Withdrawals'),
        actions: [
          Obx(
            () => IconButton(
              tooltip: 'Refresh',
              onPressed: _controller.isWithdrawalsLoading.value
                  ? null
                  : _controller.refreshWalletAndWithdrawals,
              icon: const Icon(Icons.refresh_rounded),
            ),
          ),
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
                  WalletSummarySection(
                    wallet: wallet,
                    walletError: _controller.walletError.value,
                    hasWalletLoaded: _controller.hasWalletLoaded.value,
                    onRetry: _controller.refreshWalletAndWithdrawals,
                  ),
                  const SizedBox(height: AppSizes.md),
                  BankAccountSection(
                    bank: bank,
                    hasBank: hasBank,
                    isSubmitting: _controller.isSubmitting.value,
                    onEditBank: () => Phase5SettingsSheets.showBankInfoDialog(
                      context,
                      _controller,
                    ),
                  ),
                  const SizedBox(height: AppSizes.md),
                  RequestWithdrawalSection(
                    formKey: _formKey,
                    amountController: _amountCtrl,
                    hasBank: hasBank,
                    hasWalletLoaded: _controller.hasWalletLoaded.value,
                    availableBalance: wallet.balance,
                    isSubmitting: _controller.isSubmitting.value,
                    onSubmit: _submitWithdraw,
                  ),
                  const SizedBox(height: AppSizes.md),
                  WithdrawalHistorySection(
                    allItems: allItems,
                    filteredItems: filtered,
                    statuses: statuses,
                    activeFilter: activeFilter,
                    totalWithdrawals: _controller.totalWithdrawals.value,
                    withdrawalsError: _controller.withdrawalsError.value,
                    hasWithdrawalsLoaded:
                        _controller.hasWithdrawalsLoaded.value,
                    hasMoreWithdrawals: _controller.hasMoreWithdrawals.value,
                    isLoadingMore: _controller.isWithdrawalsLoadingMore.value,
                    isSubmitting: _controller.isSubmitting.value,
                    onFilterSelected: (status) => setState(
                      () => _selectedFilter = status,
                    ),
                    onRetry: _controller.refreshWalletAndWithdrawals,
                    onLoadMore: _controller.loadMoreWithdrawals,
                    onCancelItem: _confirmCancel,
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
