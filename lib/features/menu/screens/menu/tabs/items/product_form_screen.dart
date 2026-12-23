import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/widgets/app_button.dart';
import 'package:burrfy_kitchen/core/widgets/app_cached_image.dart';
import 'package:burrfy_kitchen/core/widgets/app_text_field.dart';
import '../../../../controllers/menu_controller.dart';
import '../../../../controllers/product_form_controller.dart';
import '../../../../models/product_model.dart';

class ProductFormScreen extends StatefulWidget {
  const ProductFormScreen({
    super.key,
    required this.controller,
    this.existing,
  });

  final KitchenMenuController controller;
  final ProductModel? existing;

  static Future<bool?> open(
    BuildContext context, {
    required KitchenMenuController controller,
    ProductModel? existing,
  }) {
    return Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => ProductFormScreen(
          controller: controller,
          existing: existing,
        ),
      ),
    );
  }

  @override
  State<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends State<ProductFormScreen> {
  late final String _tag;
  late final ProductFormController form;

  @override
  void initState() {
    super.initState();
    _tag = 'product_form_${widget.existing?.id ?? 'new'}_${hashCode}';
    form = Get.put(
      ProductFormController(
        menuController: widget.controller,
        existing: widget.existing,
      ),
      tag: _tag,
    );
  }

  @override
  void dispose() {
    if (Get.isRegistered<ProductFormController>(tag: _tag)) {
      Get.delete<ProductFormController>(tag: _tag);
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
    await form.pickImage(source);
  }

  Future<void> _handleSubmit() async {
    final ok = await form.submit();
    if (ok && mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final menu = widget.controller;

    return Obx(() {
      final saving = form.isSaving.value || menu.isProductSaving.value;

      return PopScope(
        canPop: !saving,
        child: AbsorbPointer(
          absorbing: saving,
          child: Scaffold(
            appBar: AppBar(
              title: Text(form.isEdit ? 'Edit Menu Item' : 'Create Menu Item'),
            ),
            body: Stack(
              children: [
                Column(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        keyboardDismissBehavior:
                            ScrollViewKeyboardDismissBehavior.onDrag,
                        padding: const EdgeInsets.all(AppSizes.lg),
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(
                              maxWidth: AppSizes.maxContentWidth,
                            ),
                            child: Form(
                              key: form.formKey,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Obx(
                                    () => _ImageSelector(
                                      selectedPath:
                                          form.selectedImagePath.value,
                                      existingUrl: widget.existing?.image,
                                      onPick: _pickImageSource,
                                      onClear: form.clearImage,
                                    ),
                                  ),
                                  const SizedBox(height: AppSizes.md),
                                  AppTextField(
                                    controller: form.nameCtrl,
                                    label: 'Item name',
                                    hint: 'e.g. Paneer Tikka',
                                    validator: (v) =>
                                        (v == null || v.trim().isEmpty)
                                            ? 'Name is required'
                                            : null,
                                  ),
                                  const SizedBox(height: AppSizes.md),
                                  AppTextField(
                                    controller: form.descCtrl,
                                    label: 'Description',
                                    hint: 'Charcoal grilled cottage cheese',
                                    maxLines: 3,
                                    validator: (v) =>
                                        (v == null || v.trim().isEmpty)
                                            ? 'Description is required'
                                            : null,
                                  ),
                                  const SizedBox(height: AppSizes.md),
                                  Obx(() {
                                    final cats = menu.categories;
                                    final validCatId = cats.any(
                                      (c) => c.id == form.categoryId.value,
                                    )
                                        ? form.categoryId.value
                                        : null;
                                    return DropdownButtonFormField<int>(
                                      initialValue: validCatId,
                                      decoration: const InputDecoration(
                                        labelText: 'Category',
                                        border: OutlineInputBorder(),
                                      ),
                                      items: [
                                        for (final c in cats)
                                          DropdownMenuItem(
                                            value: c.id,
                                            child: Text(c.name),
                                          ),
                                      ],
                                      onChanged: form.selectCategory,
                                      validator: (v) => v == null
                                          ? 'Select a category'
                                          : null,
                                    );
                                  }),
                                  Obx(() {
                                    final children = form.subCategories;
                                    if (children.isEmpty) {
                                      return const SizedBox.shrink();
                                    }
                                    return Padding(
                                      padding: const EdgeInsets.only(
                                        top: AppSizes.md,
                                      ),
                                      child: DropdownButtonFormField<int?>(
                                        initialValue: form.subCategoryId.value,
                                        decoration: const InputDecoration(
                                          labelText: 'Sub-category (optional)',
                                          border: OutlineInputBorder(),
                                        ),
                                        items: [
                                          const DropdownMenuItem<int?>(
                                            value: null,
                                            child: Text('None'),
                                          ),
                                          for (final sc in children)
                                            DropdownMenuItem<int?>(
                                              value: sc.id,
                                              child: Text(sc.name),
                                            ),
                                        ],
                                        onChanged: form.selectSubCategory,
                                      ),
                                    );
                                  }),
                                  const SizedBox(height: AppSizes.md),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: AppTextField(
                                          controller: form.priceCtrl,
                                          label: 'Price (₹)',
                                          hint: '200',
                                          keyboardType: const TextInputType
                                              .numberWithOptions(
                                            decimal: true,
                                          ),
                                          validator: (v) {
                                            final n = double.tryParse(
                                              v?.trim() ?? '',
                                            );
                                            if (n == null || n <= 0) {
                                              return 'Invalid price';
                                            }
                                            return null;
                                          },
                                        ),
                                      ),
                                      const SizedBox(width: AppSizes.sm),
                                      Expanded(
                                        child: AppTextField(
                                          controller: form.qtyCtrl,
                                          label: 'Quantity',
                                          hint: '15',
                                          keyboardType: TextInputType.number,
                                          validator: (v) {
                                            final n = int.tryParse(
                                              v?.trim() ?? '',
                                            );
                                            if (n == null || n < 0) {
                                              return 'Invalid qty';
                                            }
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
                                          controller: form.discountCtrl,
                                          label: 'Discount',
                                          hint: '0',
                                          keyboardType: const TextInputType
                                              .numberWithOptions(
                                            decimal: true,
                                          ),
                                          validator: (v) {
                                            final n = double.tryParse(
                                              v?.trim() ?? '',
                                            );
                                            if (n == null || n < 0) {
                                              return 'Invalid';
                                            }
                                            return null;
                                          },
                                        ),
                                      ),
                                      const SizedBox(width: AppSizes.sm),
                                      Expanded(
                                        child: Obx(
                                          () =>
                                              DropdownButtonFormField<String>(
                                            initialValue:
                                                form.discountType.value,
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
                                              if (v != null) {
                                                form.selectDiscountType(v);
                                              }
                                            },
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: AppSizes.md),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: AppTextField(
                                          controller: form.startCtrl,
                                          label: 'Available from',
                                          hint: '09:00',
                                          readOnly: true,
                                          onTap: () => form.pickTime(
                                            context,
                                            form.startCtrl,
                                          ),
                                          suffixIcon: const Icon(
                                            Icons.access_time_rounded,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: AppSizes.sm),
                                      Expanded(
                                        child: AppTextField(
                                          controller: form.endCtrl,
                                          label: 'Available until',
                                          hint: '22:00',
                                          readOnly: true,
                                          onTap: () => form.pickTime(
                                            context,
                                            form.endCtrl,
                                          ),
                                          suffixIcon: const Icon(
                                            Icons.access_time_rounded,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: AppSizes.md),
                                  Obx(
                                    () => SegmentedButton<int>(
                                      segments: const [
                                        ButtonSegment(
                                          value: 1,
                                          label: Text('Veg'),
                                          icon: Icon(
                                            Icons.eco_outlined,
                                            size: 16,
                                          ),
                                        ),
                                        ButtonSegment(
                                          value: 0,
                                          label: Text('Non-Veg'),
                                          icon: Icon(
                                            Icons.restaurant_outlined,
                                            size: 16,
                                          ),
                                        ),
                                      ],
                                      selected: {form.veg.value},
                                      onSelectionChanged: (s) =>
                                          form.selectVeg(s.first),
                                    ),
                                  ),
                                  const SizedBox(height: AppSizes.xs),
                                  Obx(
                                    () => SwitchListTile.adaptive(
                                      contentPadding: EdgeInsets.zero,
                                      title: const Text('Active'),
                                      subtitle: Text(
                                        'Visible to customers for ordering.',
                                        style:
                                            theme.textTheme.bodySmall?.copyWith(
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                      activeThumbColor: AppColors.primary,
                                      value: form.active.value,
                                      onChanged: form.setActive,
                                    ),
                                  ),
                                  Obx(() {
                                    final allAddons = menu.addons;
                                    if (allAddons.isEmpty) {
                                      return const SizedBox.shrink();
                                    }
                                    return Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const SizedBox(height: AppSizes.sm),
                                        Text(
                                          'Add-ons',
                                          style: theme.textTheme.labelLarge
                                              ?.copyWith(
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
                                                selected: form.selectedAddonIds
                                                    .contains(a.id),
                                                onSelected: (sel) =>
                                                    form.toggleAddon(a.id, sel),
                                              ),
                                          ],
                                        ),
                                      ],
                                    );
                                  }),
                                  Obx(() {
                                    final allAttrs = menu.attributes;
                                    if (allAttrs.isEmpty) {
                                      return const SizedBox.shrink();
                                    }
                                    return Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const SizedBox(height: AppSizes.md),
                                        Text(
                                          'Attributes',
                                          style: theme.textTheme.labelLarge
                                              ?.copyWith(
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
                                                selected: form.selectedAttrIds
                                                    .contains(attr.id),
                                                onSelected: (sel) => form
                                                    .toggleAttribute(
                                                      attr.id,
                                                      sel,
                                                    ),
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
                                          style: theme.textTheme.labelLarge
                                              ?.copyWith(
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                      TextButton.icon(
                                        onPressed: form.addVariation,
                                        icon: const Icon(
                                          Icons.add_rounded,
                                          size: 18,
                                        ),
                                        label: const Text('Add'),
                                      ),
                                    ],
                                  ),
                                  Obx(
                                    () => Column(
                                      children: [
                                        for (var i = 0;
                                            i < form.variationRows.length;
                                            i++)
                                          Padding(
                                            padding: const EdgeInsets.only(
                                              bottom: AppSizes.sm,
                                            ),
                                            child: Row(
                                              children: [
                                                Expanded(
                                                  flex: 3,
                                                  child: AppTextField(
                                                    controller: form
                                                        .variationRows[i].type,
                                                    label: 'Label',
                                                    hint: 'e.g. Regular',
                                                  ),
                                                ),
                                                const SizedBox(
                                                  width: AppSizes.xs,
                                                ),
                                                Expanded(
                                                  flex: 2,
                                                  child: AppTextField(
                                                    controller: form
                                                        .variationRows[i].price,
                                                    label: 'Price',
                                                    hint: '200',
                                                    keyboardType:
                                                        const TextInputType
                                                            .numberWithOptions(
                                                      decimal: true,
                                                    ),
                                                  ),
                                                ),
                                                IconButton(
                                                  onPressed: () =>
                                                      form.removeVariation(i),
                                                  icon: const Icon(
                                                    Icons
                                                        .remove_circle_outline_rounded,
                                                    color: AppColors.error,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: AppSizes.md),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    SafeArea(
                      top: false,
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.fromLTRB(
                          AppSizes.lg,
                          AppSizes.sm,
                          AppSizes.lg,
                          AppSizes.md,
                        ),
                        decoration: BoxDecoration(
                          color: theme.scaffoldBackgroundColor,
                          border: Border(
                            top: BorderSide(
                              color: theme.dividerColor.withValues(alpha: 0.4),
                            ),
                          ),
                        ),
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(
                              maxWidth: AppSizes.maxContentWidth,
                            ),
                            child: AppButton(
                              label: form.isEdit
                                  ? 'Save Changes'
                                  : 'Create Item',
                              icon: form.isEdit
                                  ? Icons.save_rounded
                                  : Icons.add_rounded,
                              expand: true,
                              isLoading: saving,
                              onPressed: saving ? null : _handleSubmit,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              if (saving)
                Positioned.fill(
                  child: ColoredBox(
                    color: Colors.black.withValues(alpha: 0.28),
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSizes.xl,
                          vertical: AppSizes.lg,
                        ),
                        decoration: BoxDecoration(
                          color: theme.cardColor,
                          borderRadius:
                              BorderRadius.circular(AppSizes.cardRadiusMd),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.12),
                              blurRadius: 20,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const CircularProgressIndicator(
                              color: AppColors.primary,
                              strokeWidth: 3,
                            ),
                            const SizedBox(height: AppSizes.md),
                            Text(
                              'Saving data...',
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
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
    });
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
            height: 170,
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
                  AppCachedImage(
                    imageUrl: existingUrl,
                    fit: BoxFit.cover,
                    errorWidget: _placeholder(theme),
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
