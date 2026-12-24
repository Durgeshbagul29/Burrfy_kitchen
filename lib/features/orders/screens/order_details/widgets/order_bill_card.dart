import 'package:flutter/material.dart';

import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/utils/formatters/price_formatter.dart';
import 'package:burrfy_kitchen/core/widgets/app_card.dart';
import 'package:burrfy_kitchen/features/orders/models/order_model.dart';

class OrderBillCard extends StatelessWidget {
  const OrderBillCard({super.key, required this.order});

  final OrderModel order;

  @override
  Widget build(BuildContext context) {
    return AppSection(
      title: 'Bill Summary',
      icon: Icons.calculate_outlined,
      child: Column(
        children: [
          InfoRow(
            label: 'Subtotal',
            value: PriceFormatter.format(order.subtotal),
          ),
          if (order.couponDiscountAmount > 0)
            InfoRow(
              label: 'Coupon discount',
              value: '-${PriceFormatter.format(order.couponDiscountAmount)}',
            ),
          if (order.restaurantDiscountAmount > 0)
            InfoRow(
              label: 'Restaurant discount',
              value: '-${PriceFormatter.format(order.restaurantDiscountAmount)}',
            ),
          InfoRow(
            label: 'Taxes',
            value: order.tax == 0 ? 'â‚¹0.00' : PriceFormatter.format(order.tax),
          ),
          InfoRow(
            label: 'Delivery charges',
            value: order.deliveryCharge == 0
                ? 'Free'
                : PriceFormatter.format(order.deliveryCharge),
          ),
          const Divider(height: AppSizes.md + AppSizes.xs),
          InfoRow(
            label: 'Total',
            value: PriceFormatter.format(order.total),
            bold: true,
          ),
        ],
      ),
    );
  }
}
