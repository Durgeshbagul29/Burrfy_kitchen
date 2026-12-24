import 'package:flutter/material.dart';

import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/widgets/app_button.dart';
import 'package:burrfy_kitchen/core/widgets/app_card.dart';
import 'package:burrfy_kitchen/core/widgets/app_empty_state.dart';
import '../../../models/withdraw_item_model.dart';
import 'withdrawal_row.dart';

class WithdrawalHistorySection extends StatelessWidget {
  const WithdrawalHistorySection({
    super.key,
    required this.allItems,
    required this.filteredItems,
    required this.statuses,
    required this.activeFilter,
    required this.totalWithdrawals,
    required this.withdrawalsError,
    required this.hasWithdrawalsLoaded,
    required this.hasMoreWithdrawals,
    required this.isLoadingMore,
    required this.isSubmitting,
    required this.onFilterSelected,
    required this.onRetry,
    required this.onLoadMore,
    required this.onCancelItem,
  });

  final List<WithdrawItemModel> allItems;
  final List<WithdrawItemModel> filteredItems;
  final List<String> statuses;
  final String activeFilter;
  final int totalWithdrawals;
  final String? withdrawalsError;
  final bool hasWithdrawalsLoaded;
  final bool hasMoreWithdrawals;
  final bool isLoadingMore;
  final bool isSubmitting;
  final ValueChanged<String> onFilterSelected;
  final VoidCallback onRetry;
  final VoidCallback onLoadMore;
  final ValueChanged<WithdrawItemModel> onCancelItem;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AppSection(
      title: 'Withdrawal History',
      icon: Icons.history_rounded,
      trailing: Text(
        '${totalWithdrawals > 0 ? totalWithdrawals : allItems.length} total',
        style: theme.textTheme.labelMedium?.copyWith(
          color: AppColors.textSecondary,
          fontWeight: FontWeight.w600,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (withdrawalsError != null && !hasWithdrawalsLoaded)
            AppEmptyState(
              icon: Icons.error_outline_rounded,
              title: 'Could not load withdrawals',
              message: withdrawalsError!,
              action: AppButton(
                label: 'Retry',
                icon: Icons.refresh_rounded,
                onPressed: onRetry,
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
                        padding: const EdgeInsets.only(right: AppSizes.sm),
                        child: ChoiceChip(
                          label: Text(
                            status == 'all'
                                ? 'All'
                                : status[0].toUpperCase() + status.substring(1),
                          ),
                          selected: activeFilter == status,
                          onSelected: (_) => onFilterSelected(status),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: AppSizes.md),
            ],
            if (filteredItems.isEmpty)
              const AppEmptyState(
                icon: Icons.payments_outlined,
                title: 'No withdrawal requests',
                message:
                    'Your withdrawal requests and payout status will appear here.',
              )
            else
              Column(
                children: [
                  for (var i = 0; i < filteredItems.length; i++) ...[
                    WithdrawalRow(
                      item: filteredItems[i],
                      color: WithdrawalRow.statusColor(filteredItems[i].status),
                      isSubmitting: isSubmitting,
                      onCancel: () => onCancelItem(filteredItems[i]),
                    ),
                    if (i < filteredItems.length - 1)
                      Divider(
                        height: AppSizes.md,
                        color: theme.dividerColor,
                      ),
                  ],
                ],
              ),
            if (hasMoreWithdrawals) ...[
              const SizedBox(height: AppSizes.md),
              AppButton(
                label: 'Load More',
                type: AppButtonType.outlined,
                isLoading: isLoadingMore,
                onPressed: onLoadMore,
              ),
            ],
          ],
        ],
      ),
    );
  }
}
