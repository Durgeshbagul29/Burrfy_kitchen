import 'package:flutter/material.dart';

import 'package:burrfy_kitchen/core/widgets/app_card.dart';
import 'package:burrfy_kitchen/features/orders/models/order_enums.dart';
import 'package:burrfy_kitchen/features/orders/models/order_model.dart';

class OrderCustomerCard extends StatelessWidget {
  const OrderCustomerCard({super.key, required this.order});

  final OrderModel order;

  @override
  Widget build(BuildContext context) {
    return AppSection(
      title: 'Customer Information',
      icon: Icons.person_outline_rounded,
      child: Column(
        children: [
          InfoRow(label: 'Name', value: order.customerName),
          InfoRow(
            label: 'Phone',
            value: order.customerPhone.isEmpty ? '-' : order.customerPhone,
          ),
          if (order.customerEmail != null && order.customerEmail!.isNotEmpty)
            InfoRow(label: 'Email', value: order.customerEmail),
          InfoRow(
            label: order.type == OrderType.delivery ? 'Address' : 'Handover',
            value: order.type == OrderType.delivery
                ? (order.deliveryAddress ?? '-')
                : 'Customer pickup at kitchen',
          ),
        ],
      ),
    );
  }
}
