import 'package:flutter/material.dart';

import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import 'app_theme.dart';

ThemeData buildLightTheme() => AppTheme.build(
      brightness: Brightness.light,
      background: AppColors.background,
      card: AppColors.card,
      text: AppColors.textPrimary,
      border: AppColors.border,
    );
