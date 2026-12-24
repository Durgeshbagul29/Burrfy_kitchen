import 'package:flutter/material.dart';

import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/utils/formatters/price_formatter.dart';
import 'package:burrfy_kitchen/core/widgets/app_card.dart';
import 'package:burrfy_kitchen/features/orders/models/order_model.dart';

class OrderItemsCard extends StatelessWidget {
  const OrderItemsCard({
    super.key,
    required this.order,
    this.isLoading = false,
  });

  final OrderModel order;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final secondary =
        theme.textTheme.bodySmall?.copyWith(color: AppColors.textSecondary);

    if (order.items.isEmpty) {
      return AppSection(
        title: 'Food Items (${order.itemCount})',
        icon: Icons.restaurant_menu_rounded,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSizes.sm),
          child: Row(
            children: [
              if (isLoading) ...[
                const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: AppSizes.sm + 2),
                Text('Loading food items...', style: secondary),
              ] else
                Text(
                  order.detailsCount > 0
                      ? '${order.detailsCount} item${order.detailsCount == 1 ? '' : 's'} in this order'
                      : 'No item details available',
                  style: secondary,
                ),
            ],
          ),
        ),
      );
    }

    final rows = <Widget>[];
    for (var n = 0; n < order.items.length; n++) {
      final i = order.items[n];
      if (n > 0) rows.add(const Divider(height: AppSizes.md + AppSizes.xs));
      rows.add(
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSizes.sm,
                vertical: AppSizes.xs,
              ),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(AppSizes.borderRadiusMd),
              ),
              child: Text(
                '${i.quantity} x ',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: AppSizes.sm + AppSizes.xs),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    i.name,
                    style: theme.textTheme.bodyLarge
                        ?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  if (i.variation != null)
                    Text('Variation: ${i.variation}', style: secondary),
                  for (final a in i.addons)
                    Text(
                      '+ ${a.name} (${PriceFormatter.format(a.price)})',
                      style: secondary,
                    ),
                  Text(
                    '${PriceFormatter.format(i.unitPrice)} each',
                    style: secondary,
                  ),
                ],
              ),
            ),
            Text(
              PriceFormatter.format(i.total),
              style: theme.textTheme.bodyLarge
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
          ],
        ),
      );
    }
    return AppSection(
      title: 'Food Items (${order.itemCount})',
      icon: Icons.restaurant_menu_rounded,
      child: Column(children: rows),
    );
  }
}
