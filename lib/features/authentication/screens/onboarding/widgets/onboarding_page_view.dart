import 'package:flutter/material.dart';

import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';

class OnboardingPageView extends StatelessWidget {
  const OnboardingPageView({
    super.key,
    required this.icon,
    required this.badgeIcon,
    required this.accentColor,
    required this.title,
    required this.subTitle,
  });

  final IconData icon;
  final IconData badgeIcon;
  final Color accentColor;
  final String title;
  final String subTitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final size = MediaQuery.sizeOf(context);
    final visualSize = (size.width * 0.56).clamp(AppSizes.imgXl, AppSizes.imgXXl);

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: AppSizes.imgLg),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSizes.authFormMaxWidth),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                width: visualSize,
                height: visualSize,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: visualSize,
                      height: visualSize,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: accentColor.withValues(alpha: 0.08),
                      ),
                    ),
                    Container(
                      width: visualSize * 0.76,
                      height: visualSize * 0.76,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: accentColor.withValues(alpha: 0.14),
                      ),
                    ),
                    Container(
                      width: visualSize * 0.52,
                      height: visualSize * 0.52,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: accentColor,
                        boxShadow: [
                          BoxShadow(
                            color: accentColor.withValues(alpha: 0.28),
                            blurRadius: AppSizes.lg,
                            offset: const Offset(0, AppSizes.sm),
                          ),
                        ],
                      ),
                      child: Icon(
                        icon,
                        size: visualSize * 0.26,
                        color: Colors.white,
                      ),
                    ),
                    Positioned(
                      right: visualSize * 0.12,
                      top: visualSize * 0.14,
                      child: Container(
                        padding: const EdgeInsets.all(AppSizes.sm),
                        decoration: BoxDecoration(
                          color: theme.cardColor,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: accentColor.withValues(alpha: 0.25),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.08),
                              blurRadius: AppSizes.sm,
                              offset: const Offset(0, AppSizes.xs),
                            ),
                          ],
                        ),
                        child: Icon(
                          badgeIcon,
                          size: AppSizes.iconMd,
                          color: accentColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSizes.spaceBtwSections),
              Text(
                title,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSizes.spaceBtwItems),
              Text(
                subTitle,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: AppColors.textSecondary,
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
