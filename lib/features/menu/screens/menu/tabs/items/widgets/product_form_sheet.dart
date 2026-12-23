import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/widgets/app_button.dart';
import 'package:burrfy_kitchen/core/widgets/app_confirmation_dialog.dart';
import 'package:burrfy_kitchen/core/widgets/app_snackbar.dart';
import 'package:burrfy_kitchen/core/widgets/app_text_field.dart';
import '../../../../../controllers/menu_controller.dart';
import '../../../../../models/category_model.dart';
import '../../../../../models/product_model.dart';
import '../../../../../models/product_request.dart';
import '../../../../../models/product_variation.dart';
import '../../../../../models/translation_entry.dart';

class ProductFormSheet extends StatefulWidget {
  const ProductFormSheet({
    super.key,
    required this.controller,
    this.existing,
  });

  final KitchenMenuController controller;
  final ProductModel? existing;

  static Future<bool?> show(
    BuildContext context, {
    required KitchenMenuController controller,
    ProductModel? existing,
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
      builder: (_) => ProductFormSheet(
        controller: controller,
        existing: existing,
      ),
    );
  }

  @override
  State<ProductFormSheet> createState() => _ProductFormSheetState();
}

class _ProductFormSheetState extends State<ProductFormSheet> {
  static const int _maxImageBytes = 2 * 1024 * 1024;
  static const List<String> _allowedExtensions = ['jpg', 'jpeg', 'png'];

  final _formKey = GlobalKey<FormState>();
  final _picker = ImagePicker();

  late final TextEditingController _nameCtrl;
  late final TextEditingController _descCtrl;
  late final TextEditingController _priceCtrl;
  late final TextEditingController _qtyCtrl;
  late final TextEditingController _discountCtrl;
  late final TextEditingController _startCtrl;
  late final TextEditingController _endCtrl;

  int? _categoryId;
  int? _subCategoryId;
  List<CategoryModel> _subCategories = const [];
  String _discountType = 'percent';
  int _veg = 1;
  bool _active = true;
  final Set<int> _selectedAddonIds = {};
  final Set<int> _selectedAttrIds = {};
  final List<_VariationControllers> _variationRows = [];
  String? _selectedImagePath;

  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _nameCtrl = TextEditingController(text: e?.name ?? '');
    _descCtrl = TextEditingController(text: e?.description ?? '');
    _priceCtrl = TextEditingController(
      text: e != null ? _numStr(e.price) : '',
    );
    _qtyCtrl = TextEditingController(
      text: e?.foodQty != null ? '${e!.foodQty}' : '10',
    );
    _discountCtrl = TextEditingController(
      text: e != null ? _numStr(e.discount) : '0',
    );
    _startCtrl = TextEditingController(
      text: e?.availableTimeStarts ?? '09:00',
    );
    _endCtrl = TextEditingController(
      text: e?.availableTimeEnds ?? '22:00',
    );

    _categoryId = e?.categoryId ??
        (widget.controller.categories.isNotEmpty
            ? widget.controller.categories.first.id
            : null);
    _subCategoryId = e?.subCategoryId;
    _discountType = e?.discountType ?? 'percent';
    _veg = e?.veg ?? 1;
    _active = e?.isAvailable ?? true;
    _selectedAddonIds.addAll(e?.addonIds ?? const []);
    _selectedAttrIds.addAll(e?.attributeIds ?? const []);
    if (e != null) {
      for (final v in e.variations) {
        _variationRows.add(
          _VariationControllers(
            type: TextEditingController(text: v.type),
            price: TextEditingController(text: _numStr(v.price)),
          ),
        );
      }
    }

    if (_categoryId != null) {
      _loadSubCategories(_categoryId!, keepSelected: true);
    }
  }

  String _numStr(double v) =>
      v == v.roundToDouble() ? v.toInt().toString() : v.toStringAsFixed(2);

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    _priceCtrl.dispose();
    _qtyCtrl.dispose();
    _discountCtrl.dispose();
    _startCtrl.dispose();
    _endCtrl.dispose();
    for (final row in _variationRows) {
      row.dispose();
    }
    super.dispose();
  }

  Future<void> _loadSubCategories(int catId, {bool keepSelected = false}) async {
    final children = await widget.controller.fetchCategoryChildren(catId);
    if (!mounted) return;
    setState(() {
      _subCategories = children;
      if (!keepSelected ||
          !children.any((c) => c.id == _subCategoryId)) {
        _subCategoryId = null;
      }
    });
  }

  Future<void> _pickTime(TextEditingController ctrl) async {
    final parts = ctrl.text.split(':');
    final initial = TimeOfDay(
      hour: parts.isNotEmpty ? (int.tryParse(parts[0]) ?? 9) : 9,
      minute: parts.length > 1 ? (int.tryParse(parts[1]) ?? 0) : 0,
    );
    final picked = await showTimePicker(context: context, initialTime: initial);
    if (picked == null) return;
    final hh = picked.hour.toString().padLeft(2, '0');
    final mm = picked.minute.toString().padLeft(2, '0');
    ctrl.text = '$hh:$mm';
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
                  'Item image (JPG/PNG, max 2MB)',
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
      final info = await DeviceInfoPlugin().androidInfo;
      permission = info.version.sdkInt >= 33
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
            'Please allow $label access in app settings to select an item image.',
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
    if (_categoryId == null) {
      AppSnackbar.error('Category required', 'Please select a category.');
      return;
    }
    final price = double.tryParse(_priceCtrl.text.trim()) ?? 0;
    final discount = double.tryParse(_discountCtrl.text.trim()) ?? 0;
    if (_discountType == 'amount' && discount >= price) {
      AppSnackbar.error(
        'Invalid discount',
        'Discount must be strictly less than price.',
      );
      return;
    }
    if (_discountType == 'percent' && discount >= 100) {
      AppSnackbar.error(
        'Invalid discount',
        'Percentage discount must be less than 100%.',
      );
      return;
    }

    final variations = <ProductVariation>[];
    for (final row in _variationRows) {
      final type = row.type.text.trim();
      final p = double.tryParse(row.price.text.trim());
      if (type.isNotEmpty && p != null && p >= 0) {
        variations.add(ProductVariation(type: type, price: p));
      }
    }

    final req = ProductRequest(
      id: widget.existing?.id,
      categoryId: _categoryId!,
      subCategoryId: _subCategoryId,
      price: price,
      foodQty: int.tryParse(_qtyCtrl.text.trim()) ?? 1,
      discount: discount,
      discountType: _discountType,
      veg: _veg,
      availableTimeStarts: _startCtrl.text.trim(),
      availableTimeEnds: _endCtrl.text.trim(),
      status: _active ? 1 : 0,
      addonIds: _selectedAddonIds.toList(),
      attributeIds: _selectedAttrIds.toList(),
      variations: variations,
      translations: [
        TranslationEntry(
          locale: 'en',
          key: 'name',
          value: _nameCtrl.text.trim(),
        ),
        TranslationEntry(
          locale: 'en',
          key: 'description',
          value: _descCtrl.text.trim(),
        ),
      ],
      imagePath: _selectedImagePath,
    );

    final ok = _isEdit
        ? await widget.controller.updateProduct(widget.existing!.id, req)
        : await widget.controller.createProduct(req);
    if (ok && mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final mq = MediaQuery.of(context);

    return Padding(
      padding: EdgeInsets.only(bottom: mq.viewInsets.bottom),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: mq.size.height * 0.92),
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
                          _isEdit ? 'Edit Menu Item' : 'Create Menu Item',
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
                  const SizedBox(height: AppSizes.sm),
                  _ImageSelector(
                    selectedPath: _selectedImagePath,
                    existingUrl: widget.existing?.image,
                    onPick: _pickImageSource,
                    onClear: () => setState(() => _selectedImagePath = null),
                  ),
                  const SizedBox(height: AppSizes.md),
                  AppTextField(
                    controller: _nameCtrl,
                    label: 'Item name',
                    hint: 'e.g. Paneer Tikka',
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Name is required'
                        : null,
                  ),
                  const SizedBox(height: AppSizes.md),
                  AppTextField(
                    controller: _descCtrl,
                    label: 'Description',
                    hint: 'Charcoal grilled cottage cheese',
                    maxLines: 2,
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Description is required'
                        : null,
                  ),
                  const SizedBox(height: AppSizes.md),
                  Obx(() {
                    final cats = widget.controller.categories;
                    final validCatId = cats.any((c) => c.id == _categoryId)
                        ? _categoryId
                        : null;
                    return DropdownButtonFormField<int>(
                      initialValue: validCatId,
                      decoration: const InputDecoration(
                        labelText: 'Category',
                        border: OutlineInputBorder(),
                      ),
                      items: [
                        for (final c in cats)
                          DropdownMenuItem(value: c.id, child: Text(c.name)),
                      ],
                      onChanged: (v) {
                        setState(() => _categoryId = v);
                        if (v != null) _loadSubCategories(v);
                      },
                      validator: (v) => v == null ? 'Select a category' : null,
                    );
                  }),
                  if (_subCategories.isNotEmpty) ...[
                    const SizedBox(height: AppSizes.md),
                    DropdownButtonFormField<int?>(
                      initialValue: _subCategoryId,
                      decoration: const InputDecoration(
                        labelText: 'Sub-category (optional)',
                        border: OutlineInputBorder(),
                      ),
                      items: [
                        const DropdownMenuItem<int?>(
                          value: null,
                          child: Text('None'),
                        ),
                        for (final sc in _subCategories)
                          DropdownMenuItem<int?>(
                            value: sc.id,
                            child: Text(sc.name),
                          ),
                      ],
                      onChanged: (v) => setState(() => _subCategoryId = v),
                    ),
                  ],
                  const SizedBox(height: AppSizes.md),
                  Row(
                    children: [
                      Expanded(
                        child: AppTextField(
                          controller: _priceCtrl,
                          label: 'Price (₹)',
                          hint: '200',
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          validator: (v) {
                            final n = double.tryParse(v?.trim() ?? '');
                            if (n == null || n <= 0) return 'Invalid price';
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: AppSizes.sm),
                      Expanded(
                        child: AppTextField(
                          controller: _qtyCtrl,
                          label: 'Quantity',
                          hint: '15',
                          keyboardType: TextInputType.number,
                          validator: (v) {
                            final n = int.tryParse(v?.trim() ?? '');
                            if (n == null || n < 0) return 'Invalid qty';
                            return null;
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSizes.md),
                  Row(
                    children: [
                      Expanded(
                        child: AppTextField(
                          controller: _discountCtrl,
                          label: 'Discount',
                          hint: '0',
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          validator: (v) {
                            final n = double.tryParse(v?.trim() ?? '');
                            if (n == null || n < 0) return 'Invalid';
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: AppSizes.sm),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: _discountType,
                          decoration: const InputDecoration(
                            labelText: 'Type',
                            border: OutlineInputBorder(),
                          ),
                          items: const [
                            DropdownMenuItem(
                              value: 'percent',
                              child: Text('Percent (%)'),
                            ),
                            DropdownMenuItem(
                              value: 'amount',
                              child: Text('Amount (₹)'),
                            ),
                          ],
                          onChanged: (v) {
                            if (v != null) setState(() => _discountType = v);
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSizes.md),
                  Row(
                    children: [
                      Expanded(
                        child: AppTextField(
                          controller: _startCtrl,
                          label: 'Available from',
                          hint: '09:00',
                          readOnly: true,
                          onTap: () => _pickTime(_startCtrl),
                          suffixIcon: const Icon(Icons.access_time_rounded),
                        ),
                      ),
                      const SizedBox(width: AppSizes.sm),
                      Expanded(
                        child: AppTextField(
                          controller: _endCtrl,
                          label: 'Available until',
                          hint: '22:00',
                          readOnly: true,
                          onTap: () => _pickTime(_endCtrl),
                          suffixIcon: const Icon(Icons.access_time_rounded),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSizes.md),
                  Row(
                    children: [
                      Expanded(
                        child: SegmentedButton<int>(
                          segments: const [
                            ButtonSegment(
                              value: 1,
                              label: Text('Veg'),
                              icon: Icon(Icons.eco_outlined, size: 16),
                            ),
                            ButtonSegment(
                              value: 0,
                              label: Text('Non-Veg'),
                              icon: Icon(Icons.restaurant_outlined, size: 16),
                            ),
                          ],
                          selected: {_veg},
                          onSelectionChanged: (s) =>
                              setState(() => _veg = s.first),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSizes.xs),
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Active'),
                    subtitle: Text(
                      'Visible to customers for ordering.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    activeThumbColor: AppColors.primary,
                    value: _active,
                    onChanged: (v) => setState(() => _active = v),
                  ),
                  Obx(() {
                    final allAddons = widget.controller.addons;
                    if (allAddons.isEmpty) return const SizedBox.shrink();
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: AppSizes.sm),
                        Text(
                          'Add-ons',
                          style: theme.textTheme.labelLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: AppSizes.xs),
                        Wrap(
                          spacing: AppSizes.xs,
                          runSpacing: AppSizes.xs,
                          children: [
                            for (final a in allAddons)
                              FilterChip(
                                label: Text(a.name),
                                selected: _selectedAddonIds.contains(a.id),
                                onSelected: (sel) {
                                  setState(() {
                                    if (sel) {
                                      _selectedAddonIds.add(a.id);
                                    } else {
                                      _selectedAddonIds.remove(a.id);
                                    }
                                  });
                                },
                              ),
                          ],
                        ),
                      ],
                    );
                  }),
                  Obx(() {
                    final allAttrs = widget.controller.attributes;
                    if (allAttrs.isEmpty) return const SizedBox.shrink();
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: AppSizes.md),
                        Text(
                          'Attributes',
                          style: theme.textTheme.labelLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: AppSizes.xs),
                        Wrap(
                          spacing: AppSizes.xs,
                          runSpacing: AppSizes.xs,
                          children: [
                            for (final attr in allAttrs)
                              FilterChip(
                                label: Text(attr.name),
                                selected: _selectedAttrIds.contains(attr.id),
                                onSelected: (sel) {
                                  setState(() {
                                    if (sel) {
                                      _selectedAttrIds.add(attr.id);
                                    } else {
                                      _selectedAttrIds.remove(attr.id);
                                    }
                                  });
                                },
                              ),
                          ],
                        ),
                      ],
                    );
                  }),
                  const SizedBox(height: AppSizes.md),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Variations (optional)',
                          style: theme.textTheme.labelLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () {
                          setState(() {
                            _variationRows.add(
                              _VariationControllers(
                                type: TextEditingController(),
                                price: TextEditingController(),
                              ),
                            );
                          });
                        },
                        icon: const Icon(Icons.add_rounded, size: 18),
                        label: const Text('Add'),
                      ),
                    ],
                  ),
                  for (var i = 0; i < _variationRows.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSizes.sm),
                      child: Row(
                        children: [
                          Expanded(
                            flex: 3,
                            child: AppTextField(
                              controller: _variationRows[i].type,
                              label: 'Label',
                              hint: 'e.g. Regular',
                            ),
                          ),
                          const SizedBox(width: AppSizes.xs),
                          Expanded(
                            flex: 2,
                            child: AppTextField(
                              controller: _variationRows[i].price,
                              label: 'Price',
                              hint: '200',
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                decimal: true,
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: () {
                              setState(() {
                                _variationRows[i].dispose();
                                _variationRows.removeAt(i);
                              });
                            },
                            icon: const Icon(
                              Icons.remove_circle_outline_rounded,
                              color: AppColors.error,
                            ),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: AppSizes.md),
                  Obx(
                    () => AppButton(
                      label: _isEdit ? 'Save Changes' : 'Create Item',
                      icon: _isEdit ? Icons.save_rounded : Icons.add_rounded,
                      isLoading: widget.controller.isProductSaving.value,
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

class _VariationControllers {
  _VariationControllers({required this.type, required this.price});

  final TextEditingController type;
  final TextEditingController price;

  void dispose() {
    type.dispose();
    price.dispose();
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
          'Item Image (optional)',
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
