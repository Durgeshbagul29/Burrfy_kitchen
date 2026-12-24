import 'package:flutter/material.dart';

import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'product_menu_action.dart';

class ProductMoreMenuButton extends StatelessWidget {
  const ProductMoreMenuButton({
    super.key,
    required this.isAvailable,
    required this.onSelected,
  });

  final bool isAvailable;
  final ValueChanged<ProductMenuAction> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return PopupMenuButton<ProductMenuAction>(
      tooltip: 'More actions',
      onSelected: onSelected,
      padding: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSizes.cardRadiusMd),
      ),
      position: PopupMenuPosition.under,
      child: const SizedBox(
        width: 28,
        height: 28,
        child: Icon(
          Icons.more_vert_rounded,
          size: 20,
        ),
      ),
      itemBuilder: (context) => [
        PopupMenuItem(
          value: ProductMenuAction.view,
          height: 40,
          child: Row(
            children: [
              Icon(Icons.visibility_outlined,
                  size: 18, color: theme.iconTheme.color),
              const SizedBox(width: 10),
              const Text('View details'),
            ],
          ),
        ),
        PopupMenuItem(
          value: ProductMenuAction.edit,
          height: 40,
          child: Row(
            children: [
              Icon(Icons.edit_outlined, size: 18, color: theme.iconTheme.color),
              const SizedBox(width: 10),
              const Text('Edit item'),
            ],
          ),
        ),
        PopupMenuItem(
          value: ProductMenuAction.toggleStatus,
          height: 40,
          child: Row(
            children: [
              Icon(
                isAvailable
                    ? Icons.visibility_off_outlined
                    : Icons.check_circle_outline_rounded,
                size: 18,
                color: isAvailable ? AppColors.textSecondary : AppColors.success,
              ),
              const SizedBox(width: 10),
              Text(isAvailable ? 'Hide item' : 'Mark active'),
            ],
          ),
        ),
        const PopupMenuItem(
          value: ProductMenuAction.notify,
          height: 40,
          child: Row(
            children: [
              Icon(Icons.notifications_active_outlined,
                  size: 18, color: AppColors.info),
              SizedBox(width: 10),
              Text('Notify available'),
            ],
          ),
        ),
        const PopupMenuDivider(height: 8),
        const PopupMenuItem(
          value: ProductMenuAction.delete,
          height: 40,
          child: Row(
            children: [
              Icon(Icons.delete_outline_rounded,
                  size: 18, color: AppColors.error),
              SizedBox(width: 10),
              Text(
                'Delete',
                style: TextStyle(
                  color: AppColors.error,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
