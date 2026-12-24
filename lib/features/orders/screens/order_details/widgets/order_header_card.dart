import 'package:flutter/material.dart';

import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/utils/formatters/date_formatter.dart';
import 'package:burrfy_kitchen/core/widgets/app_card.dart';
import 'package:burrfy_kitchen/core/widgets/app_status_badge.dart';
import 'package:burrfy_kitchen/features/orders/models/order_enums.dart';
import 'package:burrfy_kitchen/features/orders/models/order_model.dart';
import '../../orders/widgets/order_action_buttons.dart';

class OrderHeaderCard extends StatelessWidget {
  const OrderHeaderCard({super.key, required this.order});

  final OrderModel order;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppSection(
      title: 'Order Information',
      icon: Icons.receipt_long_rounded,
      trailing: AppStatusBadge(
        label: order.status.label,
        color: order.status.color,
        icon: order.status.icon,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InfoRow(label: 'Order ID', value: '#${order.id}', bold: true),
          InfoRow(
            label: 'Placed on',
            value: DateFormatter.dateTime(order.placedAt),
          ),
          if (order.isScheduled && order.scheduleAt != null)
            InfoRow(
              label: 'Scheduled for',
              value: DateFormatter.dateTime(order.scheduleAt!),
            ),
          if (order.otp != null)
            InfoRow(label: 'Delivery OTP', value: order.otp, bold: true),
          InfoRow(
            label: 'Order type',
            valueWidget: AppStatusBadge(
              label: order.type.label,
              color: AppColors.textSecondary,
              icon: order.type.icon,
            ),
          ),
          if (order.prepMinutes != null)
            InfoRow(
              label: 'Preparation time',
              value: '${order.prepMinutes} minutes',
            ),
          if (order.rejectionReason != null)
            InfoRow(label: 'Rejection reason', value: order.rejectionReason),
          if (order.status.hasNextAction) ...[
            const SizedBox(height: AppSizes.sm + AppSizes.xs),
            Text(
              'Actions',
              style: theme.textTheme.labelLarge
                  ?.copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: AppSizes.sm),
            Align(
              alignment: Alignment.centerLeft,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppSizes.imgXXl * 2 + AppSizes.lg,
                ),
                child: OrderActionButtons(order: order, compact: false),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
