import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/utils/helpers/responsive_helper.dart';
import 'package:burrfy_kitchen/core/widgets/app_button.dart';
import 'package:burrfy_kitchen/core/widgets/app_empty_state.dart';
import 'package:burrfy_kitchen/core/widgets/app_loader.dart';
import 'package:burrfy_kitchen/features/orders/controllers/orders_controller.dart';
import 'package:burrfy_kitchen/features/tiffin/controllers/tiffin_controller.dart';
import '../controllers/dashboard_controller.dart';
import 'widgets/dashboard_header/dashboard_header.dart';
import 'widgets/dashboard_metrics_grid/dashboard_metrics_grid.dart';
import 'widgets/earnings_chart_section/earnings_chart_section.dart';
import 'widgets/live_orders_section/live_orders_section.dart';
import 'widgets/phase5_money_section/phase5_money_section.dart';
import 'widgets/tiffin_prep_overview/tiffin_prep_overview.dart';
import 'widgets/tiffin_stats_section/tiffin_stats_section.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  Future<void> _refresh() async {
    await Future.wait([
      Get.find<DashboardController>().loadDashboard(),
      Get.find<OrdersController>().load(),
      Get.find<TiffinController>().load(),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final dashboardCtrl = Get.find<DashboardController>();
    final ordersCtrl = Get.find<OrdersController>();
    final tiffinCtrl = Get.find<TiffinController>();

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final topStatusBg =
        isDark ? const Color(0xFF32241C) : const Color(0xFFF1CFC0);
    final topInset = MediaQuery.paddingOf(context).top;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        top: false,
        child: Column(
          children: [
          if (topInset > 0)
            Container(
              height: topInset,
              width: double.infinity,
              color: topStatusBg,
            ),
          Expanded(
            child: Obx(() {
        final isAllLoading = dashboardCtrl.isLoading.value ||
            ordersCtrl.isLoading.value ||
            tiffinCtrl.isLoading.value;

        if (isAllLoading) {
          return const SizedBox.expand(
            child: Center(child: AppLoader()),
          );
        }

        final dashErr = dashboardCtrl.errorMessage.value;
        final ordersErr = ordersCtrl.errorMessage.value;
        final tiffinErr = tiffinCtrl.errorMessage.value;
        if (dashErr != null &&
            ordersErr != null &&
            tiffinErr != null &&
            ordersCtrl.orders.isEmpty &&
            tiffinCtrl.subscriptions.isEmpty) {
          return SizedBox.expand(
            child: AppEmptyState(
              icon: Icons.error_outline_rounded,
              title: 'Could not load kitchen data',
              message: dashErr,
              action: AppButton(
                label: 'Retry',
                icon: Icons.refresh_rounded,
                onPressed: _refresh,
              ),
            ),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppSizes.maxContentWidth,
                ),
                child: const DashboardHeader(),
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: _refresh,
                child: ContentContainer(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const DashboardMetricsGrid(),
                      const SizedBox(height: AppSizes.md + AppSizes.xs),
                      const EarningsChartSection(),
                      const SizedBox(height: AppSizes.md + AppSizes.xs),
                      const Phase5MoneySection(),
                      const SizedBox(height: AppSizes.md + AppSizes.xs),
                      const TiffinStatsSection(),
                      const SizedBox(height: AppSizes.md + AppSizes.xs),
                      if (ResponsiveHelper.isDesktop(context))
                        const Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(flex: 3, child: LiveOrdersSection()),
                            SizedBox(width: AppSizes.md),
                            Expanded(flex: 2, child: TiffinPrepOverview()),
                          ],
                        )
                      else ...[
                        const LiveOrdersSection(),
                        const SizedBox(height: AppSizes.md),
                        const TiffinPrepOverview(),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      }),
          ),
        ],
      ),
    ),
    );
  }
}
