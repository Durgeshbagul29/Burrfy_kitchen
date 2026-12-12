import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';

enum AppButtonType { primary, success, danger, outlined, dangerOutlined, neutral, text }

class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.type = AppButtonType.primary,
    this.icon,
    this.isLoading = false,
    this.expand = false,
    this.compact = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonType type;
  final IconData? icon;
  final bool isLoading;
  final bool expand;
  final bool compact;

  Color get _color => switch (type) {
        AppButtonType.primary => AppColors.primary,
        AppButtonType.success => AppColors.success,
        AppButtonType.danger => AppColors.error,
        AppButtonType.outlined => AppColors.primary,
        AppButtonType.dangerOutlined => AppColors.error,
        AppButtonType.neutral => AppColors.textSecondary,
        AppButtonType.text => AppColors.primary,
      };

  bool get _filled =>
      type == AppButtonType.primary ||
      type == AppButtonType.success ||
      type == AppButtonType.danger;

  @override
  Widget build(BuildContext context) {
    final fg = _filled ? Colors.white : _color;
    final pad = EdgeInsets.symmetric(
        horizontal: compact
            ? AppSizes.borderRadiusXl
            : AppSizes.md + AppSizes.xs,
        vertical: compact
            ? AppSizes.sm + AppSizes.xs
            : AppSizes.borderRadiusXl);
    final shape = RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSizes.buttonRadius));
    final textStyle = GoogleFonts.outfit(
        fontSize: AppSizes.fontSizeSm, fontWeight: FontWeight.w600);
    final child = isLoading
        ? SizedBox(
            width: AppSizes.fontSizeLg,
            height: AppSizes.fontSizeLg,
            child: CircularProgressIndicator(
                strokeWidth: AppSizes.cardElevation, color: fg))
        : Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, size: AppSizes.fontSizeLg),
                const SizedBox(width: AppSizes.sm)
              ],
              Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
            ],
          );
    final cb = isLoading ? null : onPressed;

    final Widget button;
    if (_filled) {
      button = FilledButton(
        onPressed: cb,
        style: FilledButton.styleFrom(
          backgroundColor: _color,
          foregroundColor: Colors.white,
          padding: pad,
          shape: shape,
          textStyle: textStyle,
        ),
        child: child,
      );
    } else if (type == AppButtonType.text) {
      button = TextButton(
        onPressed: cb,
        style: TextButton.styleFrom(
            foregroundColor: _color, padding: pad, shape: shape, textStyle: textStyle),
        child: child,
      );
    } else {
      button = OutlinedButton(
        onPressed: cb,
        style: OutlinedButton.styleFrom(
          foregroundColor: _color,
          side: BorderSide(
              color: type == AppButtonType.neutral
                  ? Theme.of(context).dividerColor
                  : _color),
          padding: pad,
          shape: shape,
          textStyle: textStyle,
        ),
        child: child,
      );
    }
    return expand ? SizedBox(width: double.infinity, child: button) : button;
  }
}
