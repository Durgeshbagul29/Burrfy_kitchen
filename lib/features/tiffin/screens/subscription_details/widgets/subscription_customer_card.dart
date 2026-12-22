import 'package:flutter/material.dart';

import 'package:burrfy_kitchen/core/widgets/app_card.dart';
import '../../../models/subscription_enums.dart';
import '../../../models/subscription_model.dart';

class SubscriptionCustomerCard extends StatelessWidget {
  const SubscriptionCustomerCard({super.key, required this.subscription});

  final SubscriptionModel subscription;

  @override
  Widget build(BuildContext context) {
    final s = subscription;
    return AppSection(
      title: 'Customer Information',
      icon: Icons.person_outline_rounded,
      child: Column(
        children: [
          InfoRow(label: 'Name', value: s.customerName),
          if (s.phone.isNotEmpty) InfoRow(label: 'Phone', value: s.phone),
          if (s.userId != null)
            InfoRow(label: 'Customer ID', value: '#${s.userId}'),
          if (s.address.trim().isNotEmpty)
            InfoRow(
              label: s.fulfilment == FulfilmentType.delivery
                  ? 'Delivery address'
                  : 'Handover',
              value: s.address,
            ),
        ],
      ),
    );
  }
}
