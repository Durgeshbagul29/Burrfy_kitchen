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
import '../controllers/tiffin_controller.dart';
import '../models/subscription_model.dart';
import '../widgets/subscription_action_buttons.dart';

class SubscriptionDetailsScreen extends StatelessWidget {
  const SubscriptionDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final id = Get.arguments as String?;
    final c = Get.find<TiffinController>();
    return Scaffold(
      appBar: AppBar(title: Text('Subscription ${id ?? ''}')),
      body: SafeArea(
        top: false,
        child: Obx(() {
        if (c.isLoading.value) return const AppLoader();
        final s = id == null ? null : c.byId(id);
        if (s == null) {
          return const AppEmptyState(
              icon: Icons.search_off_rounded, title: 'Subscription not found');
        }
        return ContentContainer(
          maxWidth: AppSizes.desktopBreakpoint,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Header(s: s),
              const SizedBox(height: AppSizes.md),
              TwoColumnLayout(
                left: [
                  AppSection(
                    title: 'Customer Information',
                    icon: Icons.person_outline_rounded,
                    child: Column(children: [
                      InfoRow(label: 'Name', value: s.customerName),
                      InfoRow(label: 'Phone', value: s.phone),
                      InfoRow(
                          label: s.fulfilment == FulfilmentType.delivery
                              ? 'Delivery address'
                              : 'Handover',
                          value: s.address),
                    ]),
                  ),
                  AppSection(
                    title: 'Meal Details',
                    icon: Icons.restaurant_menu_rounded,
                    child: Column(children: [
                      InfoRow(
                          label: 'Meals',
                          value: s.meals.map((m) => m.label).join(', ')),
                      InfoRow(label: 'Menu', value: s.mealDetails),
                      InfoRow(
                          label: 'Diet',
                          valueWidget: AppStatusBadge(
                              label: s.diet.label, color: s.diet.color)),
                      InfoRow(label: 'Tiffins per meal', value: '${s.quantity}'),
                      InfoRow(
                          label: 'Preferences',
                          value: s.preferences.isEmpty ? 'None' : s.preferences),
                    ]),
                  ),
                ],
                right: [
                  AppSection(
                    title: 'Payment Information',
                    icon: Icons.payments_outlined,
                    child: Column(children: [
                      InfoRow(label: 'Amount', value: PriceFormatter.format(s.amount), bold: true),
                      InfoRow(label: 'Method', value: s.paymentMethod),
                      InfoRow(
                          label: 'Status',
                          valueWidget: AppStatusBadge(
                              label: s.paymentStatus,
                              color: s.paymentStatus == 'Paid'
                                  ? AppColors.success
                                  : AppColors.warning)),
                    ]),
                  ),
                  AppSection(
                    title: 'Subscription History',
                    icon: Icons.history_rounded,
                    child: AppTimeline(items: [
                      for (final h in s.history) TimelineItem(h.title, h.date),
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

class _Header extends StatelessWidget {
  const _Header({required this.s});
  final SubscriptionModel s;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasActions = SubscriptionAction.values.any((a) => a.isAllowedFor(s));
    return AppSection(
      title: s.planName,
      icon: Icons.lunch_dining_rounded,
      trailing: AppStatusBadge(label: s.status.label, color: s.status.color),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InfoRow(label: 'Subscription ID', value: s.id, bold: true),
          InfoRow(label: 'Duration', value: s.durationLabel),
          InfoRow(label: 'Start date', value: DateFormatter.date(s.startDate)),
          InfoRow(label: 'End date', value: DateFormatter.date(s.endDate)),
          if (s.status == SubscriptionStatus.active)
            InfoRow(label: 'Days remaining', value: '${s.daysLeft}'),
          InfoRow(
              label: 'Fulfilment',
              valueWidget: AppStatusBadge(
                  label: s.fulfilment.label,
                  color: AppColors.textSecondary,
                  icon: s.fulfilment.icon)),
          if (hasActions) ...[
            const SizedBox(height: AppSizes.sm + AppSizes.xs),
            Text('Actions',
                style: theme.textTheme.labelLarge
                    ?.copyWith(color: AppColors.textSecondary)),
            const SizedBox(height: AppSizes.sm),
            SubscriptionActionButtons(subscription: s, showAll: true),
          ],
        ],
      ),
    );
  }
}
