import 'package:flutter/material.dart';

import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/utils/formatters/date_formatter.dart';
import 'package:burrfy_kitchen/core/utils/helpers/image_url_helper.dart';
import 'package:burrfy_kitchen/core/widgets/app_cached_image.dart';
import 'package:burrfy_kitchen/core/widgets/app_card.dart';
import '../../../../menu/models/review_model.dart';

class KitchenReviewCard extends StatelessWidget {
  const KitchenReviewCard({
    super.key,
    required this.review,
  });

  final ReviewModel review;

  Color _ratingColor(double rating) {
    if (rating >= 4) return AppColors.success;
    if (rating >= 3) return AppColors.warning;
    return AppColors.error;
  }

  String _initials(String? name) {
    final clean = name?.trim() ?? '';
    if (clean.isEmpty) return 'C';
    final parts = clean.split(RegExp(r'\s+'));
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return clean[0].toUpperCase();
  }

  void _openImagePreview(BuildContext context, String url) {
    showDialog<void>(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.black,
        insetPadding: const EdgeInsets.all(AppSizes.md),
        child: Stack(
          alignment: Alignment.topRight,
          children: [
            InteractiveViewer(
              child: Padding(
                padding: const EdgeInsets.all(AppSizes.sm),
                child: AppCachedImage(
                  imageUrl: url,
                  fit: BoxFit.contain,
                  borderRadius: AppSizes.cardRadiusSm,
                ),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.close_rounded, color: Colors.white),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final ratingColor = _ratingColor(review.rating);
    final foodImageUrl = ImageUrlHelper.product(review.foodImage);
    final attachmentUrls = review.attachments
        .map(ImageUrlHelper.review)
        .whereType<String>()
        .toList();

    return AppCard(
      padding: const EdgeInsets.all(AppSizes.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: avatar, customer name, date, rating pill
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 21,
                backgroundColor: AppColors.primary.withValues(alpha: 0.12),
                child: Text(
                  _initials(review.customerName),
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: AppSizes.sm + AppSizes.xs),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      review.customerName ?? 'Customer',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Wrap(
                      spacing: AppSizes.sm,
                      runSpacing: 2,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        if (review.createdAt != null)
                          Text(
                            DateFormatter.date(review.createdAt!),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        if (review.orderId != null)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: theme.dividerColor.withValues(alpha: 0.35),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              'Order #${review.orderId}',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: AppColors.textSecondary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSizes.sm),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: ratingColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(99),
                  border: Border.all(
                    color: ratingColor.withValues(alpha: 0.3),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.star_rounded, size: 14, color: ratingColor),
                    const SizedBox(width: 3),
                    Text(
                      review.rating.toStringAsFixed(1),
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: ratingColor,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          // Star strip
          const SizedBox(height: AppSizes.sm + 2),
          Row(
            children: List.generate(5, (i) {
              final filled = review.rating >= i + 1;
              final half = !filled && review.rating >= i + 0.5;
              return Icon(
                filled
                    ? Icons.star_rounded
                    : half
                        ? Icons.star_half_rounded
                        : Icons.star_outline_rounded,
                size: 16,
                color: filled || half
                    ? AppColors.warning
                    : theme.dividerColor,
              );
            }),
          ),

          // Comment
          if (review.comment != null && review.comment!.trim().isNotEmpty) ...[
            const SizedBox(height: AppSizes.sm),
            Text(
              review.comment!.trim(),
              style: theme.textTheme.bodyMedium?.copyWith(
                height: 1.45,
                color: isDark ? AppColors.darkText : AppColors.textPrimary,
              ),
            ),
          ],

          // Review photo attachments
          if (attachmentUrls.isNotEmpty) ...[
            const SizedBox(height: AppSizes.sm + AppSizes.xs),
            SizedBox(
              height: 68,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: attachmentUrls.length,
                separatorBuilder: (_, __) => const SizedBox(width: AppSizes.sm),
                itemBuilder: (context, index) {
                  final url = attachmentUrls[index];
                  return GestureDetector(
                    onTap: () => _openImagePreview(context, url),
                    child: AppCachedImage(
                      imageUrl: url,
                      width: 68,
                      height: 68,
                      borderRadius: AppSizes.cardRadiusSm,
                      errorIcon: Icons.photo_outlined,
                    ),
                  );
                },
              ),
            ),
          ],

          // Food item reference footer
          if ((review.foodName != null && review.foodName!.trim().isNotEmpty) ||
              foodImageUrl != null) ...[
            const SizedBox(height: AppSizes.sm + AppSizes.xs),
            Container(
              padding: const EdgeInsets.all(AppSizes.sm),
              decoration: BoxDecoration(
                color: isDark
                    ? Colors.white.withValues(alpha: 0.04)
                    : AppColors.background,
                borderRadius: BorderRadius.circular(AppSizes.cardRadiusSm),
                border: Border.all(color: theme.dividerColor),
              ),
              child: Row(
                children: [
                  AppCachedImage(
                    imageUrl: foodImageUrl,
                    width: 44,
                    height: 44,
                    borderRadius: 8,
                    errorIcon: Icons.restaurant_menu_rounded,
                  ),
                  const SizedBox(width: AppSizes.sm + 2),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Ordered Item',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 1),
                        Text(
                          review.foodName?.trim().isNotEmpty == true
                              ? review.foodName!.trim()
                              : 'Food Item #${review.foodId ?? ''}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
