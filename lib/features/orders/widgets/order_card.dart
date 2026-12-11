import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import '../../../core/routes/app_routes.dart';
import 'package:burrfy_kitchen/core/utils/formatters/date_formatter.dart';
import 'package:burrfy_kitchen/core/utils/formatters/price_formatter.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_status_badge.dart';
import '../models/order_model.dart';
import 'order_action_buttons.dart';

class OrderCard extends StatelessWidget {
  const OrderCard({super.key, required this.order});

  final OrderModel order;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final secondary =
        theme.textTheme.bodySmall?.copyWith(color: AppColors.textSecondary);
    return AppCard(
      onTap: () => Get.toNamed(Routes.orderDetails, arguments: order.id),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text('#${order.id}',
                    style: theme.textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700)),
              ),
              AppStatusBadge(
                  label: order.status.label,
                  color: order.status.color,
                  icon: order.status.icon),
            ],
          ),
          const SizedBox(height: 2),
          Text(DateFormatter.dateTime(order.placedAt), style: secondary),
          const SizedBox(height: 12),
          Row(children: [
            const Icon(Icons.person_outline_rounded,
                size: 18, color: AppColors.textSecondary),
            const SizedBox(width: 6),
            Expanded(
              child: Text(order.customerName,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium
                      ?.copyWith(fontWeight: FontWeight.w600)),
            ),
          ]),
          const SizedBox(height: 4),
          Row(children: [
            const Icon(Icons.phone_outlined,
                size: 18, color: AppColors.textSecondary),
            const SizedBox(width: 6),
            Text(order.customerPhone, style: theme.textTheme.bodyMedium),
          ]),
          const Padding(padding: EdgeInsets.symmetric(vertical: 10), child: Divider(height: 1)),
          for (final i in order.items.take(3))
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                children: [
                  Text('${i.quantity} ×',
                      style: theme.textTheme.bodyMedium?.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w700)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(i.name,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium),
                  ),
                  Text(PriceFormatter.format(i.total),
                      style: theme.textTheme.bodyMedium),
                ],
              ),
            ),
          if (order.items.length > 3)
            Text('+${order.items.length - 3} more items', style: secondary),
          if (order.hasInstructions) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.warning.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.sticky_note_2_outlined,
                      size: 16, color: AppColors.warning),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(order.instructions!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall
                            ?.copyWith(fontStyle: FontStyle.italic)),
                  ),
                ],
              ),
            ),
          ],
          const Padding(padding: EdgeInsets.symmetric(vertical: 10), child: Divider(height: 1)),
          Row(
            children: [
              Text(PriceFormatter.format(order.total),
                  style: theme.textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w800)),
              const SizedBox(width: 10),
              Expanded(
                child: Wrap(
                  alignment: WrapAlignment.end,
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    AppStatusBadge(
                        label: order.paymentStatus.label,
                        color: order.paymentStatus.color),
                    AppStatusBadge(
                        label: order.type.label,
                        color: AppColors.textSecondary,
                        icon: order.type.icon),
                  ],
                ),
              ),
            ],
          ),
          if (order.status.hasNextAction) ...[
            const SizedBox(height: 14),
            OrderActionButtons(order: order),
          ],
        ],
      ),
    );
  }
}
