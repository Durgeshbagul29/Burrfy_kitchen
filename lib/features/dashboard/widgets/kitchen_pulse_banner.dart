import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:burrfy_kitchen/core/routes/app_routes.dart';
import 'package:burrfy_kitchen/core/utils/constants/app_constants.dart';
import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import 'package:burrfy_kitchen/core/utils/formatters/price_formatter.dart';
import 'package:burrfy_kitchen/features/orders/controllers/orders_controller.dart';
import 'package:burrfy_kitchen/features/orders/models/order_model.dart';
import 'package:burrfy_kitchen/features/tiffin/controllers/tiffin_controller.dart';
import 'package:burrfy_kitchen/features/tiffin/models/subscription_model.dart';

class KitchenPulseBanner extends StatelessWidget {
  const KitchenPulseBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ordersCtrl = Get.find<OrdersController>();
    final tiffinCtrl = Get.find<TiffinController>();

    return Obx(() {
      final orders = ordersCtrl.orders;
      final revenue = orders
          .where((o) => o.status != OrderStatus.cancelled)
          .fold<double>(0, (sum, o) => sum + o.total);
      final activeOrders = orders
          .where((o) =>
              o.status == OrderStatus.newOrder ||
              o.status == OrderStatus.accepted ||
              o.status == OrderStatus.preparing ||
              o.status == OrderStatus.ready)
          .length;
      final activeTiffins = tiffinCtrl.countOf(SubscriptionStatus.active);

      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [AppColors.primary, AppColors.primaryDark],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(AppConstants.radius),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.28),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.bolt_rounded,
                          color: Colors.white, size: 14),
                      const SizedBox(width: 4),
                      Text(
                        'Live Kitchen Pulse',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                TextButton.icon(
                  onPressed: () => Get.toNamed(Routes.tiffinPrep),
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.white,
                    backgroundColor: Colors.white.withValues(alpha: 0.16),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  icon: const Icon(Icons.soup_kitchen_rounded, size: 16),
                  label: const Text('Daily Prep'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              'Today\'s Earnings',
              style: theme.textTheme.bodySmall?.copyWith(
                color: Colors.white.withValues(alpha: 0.85),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              PriceFormatter.format(revenue),
              style: theme.textTheme.headlineMedium?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  _PulseMetric(
                    icon: Icons.receipt_long_rounded,
                    label: 'Active Orders',
                    value: '$activeOrders',
                  ),
                  Container(
                    width: 1,
                    height: 28,
                    margin: const EdgeInsets.symmetric(horizontal: 12),
                    color: Colors.white.withValues(alpha: 0.22),
                  ),
                  _PulseMetric(
                    icon: Icons.lunch_dining_rounded,
                    label: 'Active Tiffins',
                    value: '$activeTiffins',
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    });
  }
}

class _PulseMetric extends StatelessWidget {
  const _PulseMetric({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Row(
        children: [
          Icon(icon, color: Colors.white, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    height: 1.1,
                  ),
                ),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: Colors.white.withValues(alpha: 0.85),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
