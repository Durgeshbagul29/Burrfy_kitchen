import 'package:flutter/material.dart';

import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';

const logoColors = <Color>[
  AppColors.primary,
  AppColors.secondary,
  AppColors.info,
  Color(0xFF8E44AD),
  AppColors.textPrimary,
];

const coverGradients = <List<Color>>[
  [AppColors.primary, AppColors.primaryDark],
  [AppColors.secondary, Color(0xFF006B45)],
  [AppColors.info, Color(0xFF1E4E8C)],
  [Color(0xFF8E44AD), Color(0xFF5B2C6F)],
  [Color(0xFF3A3A3A), AppColors.textPrimary],
];

class LogoAvatar extends StatelessWidget {
  const LogoAvatar(
      {super.key,
      required this.variant,
      this.size = AppSizes.imgMd + AppSizes.sm});

  final int variant;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: logoColors[variant % logoColors.length],
        shape: BoxShape.circle,
        border: Border.all(
            color: Theme.of(context).cardColor, width: AppSizes.xs),
      ),
      child: Icon(Icons.soup_kitchen_rounded, color: Colors.white, size: size * 0.45),
    );
  }
}

class CoverBanner extends StatelessWidget {
  const CoverBanner(
      {super.key,
      required this.variant,
      this.height = AppSizes.imgXl - AppSizes.sm});

  final int variant;
  final double height;

  @override
  Widget build(BuildContext context) {
    final g = coverGradients[variant % coverGradients.length];
    return Container(
      height: height,
      decoration: BoxDecoration(
        gradient: LinearGradient(
            colors: g, begin: Alignment.topLeft, end: Alignment.bottomRight),
      ),
      child: Align(
        alignment: Alignment.centerRight,
        child: Padding(
          padding: const EdgeInsets.only(right: AppSizes.lg),
          child: Icon(Icons.ramen_dining_rounded,
              size: height * 0.7, color: Colors.white.withValues(alpha: 0.18)),
        ),
      ),
    );
  }
}
