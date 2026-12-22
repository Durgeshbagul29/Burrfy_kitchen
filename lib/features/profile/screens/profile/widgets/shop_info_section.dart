import 'package:flutter/material.dart';

import 'package:burrfy_kitchen/core/widgets/app_card.dart';
import '../../../models/restaurant_profile.dart';

class ShopInfoSection extends StatelessWidget {
  const ShopInfoSection({super.key, required this.profile});

  final RestaurantProfile profile;

  static String _pct(double v) =>
      '${v.toStringAsFixed(v % 1 == 0 ? 0 : 1)}%';

  @override
  Widget build(BuildContext context) {
    return AppSection(
      title: 'Shop Information',
      icon: Icons.storefront_rounded,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InfoRow(label: 'Shop ID', value: profile.id),
          InfoRow(label: 'Shop Name', value: profile.name),
          InfoRow(label: 'Phone', value: profile.phone),
          if (profile.email.isNotEmpty)
            InfoRow(label: 'Email', value: profile.email),
          InfoRow(label: 'Address', value: profile.address),
          InfoRow(
            label: 'Admin Commission',
            value: _pct(profile.commission),
          ),
          InfoRow(
            label: 'Tax',
            value: _pct(profile.tax),
          ),
        ],
      ),
    );
  }
}
