import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/widgets/app_button.dart';
import '../controllers/tiffin_controller.dart';
import '../models/subscription_model.dart';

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
      SubscriptionAction.reject,
      SubscriptionAction.approve,
      SubscriptionAction.pause,
      SubscriptionAction.resume,
      SubscriptionAction.renew,
      if (showAll) SubscriptionAction.cancel,
    ].where((a) => a.isAllowedFor(subscription)).toList();
    if (actions.isEmpty) return const SizedBox.shrink();

    AppButtonType typeOf(SubscriptionAction a) => switch (a) {
          SubscriptionAction.approve || SubscriptionAction.resume => AppButtonType.success,
          SubscriptionAction.reject || SubscriptionAction.cancel => AppButtonType.dangerOutlined,
          SubscriptionAction.pause => AppButtonType.outlined,
          SubscriptionAction.renew => AppButtonType.primary,
        };

    return Wrap(
      spacing: 10,
      runSpacing: 10,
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
