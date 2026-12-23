import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:burrfy_kitchen/core/routes/app_routes.dart';
import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/widgets/app_card.dart';
import 'package:burrfy_kitchen/features/tiffin/controllers/tiffin_controller.dart';
import 'package:burrfy_kitchen/features/tiffin/models/subscription_enums.dart';
import 'meal_progress_row.dart';

class TiffinPrepOverview extends StatelessWidget {
  const TiffinPrepOverview({super.key});

  @override
  Widget build(BuildContext context) {
    final tiffinCtrl = Get.find<TiffinController>();

    return AppSection(
      title: 'Today\'s Tiffin Prep',
      icon: Icons.soup_kitchen_rounded,
      trailing: TextButton(
        onPressed: () => Get.toNamed(Routes.tiffinPrep),
        child: const Text('Open Checklist'),
      ),
      child: Column(
        children: [
          for (var i = 0; i < MealType.values.length; i++) ...[
            MealProgressRow(
              meal: MealType.values[i],
              controller: tiffinCtrl,
            ),
            if (i < MealType.values.length - 1)
              const SizedBox(height: AppSizes.sm + AppSizes.xs),
          ],
        ],
      ),
    );
  }
}
