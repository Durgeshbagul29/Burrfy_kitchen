import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/widgets/app_button.dart';
import '../../../controllers/tiffin_controller.dart';
import '../../../models/subscription_enums.dart';
import '../../../models/subscription_model.dart';

class SubscriptionActionButtons extends StatelessWidget {
  const SubscriptionActionButtons({
    super.key,
    required this.subscription,
    this.showAll = false,
  });

  final SubscriptionModel subscription;

  /// Details screen shows every allowed action (incl. cancel); cards show the primary ones.
  final bool showAll;

  @override
  Widget build(BuildContext context) {
    final c = Get.find<TiffinController>();
    final actions = [
      SubscriptionAction.pause,
      SubscriptionAction.resume,
      SubscriptionAction.renew,
      if (showAll) SubscriptionAction.cancel,
    ].where((a) => a.isAllowedFor(subscription)).toList();
    if (actions.isEmpty) return const SizedBox.shrink();

    AppButtonType typeOf(SubscriptionAction a) => switch (a) {
          SubscriptionAction.resume => AppButtonType.success,
          SubscriptionAction.cancel => AppButtonType.dangerOutlined,
          SubscriptionAction.pause => AppButtonType.outlined,
          SubscriptionAction.renew => AppButtonType.primary,
        };

    return Wrap(
      spacing: AppSizes.cardRadiusSm,
      runSpacing: AppSizes.cardRadiusSm,
      children: [
        for (final a in actions)
          AppButton(
            label: a.label,
            icon: a.icon,
            type: typeOf(a),
            compact: !showAll,
            onPressed: () => c.requestAction(subscription.id, a),
          ),
      ],
    );
  }
}
