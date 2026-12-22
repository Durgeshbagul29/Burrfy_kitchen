import 'package:flutter/material.dart';

import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import 'package:burrfy_kitchen/core/utils/formatters/price_formatter.dart';
import 'package:burrfy_kitchen/core/widgets/app_card.dart';
import 'package:burrfy_kitchen/core/widgets/app_status_badge.dart';
import '../../../models/subscription_model.dart';

class SubscriptionPaymentCard extends StatelessWidget {
  const SubscriptionPaymentCard({super.key, required this.subscription});

  final SubscriptionModel subscription;

  @override
  Widget build(BuildContext context) {
    final s = subscription;
    return AppSection(
      title: 'Payment Information',
      icon: Icons.payments_outlined,
      child: Column(
        children: [
          InfoRow(
            label: 'Total Amount',
            value: PriceFormatter.format(s.amount),
            bold: true,
          ),
          InfoRow(label: 'Method', value: s.formattedPaymentMethod),
          InfoRow(
            label: 'Status',
            valueWidget: AppStatusBadge(
              label: s.formattedPaymentStatus,
              color: s.isPaid ? AppColors.success : AppColors.warning,
            ),
          ),
        ],
      ),
    );
  }
}
