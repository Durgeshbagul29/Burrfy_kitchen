import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/utils/helpers/responsive_helper.dart';
import 'package:burrfy_kitchen/core/widgets/app_button.dart';
import 'package:burrfy_kitchen/core/widgets/app_card.dart';
import 'package:burrfy_kitchen/core/widgets/app_empty_state.dart';
import 'package:burrfy_kitchen/core/widgets/app_loader.dart';
import 'package:burrfy_kitchen/core/widgets/app_timeline.dart';
import '../../controllers/orders_controller.dart';
import 'widgets/order_bill_card.dart';
import 'widgets/order_customer_card.dart';
import 'widgets/order_header_card.dart';
import 'widgets/order_invoice_sheet.dart';
import 'widgets/order_items_card.dart';
import 'widgets/order_payment_card.dart';
import 'widgets/order_payment_reference_dialog.dart';

class OrderDetailsScreen extends StatefulWidget {
  const OrderDetailsScreen({super.key});

  @override
  State<OrderDetailsScreen> createState() => _OrderDetailsScreenState();
}

class _OrderDetailsScreenState extends State<OrderDetailsScreen> {
  late final OrdersController c;
  late final String? id;
  late final bool isScheduledNotification;

  @override
  void initState() {
    super.initState();
    c = Get.find<OrdersController>();
    final args = Get.arguments;
    if (args is Map) {
      id = args['order_id']?.toString();
      isScheduledNotification = args['scheduled'] == true ||
          args['scheduled']?.toString() == '1';
    } else {
      id = args?.toString();
      isScheduledNotification = false;
    }
    if (id != null && id!.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        c.loadOrderDetails(id!);
      });
    }
  }

  Future<void> _openInvoiceSheet(BuildContext context, String orderId) async {
    final invoice = await c.fetchInvoice(orderId);
    if (invoice == null || !context.mounted) return;
    await OrderInvoiceSheet.show(context, invoice);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                'Order #${id ?? ''}',
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (isScheduledNotification) ...[
              const SizedBox(width: AppSizes.xs),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  color: AppColors.warning.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'Scheduled',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: AppColors.warning,
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ),
            ],
          ],
        ),
        actions: [
          if (id != null && id!.isNotEmpty) ...[
            IconButton.filledTonal(
              tooltip: 'View Invoice',
              onPressed: () => _openInvoiceSheet(context, id!),
              icon: const Icon(Icons.receipt_long_rounded),
            ),
            const SizedBox(width: AppSizes.xs),
            Padding(
              padding: const EdgeInsets.only(right: AppSizes.sm),
              child: IconButton.filledTonal(
                tooltip: 'Refresh',
                onPressed: () => c.loadOrderDetails(id!),
                icon: const Icon(Icons.refresh_rounded),
              ),
            ),
          ],
        ],
      ),
      body: SafeArea(
        top: false,
        child: Obx(() {
          final order = c.selectedOrder.value?.id == id
              ? c.selectedOrder.value
              : (id == null ? null : c.byId(id!));
          final isLoading = c.isDetailsLoading.value;
          final error = c.detailsError.value;

          if (order == null && isLoading) {
            return const AppLoader();
          }

          if (order == null) {
            return AppEmptyState(
              icon: error != null
                  ? Icons.error_outline_rounded
                  : Icons.search_off_rounded,
              title: error != null
                  ? 'Could not load order'
                  : 'Order not found',
              message: error,
              action: id != null
                  ? AppButton(
                      label: 'Retry',
                      icon: Icons.refresh_rounded,
                      onPressed: () => c.loadOrderDetails(id!),
                    )
                  : null,
            );
          }

          return RefreshIndicator(
            onRefresh: () =>
                id == null ? Future.value() : c.loadOrderDetails(id!),
            child: ContentContainer(
              maxWidth: AppSizes.desktopBreakpoint,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (isLoading)
                    const Padding(
                      padding: EdgeInsets.only(bottom: AppSizes.sm),
                      child: LinearProgressIndicator(
                        color: AppColors.primary,
                      ),
                    ),
                  OrderHeaderCard(order: order),
                  const SizedBox(height: AppSizes.md),
                  TwoColumnLayout(
                    left: [
                      OrderItemsCard(order: order, isLoading: isLoading),
                      OrderBillCard(order: order),
                    ],
                    right: [
                      OrderCustomerCard(order: order),
                      OrderPaymentCard(
                        order: order,
                        onEditReference: () async {
                          final ref = await OrderPaymentReferenceDialog.show(
                            context,
                            order,
                          );
                          if (ref != null && ref.isNotEmpty) {
                            await c.updatePaymentReference(order.id, ref);
                          }
                        },
                      ),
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
            ),
          );
        }),
      ),
    );
  }
}
