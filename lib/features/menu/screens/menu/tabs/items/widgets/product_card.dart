import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/utils/formatters/price_formatter.dart';
import 'package:burrfy_kitchen/core/widgets/app_button.dart';
import 'package:burrfy_kitchen/core/widgets/app_card.dart';
import 'package:burrfy_kitchen/core/widgets/app_status_badge.dart';
import '../../../../../models/product_model.dart';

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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final secondary =
        theme.textTheme.bodySmall?.copyWith(color: AppColors.textSecondary);
    final hasDiscount = product.discount > 0;

    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (product.image != null && product.image!.trim().isNotEmpty) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(AppSizes.cardRadiusSm),
              child: AspectRatio(
                aspectRatio: 16 / 9,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    CachedNetworkImage(
                      imageUrl: product.image!,
                      fit: BoxFit.cover,
                      placeholder: (_, __) => Container(
                        color: theme.dividerColor.withValues(alpha: 0.25),
                        alignment: Alignment.center,
                        child: const Icon(
                          Icons.fastfood_rounded,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      errorWidget: (_, __, ___) => Container(
                        color: theme.dividerColor.withValues(alpha: 0.25),
                        alignment: Alignment.center,
                        child: const Icon(
                          Icons.broken_image_outlined,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                    Positioned(
                      left: AppSizes.xs,
                      top: AppSizes.xs,
                      child: AppStatusBadge(
                        label: product.isVeg ? 'Veg' : 'Non-Veg',
                        color:
                            product.isVeg ? AppColors.success : AppColors.error,
                        icon: Icons.circle,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSizes.sm + AppSizes.xs),
          ],
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      categoryName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: secondary,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSizes.xs),
              Switch.adaptive(
                value: product.isAvailable,
                activeThumbColor: AppColors.primary,
                onChanged: onToggleStatus,
              ),
            ],
          ),
          const SizedBox(height: AppSizes.xs),
          Wrap(
            spacing: AppSizes.sm,
            runSpacing: AppSizes.xs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                PriceFormatter.format(product.discountedPrice),
                style: theme.textTheme.titleLarge?.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w800,
                ),
              ),
              if (hasDiscount)
                Text(
                  PriceFormatter.format(product.price),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                    decoration: TextDecoration.lineThrough,
                  ),
                ),
              if (hasDiscount)
                AppStatusBadge(
                  label: product.discountType == 'percent'
                      ? '${product.discount.toStringAsFixed(0)}% OFF'
                      : '${PriceFormatter.format(product.discount)} OFF',
                  color: AppColors.warning,
                ),
            ],
          ),
          if (product.description != null &&
              product.description!.trim().isNotEmpty) ...[
            const SizedBox(height: AppSizes.xs),
            Text(
              product.description!,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: secondary,
            ),
          ],
          const SizedBox(height: AppSizes.sm),
          Wrap(
            spacing: AppSizes.xs,
            runSpacing: AppSizes.xs,
            children: [
              if (product.image == null || product.image!.trim().isEmpty)
                AppStatusBadge(
                  label: product.isVeg ? 'Veg' : 'Non-Veg',
                  color: product.isVeg ? AppColors.success : AppColors.error,
                  icon: Icons.circle,
                ),
              AppStatusBadge(
                label: product.isAvailable ? 'Active' : 'Hidden',
                color: product.isAvailable
                    ? AppColors.success
                    : AppColors.textSecondary,
              ),
              if (product.foodQty != null)
                AppStatusBadge(
                  label: 'Qty: ${product.foodQty}',
                  color: AppColors.info,
                ),
              if (product.avgRating > 0)
                AppStatusBadge(
                  label:
                      '${product.avgRating.toStringAsFixed(1)} (${product.ratingCount})',
                  color: AppColors.warning,
                  icon: Icons.star_rounded,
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
              const SizedBox(width: AppSizes.xs),
              IconButton.outlined(
                tooltip: 'Notify available',
                onPressed: onNotify,
                icon: const Icon(Icons.notifications_active_outlined, size: 18),
              ),
              const SizedBox(width: AppSizes.xs),
              IconButton.outlined(
                tooltip: 'Delete item',
                onPressed: onDelete,
                color: AppColors.error,
                icon: const Icon(Icons.delete_outline_rounded, size: 18),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
