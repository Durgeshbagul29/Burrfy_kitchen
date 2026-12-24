import 'package:flutter/material.dart';

import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/utils/formatters/price_formatter.dart';
import 'package:burrfy_kitchen/core/widgets/app_card.dart';
import 'package:burrfy_kitchen/core/widgets/app_status_badge.dart';
import 'package:burrfy_kitchen/features/orders/models/order_enums.dart';
import 'package:burrfy_kitchen/features/orders/models/order_model.dart';

class OrderPaymentCard extends StatelessWidget {
  const OrderPaymentCard({
    super.key,
    required this.order,
    required this.onEditReference,
  });

  final OrderModel order;
  final VoidCallback onEditReference;

  @override
  Widget build(BuildContext context) {
    return AppSection(
      title: 'Payment Information',
      icon: Icons.payments_outlined,
      trailing: IconButton(
        tooltip: 'Edit transaction reference',
        onPressed: onEditReference,
        icon: const Icon(Icons.edit_outlined, size: AppSizes.iconSm + 2),
      ),
      child: Column(
        children: [
          InfoRow(label: 'Method', value: order.formattedPaymentMethod),
          InfoRow(
            label: 'Status',
            valueWidget: AppStatusBadge(
              label: order.paymentStatus.label,
              color: order.paymentStatus.color,
            ),
          ),
          InfoRow(
            label: 'Transaction ID',
            value: order.transactionReference ?? 'Not set',
          ),
          InfoRow(
            label: 'Amount',
            value: PriceFormatter.format(order.total),
            bold: true,
          ),
        ],
      ),
    );
  }
}
