import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/utils/helpers/responsive_helper.dart';
import 'package:burrfy_kitchen/core/widgets/app_button.dart';
import 'package:burrfy_kitchen/core/widgets/app_empty_state.dart';
import '../../controllers/order_search_controller.dart';
import '../orders/widgets/order_card.dart';
import '../orders/widgets/orders_shimmer.dart';

class OrderSearchScreen extends StatefulWidget {
  const OrderSearchScreen({super.key});

  @override
  State<OrderSearchScreen> createState() => _OrderSearchScreenState();
}

class _OrderSearchScreenState extends State<OrderSearchScreen> {
  late final OrderSearchController controller;
  late final TextEditingController _textController;
  late final ScrollController _scrollController;
  late final FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    controller = Get.find<OrderSearchController>();
    _textController = TextEditingController();
    _scrollController = ScrollController()..addListener(_onScroll);
    _focusNode = FocusNode();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    _textController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 250) {
      controller.loadMore();
    }
  }

  void _clearSearch() {
    _textController.clear();
    controller.clear();
    _focusNode.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pad = ResponsiveHelper.isMobile(context) ? AppSizes.md : AppSizes.lg;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Padding(
          padding: const EdgeInsets.only(right: AppSizes.md),
          child: TextField(
            controller: _textController,
            focusNode: _focusNode,
            textInputAction: TextInputAction.search,
            keyboardType: TextInputType.number,
            onChanged: controller.onQueryChanged,
            onSubmitted: controller.search,
            decoration: InputDecoration(
              hintText: 'Search by order ID (e.g. 100207)',
              prefixIcon: const Icon(
                Icons.search_rounded,
                size: AppSizes.iconMd - AppSizes.xs,
              ),
              suffixIcon: Obx(() {
                if (controller.query.value.isEmpty) {
                  return const SizedBox.shrink();
                }
                return IconButton(
                  tooltip: 'Clear search',
                  onPressed: _clearSearch,
                  icon: const Icon(Icons.close_rounded, size: 20),
                );
              }),
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: AppSizes.md,
                vertical: AppSizes.sm + 2,
              ),
            ),
          ),
        ),
      ),
      body: SafeArea(
        top: false,
        child: RefreshIndicator(
          onRefresh: () async {
            if (controller.query.value.trim().isNotEmpty) {
              await controller.search(controller.query.value);
            }
          },
          child: SingleChildScrollView(
            controller: _scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.all(pad),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppSizes.maxContentWidth,
                ),
                child: Obx(() {
                  if (controller.isLoading.value) {
                    return const OrdersShimmer(count: 3);
                  }

                  final error = controller.errorMessage.value;
                  if (error != null && controller.results.isEmpty) {
                    return AppEmptyState(
                      icon: Icons.error_outline_rounded,
                      title: 'Search failed',
                      message: error,
                      action: AppButton(
                        label: 'Retry',
                        icon: Icons.refresh_rounded,
                        onPressed: () => controller.search(),
                      ),
                    );
                  }

                  if (!controller.hasSearched.value) {
                    return const AppEmptyState(
                      icon: Icons.search_rounded,
                      title: 'Search orders',
                      message:
                          'Enter an order ID to quickly find an order and view its details.',
                    );
                  }

                  final list = controller.results;
                  if (list.isEmpty) {
                    return AppEmptyState(
                      icon: Icons.receipt_long_outlined,
                      title: 'No orders found',
                      message:
                          'No orders matched "${controller.query.value}". Try another order ID.',
                      action: AppButton(
                        label: 'Clear search',
                        type: AppButtonType.outlined,
                        icon: Icons.close_rounded,
                        onPressed: _clearSearch,
                      ),
                    );
                  }

                  final total = controller.totalSize.value > list.length
                      ? controller.totalSize.value
                      : list.length;

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSizes.sm + 4),
                        child: Text(
                          '$total order${total == 1 ? '' : 's'} found',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      ResponsiveWrap(
                        minItemWidth: AppSizes.imgLg * 3,
                        maxColumns: 3,
                        children: [
                          for (final order in list) OrderCard(order: order),
                        ],
                      ),
                      if (controller.isLoadingMore.value)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: AppSizes.md),
                          child: Center(child: CircularProgressIndicator()),
                        )
                      else if (controller.hasMore.value)
                        Padding(
                          padding: const EdgeInsets.only(top: AppSizes.md),
                          child: Center(
                            child: AppButton(
                              label: 'Load more',
                              type: AppButtonType.outlined,
                              icon: Icons.expand_more_rounded,
                              onPressed: controller.loadMore,
                            ),
                          ),
                        ),
                    ],
                  );
                }),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
