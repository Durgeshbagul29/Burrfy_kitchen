import 'package:flutter/material.dart';

import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';

class ResetStepIndicator extends StatelessWidget {
  const ResetStepIndicator({super.key, required this.currentStep});

  final int currentStep;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isStep2 = currentStep == 2;

    return Row(
      children: [
        _StepBadge(
          step: '1',
          label: 'Verify OTP',
          isActive: !isStep2,
          isCompleted: isStep2,
        ),
        Expanded(
          child: Container(
            height: 2,
            margin: const EdgeInsets.symmetric(horizontal: AppSizes.sm),
            color: isStep2 ? AppColors.success : theme.dividerColor,
          ),
        ),
        _StepBadge(
          step: '2',
          label: 'New Password',
          isActive: isStep2,
          isCompleted: false,
        ),
      ],
    );
  }
}

class _StepBadge extends StatelessWidget {
  const _StepBadge({
    required this.step,
    required this.label,
    required this.isActive,
    required this.isCompleted,
  });

  final String step;
  final String label;
  final bool isActive;
  final bool isCompleted;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final badgeColor = isCompleted
        ? AppColors.success
        : isActive
            ? AppColors.primary
            : theme.dividerColor;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 24,
          height: 24,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: badgeColor,
            shape: BoxShape.circle,
          ),
          child: isCompleted
              ? const Icon(Icons.check_rounded, size: 14, color: Colors.white)
              : Text(
                  step,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: isActive ? Colors.white : AppColors.textSecondary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
        ),
        const SizedBox(width: AppSizes.xs),
        Text(
          label,
          style: theme.textTheme.labelMedium?.copyWith(
            fontWeight:
                isActive || isCompleted ? FontWeight.w700 : FontWeight.w500,
            color: isCompleted
                ? AppColors.success
                : isActive
                    ? AppColors.primary
                    : AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}
