import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import 'app_shimmer.dart';

/// Shared network image widget backed by [CachedNetworkImage] with consistent
/// shimmer loading, safe URL validation, fade transitions, and error fallback.
class AppCachedImage extends StatelessWidget {
  const AppCachedImage({
    super.key,
    required this.imageUrl,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius = 0,
    this.errorIcon = Icons.broken_image_outlined,
    this.placeholder,
    this.errorWidget,
    this.cacheKey,
    this.memCacheWidth,
    this.memCacheHeight,
    this.httpHeaders,
    this.fadeInDuration = const Duration(milliseconds: 220),
    this.fadeOutDuration = const Duration(milliseconds: 120),
  });

  final String? imageUrl;
  final double? width;
  final double? height;
  final BoxFit fit;
  final double borderRadius;
  final IconData errorIcon;
  final Widget? placeholder;
  final Widget? errorWidget;
  final String? cacheKey;
  final int? memCacheWidth;
  final int? memCacheHeight;
  final Map<String, String>? httpHeaders;
  final Duration fadeInDuration;
  final Duration fadeOutDuration;

  static bool hasValidUrl(String? url) {
    final cleaned = url?.trim();
    if (cleaned == null || cleaned.isEmpty || cleaned == 'null') return false;
    final uri = Uri.tryParse(cleaned);
    return uri != null &&
        (uri.scheme == 'http' || uri.scheme == 'https') &&
        uri.host.isNotEmpty;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cleanedUrl = imageUrl?.trim();

    final fallback = errorWidget ??
        Container(
          width: width,
          height: height,
          color: theme.dividerColor.withValues(alpha: 0.25),
          alignment: Alignment.center,
          child: Icon(
            errorIcon,
            color: AppColors.textSecondary,
          ),
        );

    final loading = placeholder ??
        AppShimmer(
          width: width ?? double.infinity,
          height: height ?? double.infinity,
          radius: borderRadius,
        );

    Widget child;
    if (!hasValidUrl(cleanedUrl)) {
      child = fallback;
    } else {
      child = CachedNetworkImage(
        imageUrl: cleanedUrl!,
        cacheKey: cacheKey,
        httpHeaders: httpHeaders,
        width: width,
        height: height,
        fit: fit,
        memCacheWidth: memCacheWidth,
        memCacheHeight: memCacheHeight,
        fadeInDuration: fadeInDuration,
        fadeOutDuration: fadeOutDuration,
        placeholder: (_, __) => loading,
        errorWidget: (_, __, ___) => fallback,
      );
    }

    if (borderRadius > 0) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: child,
      );
    }
    return child;
  }
}
