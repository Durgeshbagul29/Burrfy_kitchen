import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/utils/formatters/price_formatter.dart';
import 'package:burrfy_kitchen/core/widgets/app_button.dart';
import 'package:burrfy_kitchen/core/widgets/app_card.dart';
import 'package:burrfy_kitchen/core/widgets/app_status_badge.dart';
import '../../../../../models/product_model.dart';

class ProductDetailsSheet extends StatelessWidget {
  const ProductDetailsSheet({
    super.key,
    required this.product,
    required this.categoryName,
    required this.onEdit,
    required this.onNotify,
    required this.onDelete,
  });

  final ProductModel product;
  final String categoryName;
  final VoidCallback onEdit;
  final VoidCallback onNotify;
  final VoidCallback onDelete;

  static Future<void> show(
    BuildContext context, {
    required ProductModel product,
    required String categoryName,
    required VoidCallback onEdit,
    required VoidCallback onNotify,
    required VoidCallback onDelete,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSizes.borderRadiusXl),
        ),
      ),
      builder: (_) => ProductDetailsSheet(
        product: product,
        categoryName: categoryName,
        onEdit: onEdit,
        onNotify: onNotify,
        onDelete: onDelete,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final totalRatings = product.ratingBreakdown.values.fold<int>(
      0,
      (sum, v) => sum + v,
    );

    return ConstrainedBox(
      constraints:
          BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.9),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSizes.lg,
            AppSizes.sm + AppSizes.xs,
            AppSizes.lg,
            AppSizes.lg,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: AppSizes.sm),
                  decoration: BoxDecoration(
                    color: theme.dividerColor,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      product.name,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              if (product.image != null && product.image!.trim().isNotEmpty) ...[
                const SizedBox(height: AppSizes.sm),
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppSizes.cardRadiusMd),
                  child: AspectRatio(
                    aspectRatio: 16 / 9,
                    child: CachedNetworkImage(
                      imageUrl: product.image!,
                      fit: BoxFit.cover,
                      errorWidget: (_, __, ___) => Container(
                        color: theme.dividerColor.withValues(alpha: 0.2),
                        child: const Icon(Icons.broken_image_outlined),
                      ),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: AppSizes.md),
              Wrap(
                spacing: AppSizes.xs,
                runSpacing: AppSizes.xs,
                children: [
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
                  AppStatusBadge(
                    label: categoryName,
                    color: AppColors.info,
                  ),
                ],
              ),
              if (product.description != null &&
                  product.description!.trim().isNotEmpty) ...[
                const SizedBox(height: AppSizes.md),
                Text(
                  product.description!,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
              const SizedBox(height: AppSizes.md),
              AppCard(
                child: Column(
                  children: [
                    InfoRow(
                      label: 'Price',
                      value: PriceFormatter.format(product.price),
                      bold: true,
                    ),
                    if (product.discount > 0) ...[
                      InfoRow(
                        label: 'Discount',
                        value: product.discountType == 'percent'
                            ? '${product.discount.toStringAsFixed(0)}%'
                            : PriceFormatter.format(product.discount),
                      ),
                      InfoRow(
                        label: 'Final Price',
                        value: PriceFormatter.format(product.discountedPrice),
                        bold: true,
                      ),
                    ],
                    if (product.foodQty != null)
                      InfoRow(
                        label: 'Food Quantity',
                        value: '${product.foodQty}',
                      ),
                    if (product.availableTimeStarts != null &&
                        product.availableTimeEnds != null)
                      InfoRow(
                        label: 'Available Hours',
                        value:
                            '${product.availableTimeStarts} - ${product.availableTimeEnds}',
                      ),
                  ],
                ),
              ),
              if (product.variations.isNotEmpty) ...[
                const SizedBox(height: AppSizes.md),
                Text(
                  'Variations',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppSizes.xs),
                Wrap(
                  spacing: AppSizes.xs,
                  runSpacing: AppSizes.xs,
                  children: [
                    for (final v in product.variations)
                      AppStatusBadge(
                        label: '${v.type}: ${PriceFormatter.format(v.price)}',
                        color: AppColors.primary,
                      ),
                  ],
                ),
              ],
              if (product.ratingBreakdown.isNotEmpty ||
                  product.avgRating > 0) ...[
                const SizedBox(height: AppSizes.md),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.star_rounded,
                            color: AppColors.warning,
                            size: 20,
                          ),
                          const SizedBox(width: AppSizes.xs),
                          Text(
                            '${product.avgRating.toStringAsFixed(1)} rating',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(width: AppSizes.xs),
                          Text(
                            '(${product.ratingCount} reviews)',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      if (product.ratingBreakdown.isNotEmpty) ...[
                        const SizedBox(height: AppSizes.sm),
                        for (var star = 5; star >= 1; star--) ...[
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 2),
                            child: Row(
                              children: [
                                SizedBox(
                                  width: 28,
                                  child: Text(
                                    '$star★',
                                    style: theme.textTheme.labelSmall,
                                  ),
                                ),
                                Expanded(
                                  child: LinearProgressIndicator(
                                    value: totalRatings > 0
                                        ? (product.ratingBreakdown[star] ?? 0) /
                                            totalRatings
                                        : 0,
                                    backgroundColor: theme.dividerColor
                                        .withValues(alpha: 0.35),
                                    color: AppColors.warning,
                                    minHeight: 6,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                ),
                                const SizedBox(width: AppSizes.sm),
                                SizedBox(
                                  width: 28,
                                  child: Text(
                                    '${product.ratingBreakdown[star] ?? 0}',
                                    textAlign: TextAlign.right,
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ],
                  ),
                ),
              ],
              const SizedBox(height: AppSizes.md),
              Row(
                children: [
                  Expanded(
                    child: AppButton(
                      label: 'Edit',
                      icon: Icons.edit_outlined,
                      onPressed: () {
                        Navigator.of(context).pop();
                        onEdit();
                      },
                    ),
                  ),
                  const SizedBox(width: AppSizes.sm),
                  Expanded(
                    child: AppButton(
                      label: 'Notify',
                      icon: Icons.notifications_active_outlined,
                      type: AppButtonType.outlined,
                      onPressed: () {
                        Navigator.of(context).pop();
                        onNotify();
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSizes.sm),
              AppButton(
                label: 'Delete Item',
                icon: Icons.delete_outline_rounded,
                type: AppButtonType.dangerOutlined,
                onPressed: () {
                  Navigator.of(context).pop();
                  onDelete();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
