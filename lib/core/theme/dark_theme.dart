import 'package:flutter/material.dart';

import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import 'app_theme.dart';

ThemeData buildDarkTheme() => AppTheme.build(
      brightness: Brightness.dark,
      background: AppColors.darkBackground,
      card: AppColors.darkCard,
      text: AppColors.darkText,
      border: AppColors.darkBorder,
    );
