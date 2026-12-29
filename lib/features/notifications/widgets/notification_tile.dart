import 'package:flutter/material.dart';

import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/utils/formatters/date_formatter.dart';
import '../../../core/widgets/app_card.dart';
import '../controllers/notifications_controller.dart';
import '../models/notification_model.dart';

class NotificationTile extends StatelessWidget {
  const NotificationTile({
    super.key,
    required this.notification,
    required this.controller,
  });

  final NotificationModel notification;
  final NotificationsController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final n = notification;
    return AppCard(
      color: n.isRead ? null : AppColors.primary.withValues(alpha: 0.05),
      onTap: () => controller.open(n),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: AppSizes.imgSm - AppSizes.xs,
            height: AppSizes.imgSm - AppSizes.xs,
            decoration: BoxDecoration(
              color: n.type.color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(AppSizes.cardRadiusMd),
            ),
            child: Icon(n.type.icon, color: n.type.color),
          ),
          const SizedBox(width: AppSizes.sm + AppSizes.xs),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(n.title,
                          style: theme.textTheme.bodyLarge?.copyWith(
                              fontWeight:
                                  n.isRead ? FontWeight.w500 : FontWeight.w700)),
                    ),
                    if (!n.isRead)
                      Container(
                        width: AppSizes.sm,
                        height: AppSizes.sm,
                        decoration: const BoxDecoration(
                            color: AppColors.primary, shape: BoxShape.circle),
                      ),
                  ],
                ),
                const SizedBox(height: AppSizes.xs / 2),
                Text(n.description,
                    style: theme.textTheme.bodyMedium
                        ?.copyWith(color: AppColors.textSecondary)),
                if (n.badgeLabel != null) ...[
                  const SizedBox(height: AppSizes.xs),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSizes.sm,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: n.type.color.withValues(alpha: 0.1),
                      borderRadius:
                          BorderRadius.circular(AppSizes.borderRadiusSm),
                    ),
                    child: Text(
                      n.badgeLabel!,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: n.type.color,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: AppSizes.cardRadiusXs),
                Text(
                    '${DateFormatter.relative(n.createdAt)} · ${DateFormatter.dateTime(n.createdAt)}',
                    style: theme.textTheme.bodySmall
                        ?.copyWith(color: AppColors.textSecondary)),
              ],
            ),
          ),
          PopupMenuButton<String>(
            tooltip: 'Options',
            icon: const Icon(Icons.more_vert_rounded,
                color: AppColors.textSecondary),
            onSelected: (v) {
              if (v == 'toggle') controller.setRead(n.id, !n.isRead);
              if (v == 'clear') controller.clear(n.id);
            },
            itemBuilder: (_) => [
              PopupMenuItem(
                  value: 'toggle',
                  child: Text(n.isRead ? 'Mark as unread' : 'Mark as read')),
              const PopupMenuItem(value: 'clear', child: Text('Clear')),
            ],
          ),
        ],
      ),
    );
  }
}
