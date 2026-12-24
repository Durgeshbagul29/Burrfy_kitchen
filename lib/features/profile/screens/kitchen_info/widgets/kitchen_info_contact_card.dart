import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:burrfy_kitchen/core/widgets/app_card.dart';
import '../../../models/kitchen_restaurant_info.dart';

class KitchenInfoContactCard extends StatelessWidget {
  const KitchenInfoContactCard({super.key, required this.restaurant});

  final KitchenRestaurantInfo restaurant;

  @override
  Widget build(BuildContext context) {
    final dateFmt = DateFormat('dd MMM yyyy');
    return AppSection(
      title: 'Contact & Location',
      icon: Icons.storefront_rounded,
      child: Column(
        children: [
          InfoRow(
            label: 'Kitchen Phone',
            value: restaurant.phone.isEmpty ? '-' : restaurant.phone,
          ),
          InfoRow(
            label: 'Kitchen Email',
            value: restaurant.email.isEmpty ? '-' : restaurant.email,
          ),
          InfoRow(
            label: 'Service Zone',
            value: restaurant.zoneName ?? '-',
          ),
          InfoRow(
            label: 'Address',
            value: restaurant.address ?? '-',
          ),
          if (restaurant.createdAt != null)
            InfoRow(
              label: 'Registered On',
              value: dateFmt.format(restaurant.createdAt!.toLocal()),
            ),
        ],
      ),
    );
  }
}
