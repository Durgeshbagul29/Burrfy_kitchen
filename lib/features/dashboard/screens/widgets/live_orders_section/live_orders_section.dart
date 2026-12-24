import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:burrfy_kitchen/core/layout/navigation_controller.dart';
import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/widgets/app_button.dart';
import 'package:burrfy_kitchen/core/widgets/app_card.dart';
import 'package:burrfy_kitchen/core/widgets/app_empty_state.dart';
import 'package:burrfy_kitchen/features/orders/controllers/orders_controller.dart';
import 'package:burrfy_kitchen/features/orders/models/order_enums.dart';
import 'live_order_row.dart';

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
        final ordersErr = ordersCtrl.errorMessage.value;
        if (ordersErr != null && ordersCtrl.orders.isEmpty) {
          return AppEmptyState(
            icon: Icons.error_outline_rounded,
            title: 'Could not load live orders',
            message: ordersErr,
            action: AppButton(
              label: 'Retry',
              icon: Icons.refresh_rounded,
              onPressed: ordersCtrl.load,
            ),
          );
        }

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
              LiveOrderRow(order: active[i]),
              if (i < active.length - 1)
                Divider(height: AppSizes.md, color: theme.dividerColor),
            ],
          ],
        );
      }),
    );
  }
}
