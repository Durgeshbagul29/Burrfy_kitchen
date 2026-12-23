import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/widgets/app_button.dart';
import 'package:burrfy_kitchen/core/widgets/app_text_field.dart';
import '../../../../../controllers/menu_controller.dart';
import '../../../../../models/addon_model.dart';
import '../../../../../models/addon_request.dart';
import '../../../../../models/translation_entry.dart';

class AddonFormSheet extends StatefulWidget {
  const AddonFormSheet({
    super.key,
    required this.controller,
    this.existing,
  });

  final KitchenMenuController controller;
  final AddonModel? existing;

  static Future<bool?> show(
    BuildContext context, {
    required KitchenMenuController controller,
    AddonModel? existing,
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
      builder: (_) => AddonFormSheet(
        controller: controller,
        existing: existing,
      ),
    );
  }

  @override
  State<AddonFormSheet> createState() => _AddonFormSheetState();
}

class _AddonFormSheetState extends State<AddonFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _priceCtrl;
  late bool _active;

  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _nameCtrl = TextEditingController(text: e?.name ?? '');
    _priceCtrl = TextEditingController(
      text: e != null
          ? e.price.toStringAsFixed(e.price == e.price.roundToDouble() ? 0 : 2)
          : '',
    );
    _active = e?.isActive ?? true;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _priceCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final name = _nameCtrl.text.trim();
    final price = double.tryParse(_priceCtrl.text.trim()) ?? 0;

    final req = AddonRequest(
      id: widget.existing?.id,
      name: name,
      price: price,
      status: _active ? 1 : 0,
      translations: [TranslationEntry(locale: 'en', key: 'name', value: name)],
    );

    final ok = _isEdit
        ? await widget.controller.updateAddon(req)
        : await widget.controller.createAddon(req);
    if (ok && mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Obx(() {
      final isSaving = widget.controller.isAddonSaving.value;

      return PopScope(
        canPop: !isSaving,
        child: Padding(
          padding: EdgeInsets.only(bottom: bottomInset),
          child: SafeArea(
            top: false,
            child: SingleChildScrollView(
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
                            _isEdit ? 'Edit Add-on' : 'Create Add-on',
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: isSaving
                              ? null
                              : () => Navigator.of(context).pop(),
                          icon: const Icon(Icons.close_rounded),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSizes.md),
                    AbsorbPointer(
                      absorbing: isSaving,
                      child: AnimatedOpacity(
                        duration: const Duration(milliseconds: 180),
                        opacity: isSaving ? 0.6 : 1.0,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            AppTextField(
                              controller: _nameCtrl,
                              label: 'Add-on name',
                              hint: 'e.g. Extra Butter',
                              readOnly: isSaving,
                              validator: (v) =>
                                  (v == null || v.trim().isEmpty)
                                      ? 'Name is required'
                                      : null,
                            ),
                            const SizedBox(height: AppSizes.md),
                            AppTextField(
                              controller: _priceCtrl,
                              label: 'Price (₹)',
                              hint: 'e.g. 30',
                              readOnly: isSaving,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                decimal: true,
                              ),
                              validator: (v) {
                                final n = double.tryParse(v?.trim() ?? '');
                                if (n == null || n < 0) {
                                  return 'Enter a valid price';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: AppSizes.sm),
                            SwitchListTile.adaptive(
                              contentPadding: EdgeInsets.zero,
                              title: const Text('Active'),
                              subtitle: Text(
                                'Make this add-on selectable on menu items.',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              activeThumbColor: AppColors.primary,
                              value: _active,
                              onChanged: isSaving
                                  ? null
                                  : (v) => setState(() => _active = v),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSizes.md),
                    AppButton(
                      label: _isEdit ? 'Save Changes' : 'Create Add-on',
                      icon: _isEdit ? Icons.save_rounded : Icons.add_rounded,
                      isLoading: isSaving,
                      onPressed: isSaving ? null : _submit,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    });
  }
}
