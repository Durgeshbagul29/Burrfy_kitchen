import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:burrfy_kitchen/core/utils/helpers/responsive_helper.dart';
import 'package:burrfy_kitchen/core/widgets/app_shimmer.dart';
import 'package:burrfy_kitchen/features/orders/controllers/orders_controller.dart';
import 'package:burrfy_kitchen/features/tiffin/controllers/tiffin_controller.dart';
import '../widgets/dashboard_header.dart';
import '../widgets/dashboard_metrics_grid.dart';
import '../widgets/kitchen_pulse_banner.dart';
import '../widgets/live_orders_section.dart';
import '../widgets/tiffin_prep_overview.dart';
import '../widgets/tiffin_stats_section.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  Future<void> _refresh() async {
    await Future.wait([
      Get.find<OrdersController>().load(),
      Get.find<TiffinController>().load(),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final ordersCtrl = Get.find<OrdersController>();
    final tiffinCtrl = Get.find<TiffinController>();

    return RefreshIndicator(
      onRefresh: _refresh,
      child: ContentContainer(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const DashboardHeader(),
            const SizedBox(height: 20),
            Obx(() {
              if (ordersCtrl.isLoading.value && tiffinCtrl.isLoading.value) {
                return const Column(
                  children: [
                    AppShimmer(height: 165),
                    SizedBox(height: 16),
                    AppShimmerList(),
                  ],
                );
              }

              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const KitchenPulseBanner(),
                  const SizedBox(height: 20),
                  const DashboardMetricsGrid(),
                  const SizedBox(height: 20),
                  const TiffinStatsSection(),
                  const SizedBox(height: 20),
                  if (ResponsiveHelper.isDesktop(context))
                    const Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 3, child: LiveOrdersSection()),
                        SizedBox(width: 16),
                        Expanded(flex: 2, child: TiffinPrepOverview()),
                      ],
                    )
                  else ...[
                    const LiveOrdersSection(),
                    const SizedBox(height: 16),
                    const TiffinPrepOverview(),
                  ],
                ],
              );
            }),
          ],
        ),
      ),
    );
  }
}
