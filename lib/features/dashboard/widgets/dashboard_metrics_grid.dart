import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:burrfy_kitchen/core/layout/navigation_controller.dart';
import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/utils/helpers/responsive_helper.dart';
import 'package:burrfy_kitchen/core/widgets/app_card.dart';
import 'package:burrfy_kitchen/features/orders/controllers/orders_controller.dart';
import 'package:burrfy_kitchen/features/orders/models/order_model.dart';
import 'package:burrfy_kitchen/features/tiffin/controllers/tiffin_controller.dart';
import 'package:burrfy_kitchen/features/tiffin/models/subscription_model.dart';

class DashboardMetricsGrid extends StatelessWidget {
  const DashboardMetricsGrid({super.key});

  @override
  Widget build(BuildContext context) {
    final ordersCtrl = Get.find<OrdersController>();
    final tiffinCtrl = Get.find<TiffinController>();
    final navCtrl = Get.find<NavigationController>();

    return Obx(() {
      final newOrders = ordersCtrl.countOf(OrderStatus.newOrder);
      final preparing = ordersCtrl.countOf(OrderStatus.preparing);
      final ready = ordersCtrl.countOf(OrderStatus.ready);
      final tiffinRequests = tiffinCtrl.countOf(SubscriptionStatus.newRequest);

      return ResponsiveWrap(
        minItemWidth: AppSizes.imgXl,
        maxColumns: 4,
        children: [
          _MetricTile(
            label: 'New Orders',
            value: newOrders,
            icon: Icons.notifications_active_rounded,
            color: AppColors.primary,
            onTap: () {
              ordersCtrl.selectedStatus.value = OrderStatus.newOrder;
              navCtrl.go(1);
            },
          ),
          _MetricTile(
            label: 'Preparing',
            value: preparing,
            icon: Icons.soup_kitchen_rounded,
            color: AppColors.warning,
            onTap: () {
              ordersCtrl.selectedStatus.value = OrderStatus.preparing;
              navCtrl.go(1);
            },
          ),
          _MetricTile(
            label: 'Ready',
            value: ready,
            icon: Icons.takeout_dining_rounded,
            color: AppColors.success,
            onTap: () {
              ordersCtrl.selectedStatus.value = OrderStatus.ready;
              navCtrl.go(1);
            },
          ),
          _MetricTile(
            label: 'Tiffin Requests',
            value: tiffinRequests,
            icon: Icons.lunch_dining_rounded,
            color: AppColors.info,
            onTap: () {
              tiffinCtrl.selectedStatus.value = SubscriptionStatus.newRequest;
              navCtrl.go(2);
            },
          ),
        ],
      );
    });
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String label;
  final int value;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppSizes.borderRadiusXl),
      child: Row(
        children: [
          Container(
            width: AppSizes.buttonHeight - AppSizes.xs,
            height: AppSizes.buttonHeight - AppSizes.xs,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(AppSizes.cardRadiusMd),
            ),
            child: Icon(icon, color: color, size: AppSizes.fontSizeXl),
          ),
          const SizedBox(width: AppSizes.sm + AppSizes.xs),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$value',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    height: 1.1,
                  ),
                ),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            Icons.chevron_right_rounded,
            size: AppSizes.fontSizeLg,
            color: AppColors.textSecondary.withValues(alpha: 0.7),
          ),
        ],
      ),
    );
  }
}
