import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/utils/helpers/responsive_helper.dart';
import '../../../core/widgets/app_empty_state.dart';
import '../../../core/widgets/app_filter_bar.dart';
import '../../../core/widgets/app_shimmer.dart';
import '../../../core/widgets/app_text_field.dart';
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
    return Scaffold(
      appBar: AppBar(
        title: const Text('Orders'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppSizes.sm),
            child: IconButton.filledTonal(
              tooltip: 'Refresh',
              onPressed: controller.load,
              icon: const Icon(Icons.refresh_rounded),
            ),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: ContentContainer(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppTextField(
                hint: 'Search by order ID, customer or item',
                prefixIcon: Icons.search_rounded,
                onChanged: (v) => controller.searchQuery.value = v,
              ),
              const SizedBox(height: AppSizes.sm + AppSizes.xs),
              Obx(() => AppFilterBar(
                    labels: const [
                      'All',
                      'New',
                      'Accepted',
                      'Preparing',
                      'Ready',
                      'Completed',
                      'Cancelled',
                    ],
                    selectedIndex:
                        _filters.indexOf(controller.selectedStatus.value),
                    onSelected: (i) =>
                        controller.selectedStatus.value = _filters[i],
                    counts: [
                      controller.orders.length,
                      for (final s in _filters.skip(1)) controller.countOf(s!),
                    ],
                  )),
              const SizedBox(height: AppSizes.md),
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
                  minItemWidth: AppSizes.imgLg * 3,
                  maxColumns: 3,
                  children: [for (final o in list) OrderCard(order: o)],
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}
