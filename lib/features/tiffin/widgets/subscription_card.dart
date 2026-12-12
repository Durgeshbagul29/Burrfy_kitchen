import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import '../../../core/routes/app_routes.dart';
import 'package:burrfy_kitchen/core/utils/formatters/date_formatter.dart';
import 'package:burrfy_kitchen/core/utils/formatters/price_formatter.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_status_badge.dart';
import '../models/subscription_model.dart';
import 'subscription_action_buttons.dart';

class SubscriptionCard extends StatelessWidget {
  const SubscriptionCard({super.key, required this.subscription});

  final SubscriptionModel subscription;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = subscription;
    final secondary =
        theme.textTheme.bodySmall?.copyWith(color: AppColors.textSecondary);
    return AppCard(
      onTap: () => Get.toNamed(Routes.subscriptionDetails, arguments: s.id),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(s.id,
                    style: theme.textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700)),
              ),
              AppStatusBadge(label: s.status.label, color: s.status.color),
            ],
          ),
          const SizedBox(height: AppSizes.cardRadiusSm),
          Text(s.customerName,
              style: theme.textTheme.bodyLarge
                  ?.copyWith(fontWeight: FontWeight.w600)),
          Text(s.phone, style: secondary),
          const SizedBox(height: AppSizes.cardRadiusSm),
          Text(s.planName,
              style: theme.textTheme.bodyMedium
                  ?.copyWith(color: AppColors.primary, fontWeight: FontWeight.w600)),
          const SizedBox(height: AppSizes.xs),
          Row(children: [
            const Icon(Icons.event_rounded,
                size: AppSizes.iconSm, color: AppColors.textSecondary),
            const SizedBox(width: AppSizes.cardRadiusXs),
            Expanded(
              child: Text(
                  '${DateFormatter.shortDate(s.startDate)} – ${DateFormatter.date(s.endDate)} · ${s.durationLabel}',
                  style: secondary),
            ),
          ]),
          const SizedBox(height: AppSizes.cardRadiusSm),
          Wrap(
            spacing: AppSizes.cardRadiusXs,
            runSpacing: AppSizes.cardRadiusXs,
            children: [
              for (final m in s.meals)
                AppStatusBadge(label: m.label, color: AppColors.info, icon: m.icon),
              AppStatusBadge(label: s.diet.label, color: s.diet.color),
              AppStatusBadge(
                  label: s.fulfilment.label,
                  color: AppColors.textSecondary,
                  icon: s.fulfilment.icon),
            ],
          ),
          if (s.preferences.trim().isNotEmpty) ...[
            const SizedBox(height: AppSizes.sm),
            Text('Preference: ${s.preferences}',
                maxLines: 2, overflow: TextOverflow.ellipsis, style: secondary),
          ],
          const Padding(
              padding: EdgeInsets.symmetric(vertical: AppSizes.cardRadiusSm),
              child: Divider(height: 1)),
          Row(
            children: [
              Text(PriceFormatter.format(s.amount),
                  style: theme.textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w800)),
              const Spacer(),
              Text(s.paymentStatus,
                  style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: s.paymentStatus == 'Paid'
                          ? AppColors.success
                          : AppColors.warning)),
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
}
