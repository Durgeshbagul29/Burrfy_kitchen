import 'package:flutter/material.dart';

import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/widgets/app_card.dart';
import 'package:burrfy_kitchen/core/widgets/app_status_badge.dart';
import '../../../models/tiffin_delivery_model.dart';

class DailyDeliverySection extends StatelessWidget {
  const DailyDeliverySection({
    super.key,
    required this.title,
    required this.icon,
    required this.deliveries,
  });

  final String title;
  final IconData icon;
  final List<TiffinDeliveryModel> deliveries;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final secondary =
        theme.textTheme.bodySmall?.copyWith(color: AppColors.textSecondary);

    return AppSection(
      title: title,
      icon: icon,
      trailing: AppStatusBadge(
        label: '${deliveries.length} ${deliveries.length == 1 ? 'delivery' : 'deliveries'}',
        color: AppColors.primary,
      ),
      child: deliveries.isEmpty
          ? Text('No $title deliveries scheduled.', style: secondary)
          : Column(
              children: [
                for (int i = 0; i < deliveries.length; i++) ...[
                  if (i > 0) const Divider(height: AppSizes.md),
                  _DeliveryRow(item: deliveries[i]),
                ],
              ],
            ),
    );
  }
}

class _DeliveryRow extends StatelessWidget {
  const _DeliveryRow({required this.item});

  final TiffinDeliveryModel item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final secondary =
        theme.textTheme.bodySmall?.copyWith(color: AppColors.textSecondary);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${item.customerName}  ·  #${item.subscriptionId}',
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (item.planName != null && item.planName!.isNotEmpty)
                Text(item.planName!, style: secondary),
              if (item.customerPhone != null && item.customerPhone!.isNotEmpty)
                Text(item.customerPhone!, style: secondary),
              if (item.address != null && item.address!.isNotEmpty)
                Text(item.address!, style: secondary),
            ],
          ),
        ),
        const SizedBox(width: AppSizes.sm),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            AppStatusBadge(
              label: item.status,
              color: item.status.toLowerCase() == 'delivered'
                  ? AppColors.success
                  : AppColors.info,
            ),
            if (item.quantity > 1) ...[
              const SizedBox(height: AppSizes.xs),
              Text(
                '${item.quantity}×',
                style: theme.textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}
