import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/utils/formatters/date_formatter.dart';
import 'package:burrfy_kitchen/core/utils/formatters/price_formatter.dart';
import 'package:burrfy_kitchen/core/utils/helpers/responsive_helper.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_empty_state.dart';
import '../../../core/widgets/app_loader.dart';
import '../../../core/widgets/app_status_badge.dart';
import '../../../core/widgets/app_timeline.dart';
import '../controllers/orders_controller.dart';
import '../models/order_model.dart';
import '../widgets/order_action_buttons.dart';

class OrderDetailsScreen extends StatelessWidget {
  const OrderDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final id = Get.arguments as String?;
    final c = Get.find<OrdersController>();
    return Scaffold(
      appBar: AppBar(title: Text('Order #${id ?? ''}')),
      body: SafeArea(
        top: false,
        child: Obx(() {
        if (c.isLoading.value) return const AppLoader();
        final order = id == null ? null : c.byId(id);
        if (order == null) {
          return const AppEmptyState(
              icon: Icons.search_off_rounded, title: 'Order not found');
        }
        return ContentContainer(
          maxWidth: AppSizes.desktopBreakpoint,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _HeaderCard(order: order),
              const SizedBox(height: AppSizes.md),
              TwoColumnLayout(
                left: [_ItemsCard(order: order), _BillCard(order: order)],
                right: [
                  _CustomerCard(order: order),
                  _PaymentCard(order: order),
                  if (order.hasInstructions)
                    AppSection(
                      title: 'Customer Instructions',
                      icon: Icons.sticky_note_2_outlined,
                      child: Text(order.instructions!),
                    ),
                  AppSection(
                    title: 'Order Timeline',
                    icon: Icons.timeline_rounded,
                    child: AppTimeline(items: [
                      for (final t in order.timeline)
                        TimelineItem(t.title, t.time),
                    ]),
                  ),
                ],
              ),
            ],
          ),
        );
      }),
      ),
    );
  }
}

class _HeaderCard extends StatelessWidget {
  const _HeaderCard({required this.order});
  final OrderModel order;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppSection(
      title: 'Order Information',
      icon: Icons.receipt_long_rounded,
      trailing: AppStatusBadge(
          label: order.status.label,
          color: order.status.color,
          icon: order.status.icon),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InfoRow(label: 'Order ID', value: '#${order.id}', bold: true),
          InfoRow(label: 'Placed on', value: DateFormatter.dateTime(order.placedAt)),
          InfoRow(
              label: 'Order type',
              valueWidget: AppStatusBadge(
                  label: order.type.label,
                  color: AppColors.textSecondary,
                  icon: order.type.icon)),
          if (order.prepMinutes != null)
            InfoRow(label: 'Preparation time', value: '${order.prepMinutes} minutes'),
          if (order.rejectionReason != null)
            InfoRow(label: 'Rejection reason', value: order.rejectionReason),
          if (order.status.hasNextAction) ...[
            const SizedBox(height: AppSizes.sm + AppSizes.xs),
            Text('Actions',
                style: theme.textTheme.labelLarge
                    ?.copyWith(color: AppColors.textSecondary)),
            const SizedBox(height: AppSizes.sm),
            Align(
              alignment: Alignment.centerLeft,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                    maxWidth: AppSizes.imgXXl * 2 + AppSizes.lg),
                child: OrderActionButtons(order: order, compact: false),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ItemsCard extends StatelessWidget {
  const _ItemsCard({required this.order});
  final OrderModel order;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final secondary =
        theme.textTheme.bodySmall?.copyWith(color: AppColors.textSecondary);
    final rows = <Widget>[];
    for (var n = 0; n < order.items.length; n++) {
      final i = order.items[n];
      if (n > 0) rows.add(const Divider(height: AppSizes.md + AppSizes.xs));
      rows.add(Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(
                horizontal: AppSizes.sm, vertical: AppSizes.xs),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(AppSizes.borderRadiusMd),
            ),
            child: Text('${i.quantity}×',
                style: theme.textTheme.labelLarge?.copyWith(
                    color: AppColors.primary, fontWeight: FontWeight.w700)),
          ),
          const SizedBox(width: AppSizes.sm + AppSizes.xs),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(i.name,
                    style: theme.textTheme.bodyLarge
                        ?.copyWith(fontWeight: FontWeight.w600)),
                if (i.variation != null)
                  Text('Variation: ${i.variation}', style: secondary),
                for (final a in i.addons)
                  Text('+ ${a.name} (${PriceFormatter.format(a.price)})',
                      style: secondary),
                Text('${PriceFormatter.format(i.unitPrice)} each',
                    style: secondary),
              ],
            ),
          ),
          Text(PriceFormatter.format(i.total),
              style: theme.textTheme.bodyLarge
                  ?.copyWith(fontWeight: FontWeight.w700)),
        ],
      ));
    }
    return AppSection(
      title: 'Food Items (${order.itemCount})',
      icon: Icons.restaurant_menu_rounded,
      child: Column(children: rows),
    );
  }
}

class _BillCard extends StatelessWidget {
  const _BillCard({required this.order});
  final OrderModel order;

  @override
  Widget build(BuildContext context) {
    return AppSection(
      title: 'Bill Summary',
      icon: Icons.calculate_outlined,
      child: Column(
        children: [
          InfoRow(label: 'Subtotal', value: PriceFormatter.format(order.subtotal)),
          InfoRow(label: 'Taxes (GST 5%)', value: PriceFormatter.format(order.tax)),
          InfoRow(
              label: 'Delivery charges',
              value: order.deliveryCharge == 0
                  ? 'Free'
                  : PriceFormatter.format(order.deliveryCharge)),
          const Divider(height: AppSizes.md + AppSizes.xs),
          InfoRow(label: 'Total', value: PriceFormatter.format(order.total), bold: true),
        ],
      ),
    );
  }
}

class _CustomerCard extends StatelessWidget {
  const _CustomerCard({required this.order});
  final OrderModel order;

  @override
  Widget build(BuildContext context) {
    return AppSection(
      title: 'Customer Information',
      icon: Icons.person_outline_rounded,
      child: Column(
        children: [
          InfoRow(label: 'Name', value: order.customerName),
          InfoRow(label: 'Phone', value: order.customerPhone),
          InfoRow(
              label: order.type == OrderType.delivery ? 'Address' : 'Handover',
              value: order.type == OrderType.delivery
                  ? (order.deliveryAddress ?? '-')
                  : 'Customer pickup at kitchen'),
        ],
      ),
    );
  }
}

class _PaymentCard extends StatelessWidget {
  const _PaymentCard({required this.order});
  final OrderModel order;

  @override
  Widget build(BuildContext context) {
    return AppSection(
      title: 'Payment Information',
      icon: Icons.payments_outlined,
      child: Column(
        children: [
          InfoRow(label: 'Method', value: order.paymentMethod),
          InfoRow(
              label: 'Status',
              valueWidget: AppStatusBadge(
                  label: order.paymentStatus.label,
                  color: order.paymentStatus.color)),
          InfoRow(
              label: 'Amount',
              value: PriceFormatter.format(order.total),
              bold: true),
        ],
      ),
    );
  }
}
