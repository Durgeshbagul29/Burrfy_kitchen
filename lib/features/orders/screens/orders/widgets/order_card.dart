import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:burrfy_kitchen/core/routes/app_routes.dart';
import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/utils/formatters/date_formatter.dart';
import 'package:burrfy_kitchen/core/utils/formatters/price_formatter.dart';
import 'package:burrfy_kitchen/core/widgets/app_card.dart';
import 'package:burrfy_kitchen/core/widgets/app_status_badge.dart';
import 'package:burrfy_kitchen/features/orders/models/order_enums.dart';
import 'package:burrfy_kitchen/features/orders/models/order_model.dart';
import 'order_action_buttons.dart';

class OrderCard extends StatelessWidget {
  const OrderCard({super.key, required this.order});

  final OrderModel order;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final secondary =
        theme.textTheme.bodySmall?.copyWith(color: AppColors.textSecondary);
    final statusColor = order.status.color;
    final itemsBg = isDark
        ? Colors.white.withValues(alpha: 0.04)
        : AppColors.background.withValues(alpha: 0.85);
    final initials = _initials(order.customerName);

    return AppCard(
      onTap: () => Get.toNamed(Routes.orderDetails, arguments: order.id),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Text(
                  '#${order.id}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.2,
                  ),
                ),
              ),
              const SizedBox(width: AppSizes.sm),
              AppStatusBadge(
                label: order.status.label,
                color: statusColor,
                icon: order.status.icon,
              ),
            ],
          ),
                  const SizedBox(height: AppSizes.xs + 2),
                  Row(
                    children: [
                      const Icon(
                        Icons.schedule_rounded,
                        size: AppSizes.iconXs + 2,
                        color: AppColors.textSecondary,
                      ),
                      const SizedBox(width: AppSizes.xs),
                      Expanded(
                        child: Text(
                          DateFormatter.dateTime(order.placedAt),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: secondary,
                        ),
                      ),
                      const SizedBox(width: AppSizes.xs),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSizes.sm,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: theme.dividerColor.withValues(alpha: 0.35),
                          borderRadius:
                              BorderRadius.circular(AppSizes.borderRadiusLg),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              order.type.icon,
                              size: AppSizes.iconXs,
                              color: AppColors.textSecondary,
                            ),
                            const SizedBox(width: AppSizes.xs),
                            Text(
                              order.type.label,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: isDark
                                    ? AppColors.darkText
                                    : AppColors.textPrimary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSizes.cardRadiusMd),
                  Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: statusColor.withValues(alpha: 0.12),
                          shape: BoxShape.circle,
                        ),
                        child: initials.isNotEmpty
                            ? Text(
                                initials,
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: statusColor,
                                  fontWeight: FontWeight.w800,
                                ),
                              )
                            : Icon(
                                Icons.person_outline_rounded,
                                size: AppSizes.iconSm + 2,
                                color: statusColor,
                              ),
                      ),
                      const SizedBox(width: AppSizes.sm + 2),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              order.customerName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            if (order.customerPhone.isNotEmpty) ...[
                              const SizedBox(height: 1),
                              Row(
                                children: [
                                  const Icon(
                                    Icons.phone_outlined,
                                    size: AppSizes.iconXs,
                                    color: AppColors.textSecondary,
                                  ),
                                  const SizedBox(width: AppSizes.xs),
                                  Flexible(
                                    child: Text(
                                      order.customerPhone,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: secondary,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSizes.cardRadiusMd),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSizes.cardRadiusSm,
                      vertical: AppSizes.sm,
                    ),
                    decoration: BoxDecoration(
                      color: itemsBg,
                      borderRadius:
                          BorderRadius.circular(AppSizes.cardRadiusSm),
                      border: Border.all(
                        color: theme.dividerColor.withValues(alpha: 0.5),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (order.items.isEmpty)
                          Row(
                            children: [
                              Container(
                                width: 32,
                                height: 32,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: AppColors.primary
                                      .withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(
                                    AppSizes.cardRadiusXs + 2,
                                  ),
                                ),
                                child: const Icon(
                                  Icons.restaurant_menu_rounded,
                                  size: AppSizes.iconSm,
                                  color: AppColors.primary,
                                ),
                              ),
                              const SizedBox(width: AppSizes.sm + 2),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      order.detailsCount > 0
                                          ? '${order.detailsCount} item${order.detailsCount == 1 ? '' : 's'} in this order'
                                          : 'Order details available',
                                      style:
                                          theme.textTheme.bodySmall?.copyWith(
                                        color: isDark
                                            ? AppColors.darkText
                                            : AppColors.textPrimary,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    Text(
                                      'Tap to view items & breakdown',
                                      style:
                                          theme.textTheme.labelSmall?.copyWith(
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (order.isScheduled)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppSizes.sm,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color:
                                        AppColors.info.withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(
                                      AppSizes.borderRadiusLg,
                                    ),
                                  ),
                                  child: Text(
                                    'Scheduled',
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: AppColors.info,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                )
                              else
                                const Icon(
                                  Icons.chevron_right_rounded,
                                  size: AppSizes.iconSm + 4,
                                  color: AppColors.textSecondary,
                                ),
                            ],
                          )
                        else ...[
                          for (final item in order.items.take(3))
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 3),
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.primary
                                          .withValues(alpha: 0.12),
                                      borderRadius: BorderRadius.circular(
                                        AppSizes.cardRadiusXs,
                                      ),
                                    ),
                                    child: Text(
                                      '${item.quantity}Ã—',
                                      style:
                                          theme.textTheme.labelSmall?.copyWith(
                                        color: AppColors.primary,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: AppSizes.sm),
                                  Expanded(
                                    child: Text(
                                      item.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style:
                                          theme.textTheme.bodySmall?.copyWith(
                                        color: isDark
                                            ? AppColors.darkText
                                            : AppColors.textPrimary,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: AppSizes.sm),
                                  Text(
                                    PriceFormatter.format(item.total),
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          if (order.items.length > 3)
                            Padding(
                              padding: const EdgeInsets.only(top: AppSizes.xs),
                              child: Text(
                                '+${order.items.length - 3} more item${order.items.length - 3 == 1 ? '' : 's'}',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                        ],
                      ],
                    ),
                  ),
                  if (order.hasInstructions) ...[
                    const SizedBox(height: AppSizes.cardRadiusSm),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSizes.cardRadiusSm,
                        vertical: AppSizes.sm,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.warning.withValues(alpha: 0.12),
                        borderRadius:
                            BorderRadius.circular(AppSizes.cardRadiusSm),
                        border: Border(
                          left: BorderSide(
                            color: AppColors.warning,
                            width: 3,
                          ),
                        ),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.sticky_note_2_outlined,
                            size: AppSizes.iconSm,
                            color: AppColors.warning,
                          ),
                          const SizedBox(width: AppSizes.sm),
                          Expanded(
                            child: Text(
                              order.instructions!,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall?.copyWith(
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: AppSizes.cardRadiusMd),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${order.formattedPaymentMethod} Â· ${order.itemCount} item${order.itemCount == 1 ? '' : 's'}',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 1),
                          Text(
                            PriceFormatter.format(order.total),
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      AppStatusBadge(
                        label: order.paymentStatus.label,
                        color: order.paymentStatus.color,
                      ),
                    ],
                  ),
                  if (order.status.hasNextAction) ...[
                    const SizedBox(height: AppSizes.cardRadiusMd),
                    OrderActionButtons(order: order),
                  ],
        ],
      ),
    );
  }

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
    if (parts.isEmpty) return '';
    return parts.take(2).map((p) => p[0].toUpperCase()).join();
  }
}
