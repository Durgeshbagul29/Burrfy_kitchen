import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import 'package:burrfy_kitchen/core/utils/helpers/responsive_helper.dart';
import '../../../core/widgets/app_empty_state.dart';
import '../../../core/widgets/app_filter_bar.dart';
import '../../../core/widgets/app_shimmer.dart';
import '../../../core/widgets/app_stat_card.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/page_header.dart';
import '../controllers/orders_controller.dart';
import '../models/order_model.dart';
import '../widgets/order_card.dart';

class OrdersScreen extends GetView<OrdersController> {
  const OrdersScreen({super.key});

  static const List<OrderStatus?> _filters = [
    null,
    OrderStatus.newOrder,
    OrderStatus.accepted,
    OrderStatus.preparing,
    OrderStatus.ready,
    OrderStatus.completed,
    OrderStatus.cancelled,
  ];

  @override
  Widget build(BuildContext context) {
    return ContentContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PageHeader(
            title: 'Orders',
            subtitle: 'Manage incoming food orders',
            actions: [
              IconButton.filledTonal(
                tooltip: 'Refresh',
                onPressed: controller.load,
                icon: const Icon(Icons.refresh_rounded),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Obx(() => ResponsiveWrap(
                minItemWidth: 165,
                maxColumns: 5,
                children: [
                  AppStatCard(
                      label: 'Total Orders',
                      value: controller.orders.length,
                      icon: Icons.receipt_long_rounded,
                      color: AppColors.info),
                  AppStatCard(
                      label: 'New Orders',
                      value: controller.countOf(OrderStatus.newOrder),
                      icon: Icons.notifications_active_rounded,
                      color: AppColors.primary),
                  AppStatCard(
                      label: 'Preparing',
                      value: controller.countOf(OrderStatus.preparing),
                      icon: Icons.soup_kitchen_rounded,
                      color: AppColors.warning),
                  AppStatCard(
                      label: 'Ready',
                      value: controller.countOf(OrderStatus.ready),
                      icon: Icons.takeout_dining_rounded,
                      color: AppColors.success),
                  AppStatCard(
                      label: 'Completed',
                      value: controller.countOf(OrderStatus.completed),
                      icon: Icons.check_circle_rounded,
                      color: AppColors.secondary),
                ],
              )),
          const SizedBox(height: 16),
          AppTextField(
            hint: 'Search by order ID, customer or item',
            prefixIcon: Icons.search_rounded,
            onChanged: (v) => controller.searchQuery.value = v,
          ),
          const SizedBox(height: 12),
          Obx(() => AppFilterBar(
                labels: const [
                  'All', 'New', 'Accepted', 'Preparing', 'Ready', 'Completed', 'Cancelled'
                ],
                selectedIndex: _filters.indexOf(controller.selectedStatus.value),
                onSelected: (i) => controller.selectedStatus.value = _filters[i],
                counts: [
                  controller.orders.length,
                  for (final s in _filters.skip(1)) controller.countOf(s!),
                ],
              )),
          const SizedBox(height: 16),
          Obx(() {
            if (controller.isLoading.value) return const AppShimmerList();
            final list = controller.filteredOrders;
            if (list.isEmpty) {
              return const AppEmptyState(
                icon: Icons.receipt_long_outlined,
                title: 'No orders found',
                message: 'Try a different filter or search term.',
              );
            }
            return ResponsiveWrap(
              minItemWidth: 360,
              maxColumns: 3,
              children: [for (final o in list) OrderCard(order: o)],
            );
          }),
        ],
      ),
    );
  }
}
