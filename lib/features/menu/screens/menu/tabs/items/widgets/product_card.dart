import 'package:flutter/material.dart';

import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/utils/formatters/price_formatter.dart';
import 'package:burrfy_kitchen/core/widgets/app_cached_image.dart';
import 'package:burrfy_kitchen/core/widgets/app_card.dart';
import '../../../../../models/product_model.dart';

enum _ProductMenuAction { view, edit, toggleStatus, notify, delete }

class ProductCard extends StatelessWidget {
  const ProductCard({
    super.key,
    required this.product,
    required this.categoryName,
    required this.onTap,
    required this.onEdit,
    required this.onToggleStatus,
    required this.onNotify,
    required this.onDelete,
  });

  final ProductModel product;
  final String categoryName;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final ValueChanged<bool> onToggleStatus;
  final VoidCallback onNotify;
  final VoidCallback onDelete;

  static const double _imageSize = 96;

  void _handleMenuAction(_ProductMenuAction action) {
    switch (action) {
      case _ProductMenuAction.view:
        onTap();
        break;
      case _ProductMenuAction.edit:
        onEdit();
        break;
      case _ProductMenuAction.toggleStatus:
        onToggleStatus(!product.isAvailable);
        break;
      case _ProductMenuAction.notify:
        onNotify();
        break;
      case _ProductMenuAction.delete:
        onDelete();
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasDiscount = product.discount > 0;
    final secondaryColor = theme.brightness == Brightness.dark
        ? Colors.white60
        : AppColors.textSecondary;

    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppSizes.cardRadiusSm),
            child: SizedBox(
              width: _imageSize,
              height: _imageSize,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  AppCachedImage(
                    imageUrl: product.image,
                    width: _imageSize,
                    height: _imageSize,
                    fit: BoxFit.cover,
                    errorIcon: Icons.fastfood_outlined,
                  ),
                  Positioned(
                    left: 6,
                    top: 6,
                    child: _VegIndicator(isVeg: product.isVeg),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: AppSizes.sm + 4),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            product.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                              height: 1.2,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            categoryName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: secondaryColor,
                              fontSize: 12,
                              height: 1.2,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 4),
                    _MoreMenuButton(
                      isAvailable: product.isAvailable,
                      onSelected: _handleMenuAction,
                    ),
                  ],
                ),
                const SizedBox(height: 7),
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        PriceFormatter.format(product.discountedPrice),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w800,
                          fontSize: 15.5,
                          height: 1.15,
                        ),
                      ),
                    ),
                    if (hasDiscount) ...[
                      const SizedBox(width: 6),
                      Text(
                        PriceFormatter.format(product.price),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: secondaryColor,
                          fontSize: 11.5,
                          decoration: TextDecoration.lineThrough,
                        ),
                      ),
                      const SizedBox(width: 6),
                      _CompactPill(
                        label: product.discountType == 'percent'
                            ? '${product.discount.toStringAsFixed(0)}% OFF'
                            : '${PriceFormatter.format(product.discount)} OFF',
                        color: AppColors.warning,
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          _CompactPill(
                            label: product.isAvailable ? 'Active' : 'Hidden',
                            color: product.isAvailable
                                ? AppColors.success
                                : AppColors.textSecondary,
                          ),
                          if (product.avgRating > 0)
                            _MetaChip(
                              icon: Icons.star_rounded,
                              iconColor: AppColors.warning,
                              label:
                                  '${product.avgRating.toStringAsFixed(1)} (${product.ratingCount})',
                              textColor: secondaryColor,
                            ),
                          if (product.foodQty != null)
                            _MetaChip(
                              icon: Icons.inventory_2_outlined,
                              iconColor: AppColors.info,
                              label: 'Qty ${product.foodQty}',
                              textColor: secondaryColor,
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 4),
                    Switch.adaptive(
                      value: product.isAvailable,
                      activeThumbColor: AppColors.primary,
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      onChanged: onToggleStatus,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MoreMenuButton extends StatelessWidget {
  const _MoreMenuButton({
    required this.isAvailable,
    required this.onSelected,
  });

  final bool isAvailable;
  final ValueChanged<_ProductMenuAction> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return PopupMenuButton<_ProductMenuAction>(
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
          value: _ProductMenuAction.view,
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
          value: _ProductMenuAction.edit,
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
          value: _ProductMenuAction.toggleStatus,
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
          value: _ProductMenuAction.notify,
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
          value: _ProductMenuAction.delete,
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

class _VegIndicator extends StatelessWidget {
  const _VegIndicator({required this.isVeg});

  final bool isVeg;

  @override
  Widget build(BuildContext context) {
    final color = isVeg ? AppColors.success : AppColors.error;
    return Container(
      width: 16,
      height: 16,
      padding: const EdgeInsets.all(2.5),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: color, width: 1.4),
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}

class _CompactPill extends StatelessWidget {
  const _CompactPill({
    required this.label,
    required this.color,
  });

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: color,
          fontSize: 10.5,
          fontWeight: FontWeight.w700,
          height: 1.15,
        ),
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  const _MetaChip({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.textColor,
  });

  final IconData icon;
  final Color iconColor;
  final String label;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: iconColor),
        const SizedBox(width: 2.5),
        Text(
          label,
          style: TextStyle(
            color: textColor,
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
            height: 1.15,
          ),
        ),
      ],
    );
  }
}
