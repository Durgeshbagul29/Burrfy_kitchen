import 'package:flutter/material.dart';

import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/utils/formatters/date_formatter.dart';
import 'package:burrfy_kitchen/core/widgets/app_card.dart';
import 'package:burrfy_kitchen/core/widgets/app_status_badge.dart';
import '../../../models/subscription_enums.dart';
import '../../../models/subscription_model.dart';
import '../../tiffin/widgets/subscription_action_buttons.dart';

class SubscriptionHeaderCard extends StatelessWidget {
  const SubscriptionHeaderCard({super.key, required this.subscription});

  final SubscriptionModel subscription;

  @override
  Widget build(BuildContext context) {
    final s = subscription;
    final theme = Theme.of(context);
    final hasActions = SubscriptionAction.values.any((a) => a.isAllowedFor(s));

    return AppSection(
      title: s.planName,
      icon: Icons.lunch_dining_rounded,
      trailing: AppStatusBadge(
        label: s.status.label,
        color: s.status.color,
        icon: s.status.icon,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InfoRow(label: 'Subscription ID', value: '#${s.id}', bold: true),
          InfoRow(label: 'Duration', value: s.durationLabel),
          InfoRow(label: 'Start date', value: DateFormatter.date(s.startDate)),
          InfoRow(label: 'End date', value: DateFormatter.date(s.endDate)),
          if (s.createdAt != null)
            InfoRow(
              label: 'Created at',
              value: DateFormatter.dateTime(s.createdAt!),
            ),
          if (s.status == SubscriptionStatus.active)
            InfoRow(label: 'Days remaining', value: '${s.daysLeft}'),
          InfoRow(
            label: 'Paused',
            valueWidget: AppStatusBadge(
              label: s.isPaused ? 'Yes' : 'No',
              color: s.isPaused ? AppColors.warning : AppColors.textSecondary,
            ),
          ),
          InfoRow(
            label: 'Fulfilment',
            valueWidget: AppStatusBadge(
              label: s.fulfilment.label,
              color: AppColors.textSecondary,
              icon: s.fulfilment.icon,
            ),
          ),
          if (hasActions) ...[
            const SizedBox(height: AppSizes.sm + AppSizes.xs),
            Text(
              'Actions',
              style: theme.textTheme.labelLarge
                  ?.copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: AppSizes.sm),
            SubscriptionActionButtons(subscription: s, showAll: true),
          ],
        ],
      ),
    );
  }
}
