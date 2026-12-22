import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/utils/formatters/price_formatter.dart';
import 'package:burrfy_kitchen/core/widgets/app_button.dart';
import 'package:burrfy_kitchen/core/widgets/app_card.dart';
import 'package:burrfy_kitchen/core/widgets/app_status_badge.dart';
import '../../../models/tiffin_duration_model.dart';
import '../../../models/tiffin_plan_model.dart';

class TiffinPlanCard extends StatelessWidget {
  const TiffinPlanCard({
    super.key,
    required this.plan,
    required this.durations,
    required this.onEdit,
    required this.onDelete,
  });

  final TiffinPlanModel plan;
  final List<TiffinDurationModel> durations;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final secondary =
        theme.textTheme.bodySmall?.copyWith(color: AppColors.textSecondary);

    String durationLabel(String id) {
      final match = durations.where((d) => d.id.toString() == id);
      if (match.isNotEmpty) return match.first.name;
      return 'Duration #$id';
    }

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (plan.image != null && plan.image!.trim().isNotEmpty) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(AppSizes.cardRadiusSm),
              child: AspectRatio(
                aspectRatio: 16 / 9,
                child: CachedNetworkImage(
                  imageUrl: plan.image!,
                  fit: BoxFit.cover,
                  placeholder: (_, __) => Container(
                    color: theme.dividerColor.withValues(alpha: 0.25),
                    alignment: Alignment.center,
                    child: const Icon(
                      Icons.lunch_dining_rounded,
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
              ),
            ),
            const SizedBox(height: AppSizes.sm + AppSizes.xs),
          ],
          Row(
            children: [
              Expanded(
                child: Text(
                  plan.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: AppSizes.sm),
              AppStatusBadge(
                label: plan.isApproved ? 'Approved' : 'Pending',
                color: plan.isApproved ? AppColors.success : AppColors.warning,
                icon: plan.isApproved
                    ? Icons.verified_rounded
                    : Icons.hourglass_top_rounded,
              ),
            ],
          ),
          const SizedBox(height: AppSizes.xs),
          Text(
            PriceFormatter.format(plan.price),
            style: theme.textTheme.titleLarge?.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.w800,
            ),
          ),
          if (plan.description.trim().isNotEmpty) ...[
            const SizedBox(height: AppSizes.sm),
            Text(
              plan.description,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: secondary,
            ),
          ],
          if (plan.maxPauseDays.isNotEmpty) ...[
            const SizedBox(height: AppSizes.sm),
            Wrap(
              spacing: AppSizes.xs,
              runSpacing: AppSizes.xs,
              children: [
                for (final entry in plan.maxPauseDays.entries)
                  AppStatusBadge(
                    label: '${durationLabel(entry.key)}: ${entry.value}d pause',
                    color: AppColors.info,
                  ),
              ],
            ),
          ],
          const SizedBox(height: AppSizes.md),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  label: plan.isApproved ? 'Edit' : 'Await Approval',
                  icon: Icons.edit_outlined,
                  type: AppButtonType.outlined,
                  compact: true,
                  onPressed: plan.isApproved ? onEdit : null,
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
