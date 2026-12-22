import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/widgets/app_button.dart';
import 'package:burrfy_kitchen/core/widgets/app_confirmation_dialog.dart';
import 'package:burrfy_kitchen/core/widgets/app_snackbar.dart';
import 'package:burrfy_kitchen/core/widgets/app_text_field.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../../controllers/tiffin_controller.dart';
import '../../../models/tiffin_plan_model.dart';
import '../../../models/tiffin_plan_request.dart';

class TiffinPlanFormSheet extends StatefulWidget {
  const TiffinPlanFormSheet({
    super.key,
    required this.controller,
    this.existing,
  });

  final TiffinController controller;
  final TiffinPlanModel? existing;

  static Future<bool?> show(
    BuildContext context, {
    required TiffinController controller,
    TiffinPlanModel? existing,
  }) {
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSizes.borderRadiusXl),
        ),
      ),
      builder: (_) => TiffinPlanFormSheet(
        controller: controller,
        existing: existing,
      ),
    );
  }

  @override
  State<TiffinPlanFormSheet> createState() => _TiffinPlanFormSheetState();
}

class _TiffinPlanFormSheetState extends State<TiffinPlanFormSheet> {
  static const int _maxImageBytes = 2 * 1024 * 1024; // 2MB per Postman spec
  static const List<String> _allowedExtensions = ['jpg', 'jpeg', 'png'];

  final _formKey = GlobalKey<FormState>();
  final _picker = ImagePicker();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _priceCtrl;
  late final TextEditingController _descCtrl;
  final Map<int, TextEditingController> _pauseCtrls = {};

  String? _selectedImagePath;

  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _nameCtrl = TextEditingController(text: e?.name ?? '');
    _priceCtrl = TextEditingController(
      text: e != null
          ? e.price
              .toStringAsFixed(e.price == e.price.roundToDouble() ? 0 : 2)
          : '',
    );
    _descCtrl = TextEditingController(text: e?.description ?? '');

    for (final d in widget.controller.durations) {
      final existingVal = e?.maxPauseDays[d.id.toString()];
      _pauseCtrls[d.id] = TextEditingController(
        text: existingVal != null ? existingVal.toString() : '0',
      );
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _priceCtrl.dispose();
    _descCtrl.dispose();
    for (final c in _pauseCtrls.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pickImageSource() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSizes.md,
            0,
            AppSizes.md,
            AppSizes.md,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(
                  left: AppSizes.sm,
                  bottom: AppSizes.sm,
                ),
                child: Text(
                  'Plan image (JPG/PNG, max 2MB)',
                  style: Theme.of(ctx).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.photo_camera_outlined),
                title: const Text('Take a photo'),
                onTap: () => Navigator.of(ctx).pop(ImageSource.camera),
              ),
              ListTile(
                leading: const Icon(Icons.photo_library_outlined),
                title: const Text('Choose from gallery'),
                onTap: () => Navigator.of(ctx).pop(ImageSource.gallery),
              ),
            ],
          ),
        ),
      ),
    );
    if (source == null || !mounted) return;

    final granted = await _ensurePermission(source);
    if (!granted || !mounted) return;

    try {
      final file = await _picker.pickImage(
        source: source,
        maxWidth: 1200,
        maxHeight: 1200,
        imageQuality: 85,
      );
      if (file == null || !mounted) return;

      final ext = file.path.split('.').last.toLowerCase();
      if (!_allowedExtensions.contains(ext)) {
        AppSnackbar.error(
          'Unsupported format',
          'Please select a JPG, JPEG, or PNG image.',
        );
        return;
      }

      final bytes = await file.length();
      if (bytes > _maxImageBytes) {
        AppSnackbar.error(
          'Image too large',
          'Please choose an image smaller than 2MB.',
        );
        return;
      }

      setState(() => _selectedImagePath = file.path);
    } catch (_) {
      AppSnackbar.error(
        'Could not pick image',
        'Please check camera/gallery permissions and try again.',
      );
    }
  }

  Future<bool> _ensurePermission(ImageSource source) async {
    Permission permission;
    String label;

    if (source == ImageSource.camera) {
      permission = Permission.camera;
      label = 'Camera';
    } else if (Platform.isAndroid) {
      final androidInfo = await DeviceInfoPlugin().androidInfo;
      permission = androidInfo.version.sdkInt >= 33
          ? Permission.photos
          : Permission.storage;
      label = 'Gallery / Photos';
    } else {
      permission = Permission.photos;
      label = 'Photos';
    }

    var status = await permission.status;
    if (status.isGranted || status.isLimited) return true;

    status = await permission.request();
    if (status.isGranted || status.isLimited) return true;

    if (status.isPermanentlyDenied) {
      final open = await AppConfirmationDialog.show(
        title: '$label permission required',
        message:
            'Please allow $label access in app settings to select a tiffin plan image.',
        confirmText: 'Open Settings',
      );
      if (open) await openAppSettings();
      return false;
    }

    AppSnackbar.error(
      'Permission denied',
      'Please allow $label permission to pick an image.',
    );
    return false;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final price = double.tryParse(_priceCtrl.text.trim()) ?? 0;
    final pauseMap = <String, int>{};
    _pauseCtrls.forEach((id, ctrl) {
      final val = int.tryParse(ctrl.text.trim()) ?? 0;
      pauseMap[id.toString()] = val < 0 ? 0 : val;
    });

    final request = TiffinPlanRequest(
      name: _nameCtrl.text.trim(),
      price: price,
      description: _descCtrl.text.trim(),
      maxPauseDays: pauseMap,
      imagePath: _selectedImagePath,
    );

    final ok = _isEdit
        ? await widget.controller.updatePlan(widget.existing!.id, request)
        : await widget.controller.createPlan(request);

    if (ok && mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final mediaQuery = MediaQuery.of(context);
    final bottomInset = mediaQuery.viewInsets.bottom;
    final existingImageUrl = widget.existing?.image;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: mediaQuery.size.height * 0.9),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.fromLTRB(
              AppSizes.lg,
              AppSizes.sm + AppSizes.xs,
              AppSizes.lg,
              AppSizes.lg,
            ),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: AppSizes.sm),
                      decoration: BoxDecoration(
                        color: theme.dividerColor,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          _isEdit ? 'Edit Tiffin Plan' : 'Create Tiffin Plan',
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ],
                  ),
                  Text(
                    _isEdit
                        ? 'Updating an approved plan resets approval status until reviewed.'
                        : 'New plans start as pending until approved by admin.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppSizes.md),
                  _ImageSelector(
                    selectedPath: _selectedImagePath,
                    existingUrl: existingImageUrl,
                    onPick: _pickImageSource,
                    onClear: () => setState(() => _selectedImagePath = null),
                  ),
                  const SizedBox(height: AppSizes.md),
                  AppTextField(
                    controller: _nameCtrl,
                    label: 'Plan name',
                    hint: 'e.g. Homestyle Lunch Tiffin',
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) {
                        return 'Name is required';
                      }
                      if (v.trim().length > 100) return 'Max 100 characters';
                      return null;
                    },
                  ),
                  const SizedBox(height: AppSizes.md),
                  AppTextField(
                    controller: _priceCtrl,
                    label: 'Price (₹)',
                    hint: 'e.g. 1500',
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    validator: (v) {
                      final n = double.tryParse(v?.trim() ?? '');
                      if (n == null || n <= 0) return 'Enter a valid price';
                      return null;
                    },
                  ),
                  const SizedBox(height: AppSizes.md),
                  AppTextField(
                    controller: _descCtrl,
                    label: 'Description',
                    hint:
                        'Daily freshly cooked meal with 4 rotis, dal, sabzi, rice.',
                    maxLines: 3,
                    validator: (v) => v == null || v.trim().isEmpty
                        ? 'Description is required'
                        : null,
                  ),
                  if (widget.controller.durations.isNotEmpty) ...[
                    const SizedBox(height: AppSizes.md),
                    Text(
                      'Max Pause Days per Duration',
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: AppSizes.sm),
                    for (final d in widget.controller.durations)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSizes.sm),
                        child: AppTextField(
                          controller: _pauseCtrls[d.id],
                          label: '${d.name} (${d.days}d)',
                          hint: '0',
                          keyboardType: TextInputType.number,
                          validator: (v) {
                            final n = int.tryParse(v?.trim() ?? '');
                            if (n == null || n < 0) return 'Enter 0 or more';
                            return null;
                          },
                        ),
                      ),
                  ],
                  const SizedBox(height: AppSizes.md),
                  Obx(
                    () => AppButton(
                      label: _isEdit ? 'Save Changes' : 'Create Plan',
                      icon: _isEdit ? Icons.save_rounded : Icons.add_rounded,
                      isLoading: widget.controller.isPlanSaving.value,
                      onPressed: _submit,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ImageSelector extends StatelessWidget {
  const _ImageSelector({
    required this.selectedPath,
    required this.existingUrl,
    required this.onPick,
    required this.onClear,
  });

  final String? selectedPath;
  final String? existingUrl;
  final VoidCallback onPick;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasLocal = selectedPath != null && selectedPath!.isNotEmpty;
    final hasRemote = existingUrl != null && existingUrl!.trim().isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Plan Image (optional)',
          style: theme.textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: AppSizes.sm),
        InkWell(
          borderRadius: BorderRadius.circular(AppSizes.cardRadiusMd),
          onTap: onPick,
          child: Container(
            height: 150,
            width: double.infinity,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: theme.dividerColor.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(AppSizes.cardRadiusMd),
              border: Border.all(
                color: theme.dividerColor.withValues(alpha: 0.6),
              ),
            ),
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (hasLocal)
                  Image.file(File(selectedPath!), fit: BoxFit.cover)
                else if (hasRemote)
                  CachedNetworkImage(
                    imageUrl: existingUrl!,
                    fit: BoxFit.cover,
                    placeholder: (_, __) => const Center(
                      child: CircularProgressIndicator(
                        strokeWidth: 2.2,
                        color: AppColors.primary,
                      ),
                    ),
                    errorWidget: (_, __, ___) => _placeholder(theme),
                  )
                else
                  _placeholder(theme),
                Positioned(
                  right: AppSizes.sm,
                  bottom: AppSizes.sm,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (hasLocal) ...[
                        FilledButton.tonalIcon(
                          onPressed: onClear,
                          icon: const Icon(Icons.close_rounded, size: 16),
                          label: const Text('Remove'),
                        ),
                        const SizedBox(width: AppSizes.xs),
                      ],
                      FilledButton.icon(
                        onPressed: onPick,
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                        ),
                        icon: const Icon(
                          Icons.add_photo_alternate_outlined,
                          size: 16,
                        ),
                        label: Text(
                          hasLocal || hasRemote ? 'Change' : 'Upload',
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _placeholder(ThemeData theme) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.image_outlined,
            size: 36,
            color: AppColors.textSecondary,
          ),
          const SizedBox(height: AppSizes.xs),
          Text(
            'Tap to upload JPG or PNG (max 2MB)',
            style: theme.textTheme.bodySmall?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
