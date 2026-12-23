import 'package:flutter/material.dart';

import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/utils/formatters/price_formatter.dart';
import 'package:burrfy_kitchen/core/widgets/app_button.dart';
import 'package:burrfy_kitchen/core/widgets/app_card.dart';
import 'package:burrfy_kitchen/core/widgets/app_status_badge.dart';
import '../../../../../models/addon_model.dart';

class AddonCard extends StatelessWidget {
  const AddonCard({
    super.key,
    required this.addon,
    required this.onEdit,
    required this.onToggleStatus,
    required this.onDelete,
  });

  final AddonModel addon;
  final VoidCallback onEdit;
  final ValueChanged<bool> onToggleStatus;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  addon.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Switch.adaptive(
                value: addon.isActive,
                activeThumbColor: AppColors.primary,
                onChanged: onToggleStatus,
              ),
            ],
          ),
          const SizedBox(height: AppSizes.xs),
          Row(
            children: [
              Text(
                PriceFormatter.format(addon.price),
                style: theme.textTheme.titleLarge?.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(width: AppSizes.sm),
              AppStatusBadge(
                label: addon.isActive ? 'Active' : 'Inactive',
                color: addon.isActive
                    ? AppColors.success
                    : AppColors.textSecondary,
              ),
            ],
          ),
          const SizedBox(height: AppSizes.md),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  label: 'Edit',
                  icon: Icons.edit_outlined,
                  type: AppButtonType.outlined,
                  compact: true,
                  onPressed: onEdit,
                ),
              ),
              const SizedBox(width: AppSizes.sm),
              AppButton(
                label: 'Delete',
                icon: Icons.delete_outline_rounded,
                type: AppButtonType.dangerOutlined,
                compact: true,
                onPressed: onDelete,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
