import 'package:flutter/material.dart';

import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/utils/formatters/date_formatter.dart';
import 'package:burrfy_kitchen/core/utils/formatters/price_formatter.dart';
import 'package:burrfy_kitchen/core/widgets/app_status_badge.dart';
import '../../../models/withdraw_item_model.dart';

class WithdrawalRow extends StatelessWidget {
  const WithdrawalRow({
    super.key,
    required this.item,
    required this.color,
    required this.isSubmitting,
    required this.onCancel,
  });

  final WithdrawItemModel item;
  final Color color;
  final bool isSubmitting;
  final VoidCallback onCancel;

  static Color statusColor(String status) {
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
