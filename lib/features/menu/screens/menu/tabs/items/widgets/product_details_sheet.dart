import 'package:flutter/material.dart';

import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/utils/formatters/date_formatter.dart';
import 'package:burrfy_kitchen/core/utils/formatters/price_formatter.dart';
import 'package:burrfy_kitchen/core/widgets/app_button.dart';
import 'package:burrfy_kitchen/core/widgets/app_cached_image.dart';
import 'package:burrfy_kitchen/core/widgets/app_card.dart';
import 'package:burrfy_kitchen/core/widgets/app_status_badge.dart';
import '../../../../../models/product_model.dart';
import '../../../../../models/review_model.dart';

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

  String _formatTime(String raw) {
    final parts = raw.split(':');
    if (parts.length < 2) return raw;
    final h = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    if (h == null || m == null) return raw;
    return DateFormatter.timeOfDay(TimeOfDay(hour: h, minute: m));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final totalRatings = product.ratingBreakdown.values.fold<int>(
      0,
      (sum, v) => sum + v,
    );
    final discountLabel = product.discountType == 'percent'
        ? '${product.discount.toStringAsFixed(0)}%'
        : PriceFormatter.format(product.discount);
    final discountDisplay = product.discountAmount != null &&
            product.discountAmount! > 0
        ? '$discountLabel (-${PriceFormatter.format(product.discountAmount!)})'
        : discountLabel;
    final taxLabel = product.taxType == 'percent'
        ? '${product.tax.toStringAsFixed(product.tax == product.tax.roundToDouble() ? 0 : 2)}%'
        : PriceFormatter.format(product.tax);
    final taxDisplay = product.taxAmount > 0
        ? '$taxLabel (+${PriceFormatter.format(product.taxAmount)})'
        : taxLabel;

    final hasRestaurantInfo = (product.restaurantName != null &&
            product.restaurantName!.trim().isNotEmpty) ||
        (product.restaurantAddress != null &&
            product.restaurantAddress!.trim().isNotEmpty);

    return ConstrainedBox(
      constraints:
          BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.92),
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
                    child: AppCachedImage(
                      imageUrl: product.image,
                      fit: BoxFit.cover,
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
                  if (product.scheduleOrder)
                    const AppStatusBadge(
                      label: 'Schedule Order',
                      color: AppColors.primary,
                      icon: Icons.schedule_rounded,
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
              Row(
                children: [
                  Expanded(
                    child: _StatTile(
                      icon: Icons.shopping_bag_outlined,
                      label: 'Orders',
                      value: '${product.orderCount}',
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: AppSizes.sm),
                  Expanded(
                    child: _StatTile(
                      icon: Icons.star_rounded,
                      label: 'Rating',
                      value: product.avgRating > 0
                          ? product.avgRating.toStringAsFixed(1)
                          : '-',
                      color: AppColors.warning,
                    ),
                  ),
                  const SizedBox(width: AppSizes.sm),
                  Expanded(
                    child: _StatTile(
                      icon: Icons.inventory_2_outlined,
                      label: 'Quantity',
                      value: product.foodQty != null ? '${product.foodQty}' : '-',
                      color: AppColors.info,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSizes.md),
              AppSection(
                title: 'Pricing',
                icon: Icons.payments_outlined,
                child: Column(
                  children: [
                    InfoRow(
                      label: 'Base Price',
                      value: PriceFormatter.format(product.price),
                    ),
                    if (product.discount > 0)
                      InfoRow(
                        label: 'Discount',
                        value: discountDisplay,
                      ),
                    if (product.restaurantDiscount > 0)
                      InfoRow(
                        label: 'Kitchen Discount',
                        value: '${product.restaurantDiscount.toStringAsFixed(0)}%',
                      ),
                    InfoRow(
                      label: 'Tax',
                      value: taxDisplay,
                    ),
                    const Divider(height: AppSizes.md),
                    InfoRow(
                      label: 'Final Price',
                      valueWidget: Text(
                        PriceFormatter.format(product.discountedPrice),
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSizes.md),
              AppSection(
                title: 'Availability & Info',
                icon: Icons.info_outline_rounded,
                child: Column(
                  children: [
                    InfoRow(
                      label: 'Item ID',
                      value: '#${product.id}',
                    ),
                    InfoRow(
                      label: 'Status',
                      value: product.isAvailable ? 'Available' : 'Hidden',
                    ),
                    if (product.availableTimeStarts != null &&
                        product.availableTimeEnds != null)
                      InfoRow(
                        label: 'Available Hours',
                        value:
                            '${_formatTime(product.availableTimeStarts!)} - ${_formatTime(product.availableTimeEnds!)}',
                      ),
                    InfoRow(
                      label: 'Schedule Order',
                      value: product.scheduleOrder ? 'Enabled' : 'Disabled',
                    ),
                    if (product.foodQty != null)
                      InfoRow(
                        label: 'Food Quantity',
                        value: '${product.foodQty}',
                      ),
                    if (product.createdAt != null)
                      InfoRow(
                        label: 'Created',
                        value: DateFormatter.date(product.createdAt!),
                      ),
                    if (product.updatedAt != null)
                      InfoRow(
                        label: 'Last Updated',
                        value: DateFormatter.date(product.updatedAt!),
                      ),
                  ],
                ),
              ),
              if (hasRestaurantInfo) ...[
                const SizedBox(height: AppSizes.md),
                AppSection(
                  title: 'Kitchen Details',
                  icon: Icons.storefront_outlined,
                  child: Column(
                    children: [
                      if (product.restaurantName != null &&
                          product.restaurantName!.trim().isNotEmpty)
                        InfoRow(
                          label: 'Kitchen',
                          value: product.restaurantName!,
                          bold: true,
                        ),
                      if (product.restaurantAddress != null &&
                          product.restaurantAddress!.trim().isNotEmpty)
                        InfoRow(
                          label: 'Address',
                          value: product.restaurantAddress!,
                        ),
                      if (product.restaurantOpeningTime != null &&
                          product.restaurantClosingTime != null)
                        InfoRow(
                          label: 'Kitchen Hours',
                          value:
                              '${_formatTime(product.restaurantOpeningTime!)} - ${_formatTime(product.restaurantClosingTime!)}',
                        ),
                    ],
                  ),
                ),
              ],
              if (product.variations.isNotEmpty) ...[
                const SizedBox(height: AppSizes.md),
                AppSection(
                  title: 'Variations',
                  icon: Icons.tune_rounded,
                  child: Wrap(
                    spacing: AppSizes.xs,
                    runSpacing: AppSizes.xs,
                    children: [
                      for (final v in product.variations)
                        AppStatusBadge(
                          label:
                              '${v.type}: ${PriceFormatter.format(v.price)}',
                          color: AppColors.primary,
                        ),
                    ],
                  ),
                ),
              ],
              if (product.ratingBreakdown.isNotEmpty ||
                  product.avgRating > 0) ...[
                const SizedBox(height: AppSizes.md),
                AppSection(
                  title: 'Ratings & Breakdown',
                  icon: Icons.star_rounded,
                  trailing: Text(
                    '${product.avgRating.toStringAsFixed(1)} ★ (${product.ratingCount} rated)',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  child: Column(
                    children: [
                      for (var star = 5; star >= 1; star--)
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
                  ),
                ),
              ],
              if (product.reviews.isNotEmpty) ...[
                const SizedBox(height: AppSizes.md),
                AppSection(
                  title: 'Customer Reviews (${product.reviewsCount})',
                  icon: Icons.rate_review_outlined,
                  child: Column(
                    children: [
                      for (var i = 0; i < product.reviews.length; i++) ...[
                        _ProductReviewTile(review: product.reviews[i]),
                        if (i < product.reviews.length - 1)
                          const Divider(height: AppSizes.md),
                      ],
                    ],
                  ),
                ),
              ],
              const SizedBox(height: AppSizes.lg),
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

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.sm,
        vertical: AppSizes.sm + 2,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppSizes.cardRadiusMd),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Column(
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(height: 4),
          Text(
            value,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _ProductReviewTile extends StatelessWidget {
  const _ProductReviewTile({required this.review});

  final ReviewModel review;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final secondary =
        theme.textTheme.bodySmall?.copyWith(color: AppColors.textSecondary);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            AppStatusBadge(
              label: review.rating.toStringAsFixed(1),
              color: review.rating >= 4
                  ? AppColors.success
                  : review.rating >= 3
                      ? AppColors.warning
                      : AppColors.error,
              icon: Icons.star_rounded,
            ),
            const SizedBox(width: AppSizes.xs),
            if (review.orderId != null)
              Expanded(
                child: Text(
                  'Order #${review.orderId}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              )
            else
              const Spacer(),
            if (review.createdAt != null)
              Text(
                DateFormatter.date(review.createdAt!),
                style: secondary,
              ),
          ],
        ),
        if (review.comment != null && review.comment!.trim().isNotEmpty) ...[
          const SizedBox(height: AppSizes.xs),
          Text(
            review.comment!.trim(),
            style: theme.textTheme.bodyMedium,
          ),
        ],
      ],
    );
  }
}
