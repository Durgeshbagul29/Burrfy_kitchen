import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import 'app_theme.dart';

ThemeData buildDarkTheme() => AppTheme.build(
      brightness: Brightness.dark,
      background: AppColors.darkBackground,
      card: AppColors.darkCard,
      text: AppColors.darkText,
      border: AppColors.darkBorder,
    );
