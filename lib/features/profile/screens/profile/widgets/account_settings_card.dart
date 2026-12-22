import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/widgets/app_button.dart';
import 'package:burrfy_kitchen/core/widgets/app_card.dart';
import 'package:burrfy_kitchen/core/widgets/app_text_field.dart';
import '../../../controllers/profile_controller.dart';

class AccountSettingsCard extends GetView<ProfileController> {
  const AccountSettingsCard({super.key});

  @override
  Widget build(BuildContext context) {
    return AppSection(
      title: 'Account Settings',
      icon: Icons.settings_outlined,
      child: Column(
        children: [
          _tile(Icons.lock_outline_rounded, 'Change Password',
              onTap: () => Get.dialog(const _ChangePasswordDialog())),
          const Divider(height: 1),
          Obx(() => _tile(Icons.palette_outlined, 'Theme Preference',
              trailing: Text(_themeLabel(controller.themeMode.value),
                  style: const TextStyle(color: AppColors.textSecondary)),
              onTap: () => Get.dialog(const _ThemeDialog()))),
          const Divider(height: 1),
          _tile(Icons.logout_rounded, 'Logout',
              color: AppColors.error, onTap: controller.logout),
        ],
      ),
    );
  }

  static String _themeLabel(ThemeMode m) => switch (m) {
        ThemeMode.light => 'Light',
        ThemeMode.dark => 'Dark',
        ThemeMode.system => 'System',
      };

  Widget _tile(IconData icon, String title,
      {required VoidCallback onTap, Widget? trailing, Color? color}) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: color ?? AppColors.primary),
      title: Text(title,
          style: TextStyle(fontWeight: FontWeight.w600, color: color)),
      trailing: trailing ??
          const Icon(Icons.chevron_right_rounded, color: AppColors.textSecondary),
      onTap: onTap,
    );
  }
}

class _ThemeDialog extends GetView<ProfileController> {
  const _ThemeDialog();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(
            maxWidth: AppSizes.authFormMaxWidth - AppSizes.xl * 3),
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.lg),
          child: Obx(() => Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Theme Preference',
                      style: theme.textTheme.titleLarge
                          ?.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: AppSizes.sm + AppSizes.xs),
                  for (final m in ThemeMode.values)
                    InkWell(
                      borderRadius: BorderRadius.circular(AppSizes.cardRadiusSm),
                      onTap: () {
                        controller.setThemeMode(m);
                        Navigator.of(context).pop();
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            vertical: AppSizes.sm + AppSizes.xs),
                        child: Row(
                          children: [
                            Icon(
                              controller.themeMode.value == m
                                  ? Icons.radio_button_checked_rounded
                                  : Icons.radio_button_off_rounded,
                              color: controller.themeMode.value == m
                                  ? AppColors.primary
                                  : AppColors.textSecondary,
                            ),
                            const SizedBox(width: AppSizes.sm + AppSizes.xs),
                            Text(AccountSettingsCard._themeLabel(m),
                                style: theme.textTheme.bodyLarge),
                          ],
                        ),
                      ),
                    ),
                ],
              )),
        ),
      ),
    );
  }
}

class _ChangePasswordDialog extends GetView<ProfileController> {
  const _ChangePasswordDialog();

  @override
  Widget build(BuildContext context) => const _PasswordForm();
}

class _PasswordForm extends StatefulWidget {
  const _PasswordForm();

  @override
  State<_PasswordForm> createState() => _PasswordFormState();
}

class _PasswordFormState extends State<_PasswordForm> {
  final _formKey = GlobalKey<FormState>();
  final _current = TextEditingController();
  final _new = TextEditingController();
  final _confirm = TextEditingController();
  bool _hide = true;
  bool _busy = false;

  @override
  void dispose() {
    _current.dispose();
    _new.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _busy = true);
    await Get.find<ProfileController>().changePassword(_current.text, _new.text);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final eye = IconButton(
      icon: Icon(_hide ? Icons.visibility_off_outlined : Icons.visibility_outlined),
      onPressed: () => setState(() => _hide = !_hide),
    );
    return Dialog(
      child: ConstrainedBox(
        constraints:
            const BoxConstraints(maxWidth: AppSizes.imgXXl * 2 + AppSizes.lg),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSizes.lg),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Change Password',
                    style: theme.textTheme.titleLarge
                        ?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: AppSizes.md),
                AppTextField(
                  label: 'Current password',
                  controller: _current,
                  obscureText: _hide,
                  suffixIcon: eye,
                  validator: (v) =>
                      (v == null || v.isEmpty) ? 'Enter your current password' : null,
                ),
                const SizedBox(height: AppSizes.borderRadiusXl),
                AppTextField(
                  label: 'New password',
                  controller: _new,
                  obscureText: _hide,
                  validator: (v) {
                    if (v == null || v.length < 8) return 'Use at least 8 characters';
                    if (v == _current.text) return 'Must differ from current password';
                    return null;
                  },
                ),
                const SizedBox(height: AppSizes.borderRadiusXl),
                AppTextField(
                  label: 'Confirm new password',
                  controller: _confirm,
                  obscureText: _hide,
                  validator: (v) => v != _new.text ? 'Passwords do not match' : null,
                ),
                const SizedBox(height: AppSizes.md + AppSizes.xs),
                Row(
                  children: [
                    Expanded(
                      child: AppButton(
                        label: 'Cancel',
                        type: AppButtonType.neutral,
                        expand: true,
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ),
                    const SizedBox(width: AppSizes.sm + AppSizes.xs),
                    Expanded(
                      child: AppButton(
                        label: 'Update',
                        expand: true,
                        isLoading: _busy,
                        onPressed: _submit,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
