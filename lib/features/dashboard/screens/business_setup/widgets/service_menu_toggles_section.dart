import 'package:flutter/material.dart';

import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import 'package:burrfy_kitchen/core/widgets/app_card.dart';

class ServiceMenuTogglesSection extends StatelessWidget {
  const ServiceMenuTogglesSection({
    super.key,
    required this.delivery,
    required this.takeAway,
    required this.scheduleOrder,
    required this.tiffinService,
    required this.veg,
    required this.nonVeg,
    required this.togglingField,
    required this.onToggle,
  });

  final bool delivery;
  final bool takeAway;
  final bool scheduleOrder;
  final bool tiffinService;
  final bool veg;
  final bool nonVeg;
  final String? togglingField;
  final void Function(String field, bool value) onToggle;

  @override
  Widget build(BuildContext context) {
    final busy = togglingField != null;
    return AppSection(
      title: 'Service & Menu Toggles',
      icon: Icons.toggle_on_rounded,
      child: Column(
        children: [
          _ToggleRow(
            title: 'Delivery',
            subtitle: 'Accept doorstep delivery orders',
            icon: Icons.delivery_dining_rounded,
            value: delivery,
            isLoading: togglingField == 'delivery',
            enabled: !busy,
            onChanged: (v) => onToggle('delivery', v),
          ),
          const Divider(height: 1),
          _ToggleRow(
            title: 'Take Away',
            subtitle: 'Allow customer pickup orders',
            icon: Icons.shopping_bag_outlined,
            value: takeAway,
            isLoading: togglingField == 'take_away',
            enabled: !busy,
            onChanged: (v) => onToggle('take_away', v),
          ),
          const Divider(height: 1),
          _ToggleRow(
            title: 'Schedule Order',
            subtitle: 'Let customers pre-order for later',
            icon: Icons.event_available_rounded,
            value: scheduleOrder,
            isLoading: togglingField == 'schedule_order',
            enabled: !busy,
            onChanged: (v) => onToggle('schedule_order', v),
          ),
          const Divider(height: 1),
          _ToggleRow(
            title: 'Tiffin Service',
            subtitle: 'Enable tiffin plans & subscriptions',
            icon: Icons.lunch_dining_rounded,
            value: tiffinService,
            isLoading: togglingField == 'tiffin_service',
            enabled: !busy,
            onChanged: (v) => onToggle('tiffin_service', v),
          ),
          const Divider(height: 1),
          _ToggleRow(
            title: 'Veg',
            subtitle: 'Show vegetarian menu items',
            icon: Icons.eco_rounded,
            value: veg,
            isLoading: togglingField == 'veg',
            enabled: !busy,
            onChanged: (v) => onToggle('veg', v),
          ),
          const Divider(height: 1),
          _ToggleRow(
            title: 'Non-Veg',
            subtitle: 'Show non-vegetarian menu items',
            icon: Icons.kebab_dining_rounded,
            value: nonVeg,
            isLoading: togglingField == 'non_veg',
            enabled: !busy,
            onChanged: (v) => onToggle('non_veg', v),
          ),
        ],
      ),
    );
  }
}

class _ToggleRow extends StatelessWidget {
  const _ToggleRow({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.value,
    required this.isLoading,
    required this.enabled,
    required this.onChanged,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final bool value;
  final bool isLoading;
  final bool enabled;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: AppColors.primary),
      title: Text(
        title,
        style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(
        subtitle,
        style: theme.textTheme.bodySmall?.copyWith(
          color: AppColors.textSecondary,
        ),
      ),
      trailing: isLoading
          ? const SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : Switch.adaptive(
              value: value,
              onChanged: enabled ? onChanged : null,
            ),
    );
  }
}
