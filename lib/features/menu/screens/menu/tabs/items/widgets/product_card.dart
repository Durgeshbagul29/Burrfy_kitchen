import 'package:flutter/material.dart';

import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/utils/formatters/price_formatter.dart';
import 'package:burrfy_kitchen/core/widgets/app_cached_image.dart';
import 'package:burrfy_kitchen/core/widgets/app_card.dart';
import '../../../../../models/product_model.dart';
import 'product_compact_pill.dart';
import 'product_menu_action.dart';
import 'product_meta_chip.dart';
import 'product_more_menu_button.dart';
import 'veg_indicator.dart';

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

  void _handleMenuAction(ProductMenuAction action) {
    switch (action) {
      case ProductMenuAction.view:
        onTap();
        break;
      case ProductMenuAction.edit:
        onEdit();
        break;
      case ProductMenuAction.toggleStatus:
        onToggleStatus(!product.isAvailable);
        break;
      case ProductMenuAction.notify:
        onNotify();
        break;
      case ProductMenuAction.delete:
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
                    child: VegIndicator(isVeg: product.isVeg),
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
                    ProductMoreMenuButton(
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
                      ProductCompactPill(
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
                          ProductCompactPill(
                            label: product.isAvailable ? 'Active' : 'Hidden',
                            color: product.isAvailable
                                ? AppColors.success
                                : AppColors.textSecondary,
                          ),
                          if (product.avgRating > 0)
                            ProductMetaChip(
                              icon: Icons.star_rounded,
                              iconColor: AppColors.warning,
                              label:
                                  '${product.avgRating.toStringAsFixed(1)} (${product.ratingCount})',
                              textColor: secondaryColor,
                            ),
                          if (product.foodQty != null)
                            ProductMetaChip(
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
