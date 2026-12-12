import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/utils/formatters/date_formatter.dart';
import 'package:burrfy_kitchen/core/utils/helpers/responsive_helper.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../../core/widgets/app_text_field.dart';
import '../controllers/profile_controller.dart';
import '../models/restaurant_profile.dart';
import '../widgets/image_picker_sheet.dart';
import '../widgets/profile_visuals.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _c = Get.find<ProfileController>();
  late final RestaurantProfile _p = _c.profile.value;

  late final _name = TextEditingController(text: _p.name);
  late final _owner = TextEditingController(text: _p.ownerName);
  late final _phone = TextEditingController(text: _p.phone);
  late final _email = TextEditingController(text: _p.email);
  late final _address = TextEditingController(text: _p.address);

  late TimeOfDay _open = _p.openTime;
  late TimeOfDay _close = _p.closeTime;
  late final Set<int> _days = _p.workingDays.toSet();
  late double _prep = _p.avgPrepMinutes.toDouble();
  late int _logo = _p.logoVariant;
  late int _cover = _p.coverVariant;

  @override
  void dispose() {
    for (final t in [_name, _owner, _phone, _email, _address]) {
      t.dispose();
    }
    super.dispose();
  }

  Future<void> _pickTime(bool isOpen) async {
    final picked = await showTimePicker(
        context: context, initialTime: isOpen ? _open : _close);
    if (picked == null) return;
    setState(() => isOpen ? _open = picked : _close = picked);
  }

  Future<void> _pickImage(bool logo) async {
    if (!await ImagePickerSheet.show(context, logo ? 'Change logo' : 'Change cover image')) {
      return;
    }
    setState(() {
      if (logo) {
        _logo = (_logo + 1) % logoColors.length;
      } else {
        _cover = (_cover + 1) % coverGradients.length;
      }
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final openMin = _open.hour * 60 + _open.minute;
    final closeMin = _close.hour * 60 + _close.minute;
    if (closeMin <= openMin) {
      AppSnackbar.error('Invalid hours', 'Closing time must be after opening time.');
      return;
    }
    if (_days.isEmpty) {
      AppSnackbar.error('Working days', 'Select at least one working day.');
      return;
    }
    final ok = await _c.saveProfile(_p.copyWith(
      name: _name.text.trim(),
      ownerName: _owner.text.trim(),
      phone: _phone.text.trim(),
      email: _email.text.trim(),
      address: _address.text.trim(),
      openTime: _open,
      closeTime: _close,
      workingDays: (_days.toList()..sort()),
      avgPrepMinutes: _prep.round(),
      logoVariant: _logo,
      coverVariant: _cover,
    ));
    if (ok && mounted) Navigator.of(context).pop();
  }

  String? _required(String? v, String label) =>
      (v == null || v.trim().isEmpty) ? '$label is required' : null;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Profile')),
      body: SafeArea(
        top: false,
        child: ContentContainer(
        maxWidth: AppSizes.imgXXl * 4,
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppSection(
                title: 'Branding',
                icon: Icons.image_outlined,
                child: Row(
                  children: [
                    LogoAvatar(variant: _logo, size: AppSizes.xl * 2),
                    const SizedBox(width: AppSizes.sm + AppSizes.xs),
                    Expanded(
                      child: Wrap(
                        spacing: AppSizes.sm,
                        runSpacing: AppSizes.sm,
                        children: [
                          AppButton(
                              label: 'Change logo',
                              type: AppButtonType.outlined,
                              compact: true,
                              onPressed: () => _pickImage(true)),
                          AppButton(
                              label: 'Change cover',
                              type: AppButtonType.outlined,
                              compact: true,
                              onPressed: () => _pickImage(false)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSizes.md),
              AppSection(
                title: 'Restaurant Details',
                icon: Icons.storefront_rounded,
                child: Column(
                  children: [
                    AppTextField(
                        label: 'Restaurant name',
                        controller: _name,
                        validator: (v) => _required(v, 'Restaurant name')),
                    const SizedBox(height: AppSizes.borderRadiusXl),
                    AppTextField(
                        label: 'Owner name',
                        controller: _owner,
                        validator: (v) => _required(v, 'Owner name')),
                    const SizedBox(height: AppSizes.borderRadiusXl),
                    AppTextField(
                      label: 'Contact number',
                      controller: _phone,
                      keyboardType: TextInputType.phone,
                      validator: (v) {
                        final digits = (v ?? '').replaceAll(RegExp(r'[\s\-+]'), '');
                        final ok = RegExp(r'^(91)?[6-9]\d{9}$').hasMatch(digits);
                        return ok ? null : 'Enter a valid Indian mobile number';
                      },
                    ),
                    const SizedBox(height: AppSizes.borderRadiusXl),
                    AppTextField(
                      label: 'Email address',
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                      validator: (v) => RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                              .hasMatch((v ?? '').trim())
                          ? null
                          : 'Enter a valid email address',
                    ),
                    const SizedBox(height: AppSizes.borderRadiusXl),
                    AppTextField(
                      label: 'Restaurant address',
                      controller: _address,
                      maxLines: 3,
                      validator: (v) => (v == null || v.trim().length < 10)
                          ? 'Enter the full address'
                          : null,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSizes.md),
              AppSection(
                title: 'Hours & Availability',
                icon: Icons.schedule_rounded,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(child: _timeField('Opening time', _open, () => _pickTime(true))),
                        const SizedBox(width: AppSizes.sm + AppSizes.xs),
                        Expanded(child: _timeField('Closing time', _close, () => _pickTime(false))),
                      ],
                    ),
                    const SizedBox(height: AppSizes.md),
                    Text('Working days',
                        style: theme.textTheme.labelLarge
                            ?.copyWith(fontWeight: FontWeight.w600)),
                    const SizedBox(height: AppSizes.sm),
                    Wrap(
                      spacing: AppSizes.sm,
                      runSpacing: AppSizes.sm,
                      children: [
                        for (var d = 1; d <= 7; d++)
                          FilterChip(
                            label: Text(RestaurantProfile.dayLabels[d - 1]),
                            selected: _days.contains(d),
                            selectedColor: AppColors.primary.withValues(alpha: 0.18),
                            checkmarkColor: AppColors.primary,
                            onSelected: (v) =>
                                setState(() => v ? _days.add(d) : _days.remove(d)),
                          ),
                      ],
                    ),
                    const SizedBox(height: AppSizes.md),
                    Text('Average preparation time: ${_prep.round()} min',
                        style: theme.textTheme.labelLarge
                            ?.copyWith(fontWeight: FontWeight.w600)),
                    Slider(
                      value: _prep,
                      min: 10,
                      max: 60,
                      divisions: 10,
                      activeColor: AppColors.primary,
                      label: '${_prep.round()} min',
                      onChanged: (v) => setState(() => _prep = v),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSizes.md + AppSizes.xs),
              Obx(() => AppButton(
                    label: 'Save Changes',
                    icon: Icons.check_rounded,
                    expand: true,
                    isLoading: _c.isSaving.value,
                    onPressed: _save,
                  )),
            ],
          ),
        ),
      ),
      ),
    );
  }

  Widget _timeField(String label, TimeOfDay value, VoidCallback onTap) {
    return AppTextField(
      label: label,
      readOnly: true,
      onTap: onTap,
      controller: TextEditingController(text: DateFormatter.timeOfDay(value)),
      prefixIcon: Icons.access_time_rounded,
    );
  }
}
