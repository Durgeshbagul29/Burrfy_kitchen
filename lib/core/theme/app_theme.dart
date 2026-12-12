import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';

class AppTheme {
  AppTheme._();

  static ThemeData build({
    required Brightness brightness,
    required Color background,
    required Color card,
    required Color text,
    required Color border,
  }) {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      brightness: brightness,
    ).copyWith(
      primary: AppColors.primary,
      onPrimary: Colors.white,
      secondary: AppColors.secondary,
      error: AppColors.error,
      surface: card,
    );
    final base = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
    );
    OutlineInputBorder outline(Color c, [double w = AppSizes.xs / 4]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSizes.inputFieldRadius),
          borderSide: BorderSide(color: c, width: w),
        );
    return base.copyWith(
      scaffoldBackgroundColor: background,
      cardColor: card,
      dividerColor: border,
      textTheme: GoogleFonts.outfitTextTheme(base.textTheme)
          .apply(bodyColor: text, displayColor: text),
      appBarTheme: AppBarTheme(
        backgroundColor: card,
        foregroundColor: text,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: GoogleFonts.outfit(
            fontSize: AppSizes.fontSizeLg, fontWeight: FontWeight.w600, color: text),
      ),
      actionIconTheme: ActionIconThemeData(
        backButtonIconBuilder: (BuildContext context) =>
            const Icon(Icons.arrow_back_ios_new_rounded),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: card,
        contentPadding: const EdgeInsets.symmetric(
            horizontal: AppSizes.borderRadiusXl,
            vertical: AppSizes.borderRadiusXl),
        hintStyle: GoogleFonts.outfit(color: AppColors.textSecondary),
        border: outline(border),
        enabledBorder: outline(border),
        focusedBorder: outline(AppColors.primary, AppSizes.cardElevation * 0.75),
        errorBorder: outline(AppColors.error),
        focusedErrorBorder:
            outline(AppColors.error, AppSizes.cardElevation * 0.75),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: card,
        elevation: AppSizes.sm,
        height: AppSizes.navBarHeight,
        indicatorColor: AppColors.primary.withValues(alpha: 0.14),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (s) => GoogleFonts.outfit(
            fontSize: AppSizes.fontSizeXs,
            fontWeight: s.contains(WidgetState.selected)
                ? FontWeight.w600
                : FontWeight.w500,
            color: s.contains(WidgetState.selected)
                ? AppColors.primary
                : AppColors.textSecondary,
          ),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (s) => IconThemeData(
            color: s.contains(WidgetState.selected)
                ? AppColors.primary
                : AppColors.textSecondary,
          ),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: card,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSizes.cardRadiusLg)),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: card,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
              top: Radius.circular(AppSizes.lg - AppSizes.xs)),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.all(Colors.white),
        trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? AppColors.success
              : AppColors.textSecondary.withValues(alpha: 0.5),
        ),
        trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: card,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSizes.borderRadiusLg)),
      ),
    );
  }
}
