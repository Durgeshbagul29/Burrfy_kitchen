import 'package:flutter/material.dart';

import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import 'package:burrfy_kitchen/core/utils/formatters/price_formatter.dart';
import 'package:burrfy_kitchen/core/widgets/app_card.dart';
import 'package:burrfy_kitchen/core/widgets/app_status_badge.dart';
import '../../../models/kitchen_restaurant_info.dart';

class KitchenInfoOrderSettingsCard extends StatelessWidget {
  const KitchenInfoOrderSettingsCard({super.key, required this.restaurant});

  final KitchenRestaurantInfo restaurant;

  String _pct(double v) => '${v.toStringAsFixed(v % 1 == 0 ? 0 : 1)}%';

  String _formatTime(BuildContext context, TimeOfDay t) {
    return MaterialLocalizations.of(context).formatTimeOfDay(t);
  }

  @override
  Widget build(BuildContext context) {
    final availableWindow = (restaurant.availableTimeStarts != null &&
            restaurant.availableTimeEnds != null)
        ? '${_formatTime(context, restaurant.availableTimeStarts!)} – ${_formatTime(context, restaurant.availableTimeEnds!)}'
        : null;

    return AppSection(
      title: 'Order & Pricing Settings',
      icon: Icons.tune_rounded,
      child: Column(
        children: [
          InfoRow(
            label: 'Food Type',
            valueWidget: Wrap(
              alignment: WrapAlignment.end,
              spacing: 6,
              runSpacing: 4,
              children: [
                if (restaurant.veg)
                  const AppStatusBadge(
                    label: 'Veg',
                    color: AppColors.success,
                  ),
                if (restaurant.nonVeg)
                  const AppStatusBadge(
                    label: 'Non-Veg',
                    color: AppColors.error,
                  ),
                if (!restaurant.veg && !restaurant.nonVeg) const Text('-'),
              ],
            ),
          ),
          if (restaurant.deliveryTime != null)
            InfoRow(
              label: 'Delivery Time',
              value: '${restaurant.deliveryTime} min',
            ),
          InfoRow(
            label: 'Commission',
            value: _pct(restaurant.commission),
          ),
          InfoRow(
            label: 'Tax',
            value: _pct(restaurant.tax),
          ),
          InfoRow(
            label: 'Delivery Charge',
            value: restaurant.freeDelivery
                ? 'Free'
                : PriceFormatter.format(restaurant.deliveryCharge),
          ),
          InfoRow(
            label: 'Minimum Order',
            value: PriceFormatter.format(restaurant.minimumOrder),
          ),
          if (restaurant.tiffinService)
            InfoRow(
              label: 'Tiffin Cancel Notice',
              value:
                  '${restaurant.tiffinCancelDaysInAdvance} ${restaurant.tiffinCancelDaysInAdvance == 1 ? 'day' : 'days'} in advance',
            ),
          if (availableWindow != null)
            InfoRow(
              label: 'Available Hours',
              value: availableWindow,
            ),
        ],
      ),
    );
  }
}
