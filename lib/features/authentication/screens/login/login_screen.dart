import 'package:flutter/material.dart';

import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/widgets/app_system_ui_overlay.dart';
import 'widgets/login_form.dart';
import 'widgets/login_header.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return AppSystemUiOverlay(
      statusBarColor: Colors.transparent,
      navigationBarColor: theme.cardColor,
      child: Scaffold(
        backgroundColor: theme.cardColor,
        body: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppColors.primary.withValues(alpha: isDark ? 0.18 : 0.12),
                AppColors.primary.withValues(alpha: isDark ? 0.06 : 0.04),
                theme.cardColor,
              ],
              stops: const [0.0, 0.35, 0.7],
            ),
          ),
          child: CustomScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            slivers: [
              const SliverToBoxAdapter(
                child: LoginHeader(),
              ),
              SliverFillRemaining(
                hasScrollBody: false,
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: theme.cardColor,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(AppSizes.cardRadiusLg * 1.75),
                    ),
                    border: Border(
                      top: BorderSide(color: theme.dividerColor),
                    ),
                  ),
                  child: SafeArea(
                    top: false,
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxWidth: AppSizes.authFormMaxWidth,
                        ),
                        child: const Padding(
                          padding: EdgeInsets.fromLTRB(
                            AppSizes.lg,
                            AppSizes.xl,
                            AppSizes.lg,
                            AppSizes.lg,
                          ),
                          child: LoginForm(),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
