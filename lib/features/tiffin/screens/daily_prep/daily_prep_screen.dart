import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/utils/formatters/date_formatter.dart';
import 'package:burrfy_kitchen/core/utils/helpers/responsive_helper.dart';
import 'package:burrfy_kitchen/core/widgets/app_button.dart';
import 'package:burrfy_kitchen/core/widgets/app_empty_state.dart';
import 'package:burrfy_kitchen/core/widgets/app_loader.dart';
import '../../controllers/tiffin_controller.dart';
import 'widgets/daily_delivery_section.dart';

class DailyPrepScreen extends StatefulWidget {
  const DailyPrepScreen({super.key});

  @override
  State<DailyPrepScreen> createState() => _DailyPrepScreenState();
}

class _DailyPrepScreenState extends State<DailyPrepScreen> {
  late final TiffinController controller;

  @override
  void initState() {
    super.initState();
    controller = Get.find<TiffinController>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.loadDailyDeliveries();
    });
  }

  Future<void> _pickDate() async {
    final current = controller.deliveryDate.value;
    final picked = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateTime(current.year - 1),
      lastDate: DateTime(current.year + 1),
    );
    if (picked != null) {
      await controller.loadDailyDeliveries(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daily Deliveries'),
        actions: [
          IconButton.filledTonal(
            tooltip: 'Select date',
            onPressed: _pickDate,
            icon: const Icon(Icons.calendar_today_rounded),
          ),
          const SizedBox(width: AppSizes.xs),
          Padding(
            padding: const EdgeInsets.only(right: AppSizes.sm),
            child: IconButton.filledTonal(
              tooltip: 'Refresh',
              onPressed: () => controller.loadDailyDeliveries(),
              icon: const Icon(Icons.refresh_rounded),
            ),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Obx(() {
          if (controller.isDeliveriesLoading.value) return const AppLoader();
          final error = controller.deliveriesError.value;
          final sheet = controller.dailyDeliveries.value;

          if (error != null && sheet == null) {
            return AppEmptyState(
              icon: Icons.error_outline_rounded,
              title: 'Could not load deliveries',
              message: error,
              action: AppButton(
                label: 'Retry',
                icon: Icons.refresh_rounded,
                onPressed: () => controller.loadDailyDeliveries(),
              ),
            );
          }

          final date = controller.deliveryDate.value;
          final lunch = sheet?.lunch ?? const [];
          final dinner = sheet?.dinner ?? const [];

          return RefreshIndicator(
            onRefresh: () => controller.loadDailyDeliveries(),
            child: ContentContainer(
              maxWidth: AppSizes.imgXXl * 5,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              DateFormatter.weekdayDate(date),
                              style: theme.textTheme.titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: AppSizes.xs),
                            Text(
                              'Excludes paused ranges and cancelled meals.',
                              style: theme.textTheme.bodyMedium
                                  ?.copyWith(color: AppColors.textSecondary),
                            ),
                          ],
                        ),
                      ),
                      AppButton(
                        label: 'Change Date',
                        icon: Icons.event_rounded,
                        type: AppButtonType.outlined,
                        compact: true,
                        onPressed: _pickDate,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSizes.md),
                  if (lunch.isEmpty && dinner.isEmpty)
                    const AppEmptyState(
                      icon: Icons.soup_kitchen_outlined,
                      title: 'No deliveries for this date',
                      message: 'Try selecting a different date.',
                    )
                  else ...[
                    DailyDeliverySection(
                      title: 'Lunch',
                      icon: Icons.lunch_dining_rounded,
                      deliveries: lunch,
                    ),
                    const SizedBox(height: AppSizes.md),
                    DailyDeliverySection(
                      title: 'Dinner',
                      icon: Icons.dinner_dining_rounded,
                      deliveries: dinner,
                    ),
                  ],
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}
