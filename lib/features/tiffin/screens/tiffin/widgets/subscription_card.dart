import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:burrfy_kitchen/core/routes/app_routes.dart';
import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/utils/formatters/date_formatter.dart';
import 'package:burrfy_kitchen/core/utils/formatters/price_formatter.dart';
import 'package:burrfy_kitchen/core/widgets/app_card.dart';
import 'package:burrfy_kitchen/core/widgets/app_status_badge.dart';
import '../../../models/subscription_enums.dart';
import '../../../models/subscription_model.dart';
import 'subscription_action_buttons.dart';

class SubscriptionCard extends StatelessWidget {
  const SubscriptionCard({super.key, required this.subscription});

  final SubscriptionModel subscription;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final s = subscription;
    final secondary =
        theme.textTheme.bodySmall?.copyWith(color: AppColors.textSecondary);
    final statusColor = s.status.color;
    final boxBg = isDark
        ? Colors.white.withValues(alpha: 0.04)
        : AppColors.background.withValues(alpha: 0.85);
    final initials = _initials(s.customerName);

    return AppCard(
      onTap: () => Get.toNamed(Routes.subscriptionDetails, arguments: s.id),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '#${s.id}',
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
                label: s.status.label,
                color: statusColor,
                icon: s.status.icon,
              ),
            ],
          ),
          if (s.createdAt != null) ...[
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
                    DateFormatter.dateTime(s.createdAt!),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: secondary,
                  ),
                ),
              ],
            ),
          ],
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
                      s.customerName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (s.phone.isNotEmpty) ...[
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
                              s.phone,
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
            padding: const EdgeInsets.all(AppSizes.cardRadiusSm),
            decoration: BoxDecoration(
              color: boxBg,
              borderRadius: BorderRadius.circular(AppSizes.cardRadiusSm),
              border: Border.all(
                color: theme.dividerColor.withValues(alpha: 0.5),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s.planName,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppSizes.xs + 2),
                Row(
                  children: [
                    const Icon(
                      Icons.event_rounded,
                      size: AppSizes.iconSm,
                      color: AppColors.textSecondary,
                    ),
                    const SizedBox(width: AppSizes.xs + 2),
                    Expanded(
                      child: Text(
                        '${DateFormatter.shortDate(s.startDate)} – ${DateFormatter.date(s.endDate)} · ${s.durationLabel}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: secondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSizes.sm),
                Wrap(
                  spacing: AppSizes.cardRadiusXs,
                  runSpacing: AppSizes.cardRadiusXs,
                  children: [
                    for (final m in s.meals)
                      AppStatusBadge(
                        label: m.label,
                        color: AppColors.info,
                        icon: m.icon,
                      ),
                    AppStatusBadge(
                      label: s.durationLabel,
                      color: AppColors.textSecondary,
                      icon: Icons.timelapse_rounded,
                    ),
                    if (s.isPaused && s.status != SubscriptionStatus.paused)
                      const AppStatusBadge(
                        label: 'Paused',
                        color: AppColors.warning,
                        icon: Icons.pause_circle_outline_rounded,
                      ),
                  ],
                ),
              ],
            ),
          ),
          if (s.preferences.trim().isNotEmpty) ...[
            const SizedBox(height: AppSizes.sm),
            Text(
              'Preference: ${s.preferences}',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: secondary,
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
                    s.formattedPaymentMethod,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    PriceFormatter.format(s.amount),
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              const Spacer(),
              AppStatusBadge(
                label: s.formattedPaymentStatus,
                color: s.isPaid ? AppColors.success : AppColors.warning,
              ),
            ],
          ),
          if (const [
            SubscriptionStatus.active,
            SubscriptionStatus.paused,
            SubscriptionStatus.expired,
          ].contains(s.status)) ...[
            const SizedBox(height: AppSizes.sm + AppSizes.xs),
            SubscriptionActionButtons(subscription: s),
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
