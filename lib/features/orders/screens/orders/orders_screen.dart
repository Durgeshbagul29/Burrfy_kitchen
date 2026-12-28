import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:burrfy_kitchen/core/layout/navigation_controller.dart';
import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/utils/helpers/responsive_helper.dart';
import 'package:burrfy_kitchen/core/widgets/app_button.dart';
import 'package:burrfy_kitchen/core/widgets/app_empty_state.dart';
import 'package:burrfy_kitchen/core/widgets/app_filter_bar.dart';
import 'package:burrfy_kitchen/core/widgets/app_text_field.dart';
import '../../controllers/orders_controller.dart';
import 'package:burrfy_kitchen/features/orders/models/order_enums.dart';
import 'widgets/order_card.dart';
import 'widgets/orders_pagination_footer.dart';
import 'widgets/orders_shimmer.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  static const int _tabIndex = 1;
  static const List<OrderStatus?> _filters = [
    null,
    OrderStatus.newOrder,
    OrderStatus.accepted,
    OrderStatus.preparing,
    OrderStatus.ready,
    OrderStatus.completed,
    OrderStatus.cancelled,
  ];

  late final OrdersController controller;
  late final ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    controller = Get.find<OrdersController>();
    _scrollController = ScrollController()..addListener(_onScroll);
    if (Get.isRegistered<NavigationController>()) {
      Get.find<NavigationController>()
          .registerScrollController(_tabIndex, _scrollController);
    }
  }

  @override
  void dispose() {
    if (Get.isRegistered<NavigationController>()) {
      Get.find<NavigationController>()
          .unregisterScrollController(_tabIndex, _scrollController);
    }
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 250) {
      controller.loadMore();
    }
  }

  @override
  Widget build(BuildContext context) {
    final pad = ResponsiveHelper.isMobile(context) ? AppSizes.md : AppSizes.lg;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Orders'),
      ),
      body: SafeArea(
        top: false,
        child: RefreshIndicator(
          onRefresh: controller.load,
          child: SingleChildScrollView(
            controller: _scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.all(pad),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppSizes.maxContentWidth,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AppTextField(
                      hint: 'Search by order ID, customer or item',
                      prefixIcon: Icons.search_rounded,
                      onChanged: (v) => controller.searchQuery.value = v,
                    ),
                    const SizedBox(height: AppSizes.sm + AppSizes.xs),
                    Obx(() {
                      final totalCount =
                          controller.totalOrders.value > controller.orders.length
                              ? controller.totalOrders.value
                              : controller.orders.length;
                      return AppFilterBar(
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
                          totalCount,
                          for (final s in _filters.skip(1))
                            controller.countOf(s!),
                        ],
                      );
                    }),
                    const SizedBox(height: AppSizes.md),
                    Obx(() {
                      if (controller.isLoading.value) {
                        return const OrdersShimmer();
                      }
                      final error = controller.errorMessage.value;
                      if (error != null && controller.orders.isEmpty) {
                        return AppEmptyState(
                          icon: Icons.error_outline_rounded,
                          title: 'Could not load orders',
                          message: error,
                          action: AppButton(
                            label: 'Retry',
                            icon: Icons.refresh_rounded,
                            onPressed: controller.load,
                          ),
                        );
                      }
                      final list = controller.filteredOrders;
                      if (list.isEmpty) {
                        return Column(
                          children: [
                            const AppEmptyState(
                              icon: Icons.receipt_long_outlined,
                              title: 'No orders found',
                              message: 'Try a different filter or search term.',
                            ),
                            if (controller.hasMore.value) ...[
                              const SizedBox(height: AppSizes.md),
                              OrdersPaginationFooter(controller: controller),
                            ],
                          ],
                        );
                      }
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          ResponsiveWrap(
                            minItemWidth: AppSizes.imgLg * 3,
                            maxColumns: 3,
                            children: [
                              for (final o in list) OrderCard(order: o),
                            ],
                          ),
                          const SizedBox(height: AppSizes.md),
                          OrdersPaginationFooter(controller: controller),
                        ],
                      );
                    }),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
