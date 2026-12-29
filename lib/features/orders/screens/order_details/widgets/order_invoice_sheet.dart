import 'package:flutter/material.dart';

import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import 'package:burrfy_kitchen/core/utils/constants/images.dart';
import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/utils/formatters/price_formatter.dart';
import 'package:burrfy_kitchen/core/widgets/app_card.dart';
import 'package:burrfy_kitchen/features/orders/models/order_invoice_model.dart';

class OrderInvoiceSheet extends StatelessWidget {
  const OrderInvoiceSheet({super.key, required this.invoice});

  final OrderInvoiceModel invoice;

  static Future<void> show(BuildContext context, OrderInvoiceModel invoice) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => OrderInvoiceSheet(invoice: invoice),
    );
  }

  String _money(dynamic v) {
    final n =
        v is num ? v.toDouble() : double.tryParse(v?.toString() ?? '') ?? 0;
    return PriceFormatter.format(n);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final rest = invoice.restaurant;
    final cust = invoice.customer;
    final summary = invoice.summary;
    final payment = invoice.payment;

    return SafeArea(
      child: DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.72,
        minChildSize: 0.45,
        maxChildSize: 0.92,
        builder: (_, scrollCtrl) => SingleChildScrollView(
          controller: scrollCtrl,
          padding: const EdgeInsets.fromLTRB(
            AppSizes.lg,
            0,
            AppSizes.lg,
            AppSizes.lg,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Stack(
                alignment: Alignment.center,
                children: [
                  Image.asset(
                    AppImages.appLogo,
                    height: 48,
                    fit: BoxFit.contain,
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: IconButton(
                      tooltip: 'Close',
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ),
                ],
              ),
              const Divider(height: AppSizes.lg),
              if ((rest['name'] ?? '').toString().isNotEmpty)
                InfoRow(
                  label: 'Kitchen',
                  value: rest['name'].toString(),
                  bold: true,
                ),
              if ((rest['address'] ?? '').toString().isNotEmpty)
                InfoRow(
                  label: 'Address',
                  value: rest['address'].toString(),
                ),
              if ((rest['phone'] ?? '').toString().isNotEmpty)
                InfoRow(
                  label: 'Phone',
                  value: rest['phone'].toString(),
                ),
              const Divider(height: AppSizes.lg),
              InfoRow(
                label: 'Invoice / Order',
                value: '#${invoice.orderId}',
                bold: true,
              ),
              if (invoice.createdAt != null)
                InfoRow(label: 'Date', value: invoice.createdAt),
              if ((cust['name'] ?? '').toString().isNotEmpty)
                InfoRow(label: 'Customer', value: cust['name'].toString()),
              if ((cust['phone'] ?? '').toString().isNotEmpty)
                InfoRow(label: 'Phone', value: cust['phone'].toString()),
              const Divider(height: AppSizes.lg),
              Text(
                'Items',
                style: theme.textTheme.titleSmall
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: AppSizes.sm),
              for (final item in invoice.items)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSizes.xs),
                  child: Row(
                    children: [
                      Text(
                        '${item['quantity'] ?? 1} X ',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Expanded(
                        child: Text(
                          (item['name'] ?? 'Item').toString(),
                          style: theme.textTheme.bodyMedium,
                        ),
                      ),
                      Text(
                        _money(item['line_total'] ?? item['unit_price']),
                        style: theme.textTheme.bodyMedium
                            ?.copyWith(fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
              const Divider(height: AppSizes.lg),
              InfoRow(label: 'Subtotal', value: _money(summary['subtotal'])),
              if ((summary['coupon_discount_amount'] ?? 0) != 0)
                InfoRow(
                  label: 'Coupon discount',
                  value: '-${_money(summary['coupon_discount_amount'])}',
                ),
              if ((summary['restaurant_discount_amount'] ?? 0) != 0)
                InfoRow(
                  label: 'Kitchen discount',
                  value: '-${_money(summary['restaurant_discount_amount'])}',
                ),
              InfoRow(label: 'Tax', value: _money(summary['total_tax_amount'])),
              InfoRow(
                label: 'Delivery',
                value: _money(summary['delivery_charge']),
              ),
              const Divider(height: AppSizes.md),
              InfoRow(
                label: 'Total',
                value: _money(summary['total']),
                bold: true,
              ),
              if (payment.isNotEmpty) ...[
                const SizedBox(height: AppSizes.sm),
                InfoRow(
                  label: 'Payment',
                  value:
                      '${payment['payment_method'] ?? '-'} (${payment['payment_status'] ?? '-'})',
                ),
                if (payment['transaction_reference'] != null)
                  InfoRow(
                    label: 'Reference',
                    value: payment['transaction_reference'].toString(),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
