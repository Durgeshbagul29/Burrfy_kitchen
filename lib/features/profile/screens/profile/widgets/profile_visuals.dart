import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/widgets/app_shimmer.dart';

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
  const LogoAvatar({
    super.key,
    required this.variant,
    this.imageUrl,
    this.size = AppSizes.imgMd + AppSizes.sm,
  });

  final int variant;
  final String? imageUrl;
  final double size;

  @override
  Widget build(BuildContext context) {
    final hasImage = imageUrl != null && imageUrl!.trim().isNotEmpty;
    final bgColor = logoColors[variant % logoColors.length];
    final fallback = ColoredBox(
      color: bgColor,
      child: Center(
        child: Icon(
          Icons.soup_kitchen_rounded,
          color: Colors.white,
          size: size * 0.45,
        ),
      ),
    );

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: bgColor,
        shape: BoxShape.circle,
        border: Border.all(
          color: Theme.of(context).cardColor,
          width: AppSizes.xs,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.10),
            blurRadius: AppSizes.sm,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipOval(
        child: hasImage
            ? CachedNetworkImage(
                imageUrl: imageUrl!,
                width: size,
                height: size,
                fit: BoxFit.cover,
                placeholder: (_, __) => AppShimmer(
                  height: size,
                  width: size,
                  radius: size / 2,
                ),
                errorWidget: (_, __, ___) => fallback,
              )
            : fallback,
      ),
    );
  }
}

class CoverBanner extends StatelessWidget {
  const CoverBanner({
    super.key,
    required this.variant,
    this.imageUrl,
    this.aspectRatio = 2 / 1,
  });

  final int variant;
  final String? imageUrl;
  final double aspectRatio;

  @override
  Widget build(BuildContext context) {
    final g = coverGradients[variant % coverGradients.length];
    final hasImage = imageUrl != null && imageUrl!.trim().isNotEmpty;

    final fallback = Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: g,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Align(
        alignment: Alignment.centerRight,
        child: Padding(
          padding: const EdgeInsets.only(right: AppSizes.lg),
          child: Icon(
            Icons.ramen_dining_rounded,
            size: AppSizes.imgLg * 0.85,
            color: Colors.white.withValues(alpha: 0.18),
          ),
        ),
      ),
    );

    return AspectRatio(
      aspectRatio: aspectRatio,
      child: hasImage
          ? Stack(
              fit: StackFit.expand,
              children: [
                CachedNetworkImage(
                  imageUrl: imageUrl!,
                  fit: BoxFit.cover,
                  placeholder: (_, __) => const AppShimmer(
                    height: double.infinity,
                    width: double.infinity,
                    radius: 0,
                  ),
                  errorWidget: (_, __, ___) => fallback,
                ),
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.black.withValues(alpha: 0.08),
                        Colors.transparent,
                        Colors.black.withValues(alpha: 0.28),
                      ],
                    ),
                  ),
                ),
              ],
            )
          : fallback,
    );
  }
}
