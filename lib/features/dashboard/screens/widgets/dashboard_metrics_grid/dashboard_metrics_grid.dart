import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:burrfy_kitchen/core/layout/navigation_controller.dart';
import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/widgets/app_card.dart';
import 'package:burrfy_kitchen/features/orders/controllers/orders_controller.dart';
import 'package:burrfy_kitchen/features/orders/models/order_enums.dart';
import 'metric_tile.dart';

class DashboardMetricsGrid extends StatelessWidget {
  const DashboardMetricsGrid({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final ordersCtrl = Get.find<OrdersController>();
    final navCtrl = Get.find<NavigationController>();

    return Obx(() {
      final ordersFailed =
          ordersCtrl.errorMessage.value != null && ordersCtrl.orders.isEmpty;

      final newOrders = ordersCtrl.countOf(OrderStatus.newOrder);
      final preparing = ordersCtrl.countOf(OrderStatus.preparing);
      final ready = ordersCtrl.countOf(OrderStatus.ready);
      final totalActive = newOrders + preparing + ready;

      return AppCard(
        padding: const EdgeInsets.all(AppSizes.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: isDark ? 0.2 : 0.12),
                    borderRadius: BorderRadius.circular(AppSizes.borderRadiusMd),
                  ),
                  child: const Icon(
                    Icons.receipt_long_rounded,
                    size: 19,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: AppSizes.sm + 2),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Orders Overview',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          height: 1.15,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: ordersFailed
                                  ? AppColors.error
                                  : (totalActive > 0
                                      ? AppColors.success
                                      : AppColors.textSecondary),
                            ),
                          ),
                          const SizedBox(width: 5),
                          Text(
                            ordersFailed
                                ? 'Unable to sync'
                                : '$totalActive in pipeline',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: AppColors.textSecondary,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                TextButton(
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSizes.sm,
                      vertical: AppSizes.xs,
                    ),
                  ),
                  onPressed: () {
                    ordersCtrl.selectedStatus.value = null;
                    navCtrl.go(1);
                  },
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('View all'),
                      SizedBox(width: 2),
                      Icon(Icons.chevron_right_rounded, size: 18),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSizes.sm + AppSizes.xs),
            LayoutBuilder(
              builder: (context, constraints) {
                final isCompact = constraints.maxWidth < 380;
                final gap = isCompact ? AppSizes.sm : AppSizes.sm + 2;

                return Row(
                  children: [
                    Expanded(
                      child: MetricTile(
                        label: 'New',
                        value: newOrders,
                        valueText: ordersFailed ? 'â€”' : null,
                        icon: Icons.notifications_active_rounded,
                        color: AppColors.primary,
                        compact: isCompact,
                        onTap: () {
                          ordersCtrl.selectedStatus.value = OrderStatus.newOrder;
                          navCtrl.go(1);
                        },
                      ),
                    ),
                    SizedBox(width: gap),
                    Expanded(
                      child: MetricTile(
                        label: 'Preparing',
                        value: preparing,
                        valueText: ordersFailed ? 'â€”' : null,
                        icon: Icons.soup_kitchen_rounded,
                        color: AppColors.warning,
                        compact: isCompact,
                        onTap: () {
                          ordersCtrl.selectedStatus.value = OrderStatus.preparing;
                          navCtrl.go(1);
                        },
                      ),
                    ),
                    SizedBox(width: gap),
                    Expanded(
                      child: MetricTile(
                        label: 'Ready',
                        value: ready,
                        valueText: ordersFailed ? 'â€”' : null,
                        icon: Icons.takeout_dining_rounded,
                        color: AppColors.success,
                        compact: isCompact,
                        onTap: () {
                          ordersCtrl.selectedStatus.value = OrderStatus.ready;
                          navCtrl.go(1);
                        },
                      ),
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      );
    });
  }
}
