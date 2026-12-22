import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import '../../../controllers/orders_controller.dart';

class OrdersPaginationFooter extends StatelessWidget {
  const OrdersPaginationFooter({super.key, required this.controller});

  final OrdersController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Obx(() {
      if (controller.isLoadingMore.value) {
        return const Padding(
          padding: EdgeInsets.symmetric(vertical: AppSizes.md),
          child: Center(
            child: SizedBox(
              width: 28,
              height: 28,
              child: CircularProgressIndicator(
                strokeWidth: 2.8,
                color: AppColors.primary,
              ),
            ),
          ),
        );
      }

      if (controller.hasMore.value) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSizes.sm),
          child: Center(
            child: TextButton.icon(
              onPressed: controller.loadMore,
              icon: const Icon(Icons.expand_more_rounded),
              label: Text(
                'Load more orders (${controller.orders.length}/${controller.totalOrders.value})',
              ),
            ),
          ),
        );
      }

      if (controller.orders.isNotEmpty) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSizes.sm),
          child: Center(
            child: Text(
              'Showing all ${controller.orders.length} order${controller.orders.length == 1 ? '' : 's'}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
        );
      }

      return const SizedBox.shrink();
    });
  }
}
