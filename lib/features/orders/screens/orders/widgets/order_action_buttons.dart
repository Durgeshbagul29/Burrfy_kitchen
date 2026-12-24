import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/widgets/app_button.dart';
import 'package:burrfy_kitchen/core/widgets/app_confirmation_dialog.dart';
import '../../../controllers/orders_controller.dart';
import 'package:burrfy_kitchen/features/orders/models/order_enums.dart';
import 'package:burrfy_kitchen/features/orders/models/order_model.dart';
import 'order_dialogs.dart';

class OrderActionButtons extends StatelessWidget {
  const OrderActionButtons({super.key, required this.order, this.compact = true});

  final OrderModel order;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final c = Get.find<OrdersController>();
    switch (order.status) {
      case OrderStatus.newOrder:
        return Row(
          children: [
            Expanded(
              child: AppButton(
                label: 'Reject',
                type: AppButtonType.dangerOutlined,
                icon: Icons.close_rounded,
                compact: compact,
                expand: true,
                onPressed: () => OrderDialogs.reject(order),
              ),
            ),
            const SizedBox(width: AppSizes.cardRadiusSm),
            Expanded(
              child: AppButton(
                label: 'Accept',
                type: AppButtonType.success,
                icon: Icons.check_rounded,
                compact: compact,
                expand: true,
                onPressed: () => OrderDialogs.accept(order),
              ),
            ),
          ],
        );
      case OrderStatus.accepted:
        return AppButton(
          label: 'Start Preparing',
          icon: Icons.soup_kitchen_rounded,
          compact: compact,
          expand: true,
          onPressed: () => c.startPreparing(order.id),
        );
      case OrderStatus.preparing:
        return AppButton(
          label: 'Mark as Ready',
          type: AppButtonType.success,
          icon: Icons.takeout_dining_rounded,
          compact: compact,
          expand: true,
          onPressed: () async {
            final ok = await AppConfirmationDialog.show(
              title: 'Mark order as ready?',
              message: 'Order #${order.id} will be marked ready for '
                  '${order.type == OrderType.delivery ? 'delivery' : 'pickup'}.',
              confirmText: 'Mark Ready',
            );
            if (ok) await c.markReady(order.id);
          },
        );
      case OrderStatus.ready:
        return AppButton(
          label: 'Mark as Completed',
          type: AppButtonType.success,
          icon: Icons.check_circle_outline_rounded,
          compact: compact,
          expand: true,
          onPressed: () async {
            final ok = await AppConfirmationDialog.show(
              title: 'Complete this order?',
              message: 'Confirm that order #${order.id} has been handed over.',
              confirmText: 'Complete',
            );
            if (ok) await c.markCompleted(order.id);
          },
        );
      case OrderStatus.completed:
      case OrderStatus.cancelled:
        return const SizedBox.shrink();
    }
  }
}
