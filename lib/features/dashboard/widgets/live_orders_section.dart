import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:burrfy_kitchen/core/layout/navigation_controller.dart';
import 'package:burrfy_kitchen/core/routes/app_routes.dart';
import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/utils/formatters/date_formatter.dart';
import 'package:burrfy_kitchen/core/utils/formatters/price_formatter.dart';
import 'package:burrfy_kitchen/core/widgets/app_card.dart';
import 'package:burrfy_kitchen/core/widgets/app_empty_state.dart';
import 'package:burrfy_kitchen/core/widgets/app_status_badge.dart';
import 'package:burrfy_kitchen/features/orders/controllers/orders_controller.dart';
import 'package:burrfy_kitchen/features/orders/models/order_model.dart';

class LiveOrdersSection extends StatelessWidget {
  const LiveOrdersSection({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ordersCtrl = Get.find<OrdersController>();
    final navCtrl = Get.find<NavigationController>();

    return AppSection(
      title: 'Live Kitchen Queue',
      icon: Icons.receipt_long_rounded,
      trailing: TextButton(
        onPressed: () {
          ordersCtrl.selectedStatus.value = null;
          navCtrl.go(1);
        },
        child: const Text('View all'),
      ),
      child: Obx(() {
        final active = ordersCtrl.orders
            .where((o) =>
                o.status != OrderStatus.completed &&
                o.status != OrderStatus.cancelled)
            .take(4)
            .toList();

        if (active.isEmpty) {
          return const AppEmptyState(
            icon: Icons.check_circle_outline_rounded,
            title: 'Kitchen queue is clear',
            message: 'New incoming orders will appear here.',
          );
        }

        return Column(
          children: [
            for (var i = 0; i < active.length; i++) ...[
              _LiveOrderRow(order: active[i]),
              if (i < active.length - 1)
                Divider(height: AppSizes.md, color: theme.dividerColor),
            ],
          ],
        );
      }),
    );
  }
}

class _LiveOrderRow extends StatelessWidget {
  const _LiveOrderRow({required this.order});

  final OrderModel order;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      borderRadius: BorderRadius.circular(AppSizes.cardRadiusSm),
      onTap: () => Get.toNamed(Routes.orderDetails, arguments: order.id),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSizes.xs),
        child: Row(
          children: [
            Container(
              width: AppSizes.buttonHeight - AppSizes.sm,
              height: AppSizes.buttonHeight - AppSizes.sm,
              decoration: BoxDecoration(
                color: order.status.color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(AppSizes.cardRadiusSm),
              ),
              child: Icon(order.status.icon,
                  color: order.status.color,
                  size: AppSizes.iconMd - AppSizes.xs),
            ),
            const SizedBox(width: AppSizes.sm + AppSizes.xs),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        '#${order.id}',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(width: AppSizes.cardRadiusXs),
                      Expanded(
                        child: Text(
                          '· ${order.customerName}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSizes.xs / 2),
                  Text(
                    '${order.itemCount} item${order.itemCount == 1 ? '' : 's'} · ${DateFormatter.relative(order.placedAt)}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSizes.sm),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  PriceFormatter.format(order.total),
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppSizes.xs),
                AppStatusBadge(
                  label: order.status.label,
                  color: order.status.color,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
