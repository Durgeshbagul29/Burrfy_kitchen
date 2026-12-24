import 'package:flutter/material.dart';

import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/widgets/app_card.dart';
import '../../../models/kitchen_restaurant_info.dart';

class KitchenInfoServicesCard extends StatelessWidget {
  const KitchenInfoServicesCard({super.key, required this.restaurant});

  final KitchenRestaurantInfo restaurant;

  @override
  Widget build(BuildContext context) {
    final capabilities = <_CapabilityItem>[
      _CapabilityItem(
        'Home Delivery',
        restaurant.delivery,
        Icons.delivery_dining_rounded,
      ),
      _CapabilityItem(
        'Takeaway',
        restaurant.takeAway,
        Icons.takeout_dining_outlined,
      ),
      _CapabilityItem(
        'Schedule Order',
        restaurant.scheduleOrder,
        Icons.event_available_outlined,
      ),
      _CapabilityItem(
        'Tiffin Service',
        restaurant.tiffinService,
        Icons.lunch_dining_outlined,
      ),
      _CapabilityItem(
        'Free Delivery',
        restaurant.freeDelivery,
        Icons.local_shipping_outlined,
      ),
      _CapabilityItem(
        'Self Delivery',
        restaurant.selfDeliverySystem,
        Icons.two_wheeler_rounded,
      ),
      _CapabilityItem(
        'POS System',
        restaurant.posSystem,
        Icons.point_of_sale_outlined,
      ),
      _CapabilityItem(
        'Food Section',
        restaurant.foodSection,
        Icons.restaurant_menu_rounded,
      ),
      _CapabilityItem(
        'Reviews Section',
        restaurant.reviewsSection,
        Icons.rate_review_outlined,
      ),
    ];

    return AppSection(
      title: 'Services & Features',
      icon: Icons.miscellaneous_services_rounded,
      child: Wrap(
        spacing: AppSizes.sm,
        runSpacing: AppSizes.sm,
        children: [
          for (final cap in capabilities) _CapabilityChip(item: cap),
        ],
      ),
    );
  }
}

class _CapabilityItem {
  const _CapabilityItem(this.label, this.enabled, this.icon);

  final String label;
  final bool enabled;
  final IconData icon;
}

class _CapabilityChip extends StatelessWidget {
  const _CapabilityChip({required this.item});

  final _CapabilityItem item;

  @override
  Widget build(BuildContext context) {
    final color = item.enabled ? AppColors.success : AppColors.textSecondary;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.sm + AppSizes.xs,
        vertical: AppSizes.xs + 3,
      ),
      decoration: BoxDecoration(
        color: item.enabled
            ? color.withValues(alpha: 0.10)
            : Theme.of(context).dividerColor.withValues(alpha: 0.28),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(
          color: item.enabled
              ? color.withValues(alpha: 0.28)
              : Theme.of(context).dividerColor,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            item.enabled ? Icons.check_circle_rounded : Icons.cancel_outlined,
            size: 14,
            color: color,
          ),
          const SizedBox(width: 5),
          Text(
            item.label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }
}
