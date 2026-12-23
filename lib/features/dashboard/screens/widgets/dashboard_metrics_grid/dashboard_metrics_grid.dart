import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:burrfy_kitchen/core/layout/navigation_controller.dart';
import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/utils/helpers/responsive_helper.dart';
import 'package:burrfy_kitchen/features/orders/controllers/orders_controller.dart';
import 'package:burrfy_kitchen/features/orders/models/order_model.dart';
import 'package:burrfy_kitchen/features/tiffin/controllers/tiffin_controller.dart';
import 'package:burrfy_kitchen/features/tiffin/models/subscription_enums.dart';
import 'metric_tile.dart';

class DashboardMetricsGrid extends StatelessWidget {
  const DashboardMetricsGrid({super.key});

  @override
  Widget build(BuildContext context) {
    final ordersCtrl = Get.find<OrdersController>();
    final tiffinCtrl = Get.find<TiffinController>();
    final navCtrl = Get.find<NavigationController>();

    return Obx(() {
      final ordersFailed =
          ordersCtrl.errorMessage.value != null && ordersCtrl.orders.isEmpty;
      final tiffinFailed = tiffinCtrl.errorMessage.value != null &&
          tiffinCtrl.subscriptions.isEmpty;

      final newOrders = ordersCtrl.countOf(OrderStatus.newOrder);
      final preparing = ordersCtrl.countOf(OrderStatus.preparing);
      final ready = ordersCtrl.countOf(OrderStatus.ready);
      final tiffinRequests = tiffinCtrl.countOf(SubscriptionStatus.newRequest);

      return ResponsiveWrap(
        minItemWidth: AppSizes.imgXl,
        maxColumns: 4,
        children: [
          MetricTile(
            label: 'New Orders',
            value: newOrders,
            valueText: ordersFailed ? '—' : null,
            icon: Icons.notifications_active_rounded,
            color: AppColors.primary,
            onTap: () {
              ordersCtrl.selectedStatus.value = OrderStatus.newOrder;
              navCtrl.go(1);
            },
          ),
          MetricTile(
            label: 'Preparing',
            value: preparing,
            valueText: ordersFailed ? '—' : null,
            icon: Icons.soup_kitchen_rounded,
            color: AppColors.warning,
            onTap: () {
              ordersCtrl.selectedStatus.value = OrderStatus.preparing;
              navCtrl.go(1);
            },
          ),
          MetricTile(
            label: 'Ready',
            value: ready,
            valueText: ordersFailed ? '—' : null,
            icon: Icons.takeout_dining_rounded,
            color: AppColors.success,
            onTap: () {
              ordersCtrl.selectedStatus.value = OrderStatus.ready;
              navCtrl.go(1);
            },
          ),
          MetricTile(
            label: 'Tiffin Requests',
            value: tiffinRequests,
            valueText: tiffinFailed ? '—' : null,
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
