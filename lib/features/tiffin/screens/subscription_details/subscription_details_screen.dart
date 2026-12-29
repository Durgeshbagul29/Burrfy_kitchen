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
import '../../controllers/tiffin_controller.dart';
import 'widgets/subscription_cancelled_meals_card.dart';
import 'widgets/subscription_customer_card.dart';
import 'widgets/subscription_header_card.dart';
import 'widgets/subscription_meal_card.dart';
import 'widgets/subscription_pause_history_card.dart';
import 'widgets/subscription_payment_card.dart';

class SubscriptionDetailsScreen extends StatefulWidget {
  const SubscriptionDetailsScreen({super.key});

  @override
  State<SubscriptionDetailsScreen> createState() =>
      _SubscriptionDetailsScreenState();
}

class _SubscriptionDetailsScreenState extends State<SubscriptionDetailsScreen> {
  late final TiffinController c;
  late final String? id;

  @override
  void initState() {
    super.initState();
    c = Get.find<TiffinController>();
    final args = Get.arguments;
    if (args is Map) {
      id = (args['subscription_id'] ?? args['id'])?.toString();
    } else {
      id = args?.toString();
    }
    if (id != null && id!.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        c.loadSubscriptionDetails(id!);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Subscription #${id ?? ''}'),
        actions: [
          if (id != null && id!.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(right: AppSizes.sm),
              child: IconButton.filledTonal(
                tooltip: 'Refresh',
                onPressed: () => c.loadSubscriptionDetails(id!),
                icon: const Icon(Icons.refresh_rounded),
              ),
            ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Obx(() {
          final s = c.selectedSubscription.value?.id == id
              ? c.selectedSubscription.value
              : (id == null ? null : c.byId(id!));
          final isLoading = c.isDetailsLoading.value;
          final error = c.detailsError.value;

          if (s == null && isLoading) {
            return const AppLoader();
          }

          if (s == null) {
            return AppEmptyState(
              icon: error != null
                  ? Icons.error_outline_rounded
                  : Icons.search_off_rounded,
              title: error != null
                  ? 'Could not load subscription'
                  : 'Subscription not found',
              message: error,
              action: id != null
                  ? AppButton(
                      label: 'Retry',
                      icon: Icons.refresh_rounded,
                      onPressed: () => c.loadSubscriptionDetails(id!),
                    )
                  : null,
            );
          }

          return RefreshIndicator(
            onRefresh: () => id == null
                ? Future.value()
                : c.loadSubscriptionDetails(id!),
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
                  SubscriptionHeaderCard(subscription: s),
                  const SizedBox(height: AppSizes.md),
                  TwoColumnLayout(
                    left: [
                      SubscriptionCustomerCard(subscription: s),
                      SubscriptionMealCard(subscription: s),
                    ],
                    right: [
                      SubscriptionPaymentCard(subscription: s),
                      if (s.pauseHistory.isNotEmpty)
                        SubscriptionPauseHistoryCard(
                          pauseHistory: s.pauseHistory,
                        ),
                      if (s.cancelledMeals.isNotEmpty)
                        SubscriptionCancelledMealsCard(
                          cancelledMeals: s.cancelledMeals,
                        ),
                      AppSection(
                        title: 'Subscription Timeline',
                        icon: Icons.history_rounded,
                        child: AppTimeline(
                          items: [
                            for (final h in s.history)
                              TimelineItem(h.title, h.date),
                          ],
                        ),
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
