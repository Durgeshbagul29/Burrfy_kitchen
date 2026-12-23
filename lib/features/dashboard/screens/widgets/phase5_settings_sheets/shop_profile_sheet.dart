import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:burrfy_kitchen/core/network/api_exceptions.dart';
import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/widgets/app_button.dart';
import 'package:burrfy_kitchen/core/widgets/app_loader.dart';
import 'package:burrfy_kitchen/core/widgets/app_snackbar.dart';
import 'package:burrfy_kitchen/features/profile/models/profile_api_models.dart';
import 'package:burrfy_kitchen/features/profile/repositories/profile_repository.dart';

class ShopProfileSheet extends StatefulWidget {
  const ShopProfileSheet({super.key});

  @override
  State<ShopProfileSheet> createState() => _ShopProfileSheetState();
}

class _ShopProfileSheetState extends State<ShopProfileSheet> {
  final _repo = Get.find<ProfileRepository>();
  final _formKey = GlobalKey<FormState>();

  final _nameCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _contactCtrl = TextEditingController();
  final _taxCtrl = TextEditingController();
  final _foodLicenceCtrl = TextEditingController();
  final _gstCtrl = TextEditingController();
  final _aadharCtrl = TextEditingController();

  bool _loading = true;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final shop = await _repo.fetchShopProfile();
      _nameCtrl.text = shop.name;
      _addressCtrl.text = shop.address;
      _contactCtrl.text = shop.contact;
      _taxCtrl.text = shop.tax.toString();
      _foodLicenceCtrl.text = shop.foodLicenceNo ?? '';
      _gstCtrl.text = shop.gstNo ?? '';
      _aadharCtrl.text = shop.aadharNumber ?? '';
    } on ApiException catch (e) {
      _error = e.message;
    } catch (_) {
      _error = 'Could not load shop profile.';
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);
    try {
      await _repo.updateShopProfile(
        UpdateShopRequest(
          name: _nameCtrl.text.trim(),
          address: _addressCtrl.text.trim(),
          contact: _contactCtrl.text.trim(),
          tax: _taxCtrl.text.trim().isEmpty ? '0' : _taxCtrl.text.trim(),
          foodLicenceNo: _foodLicenceCtrl.text.trim().isEmpty
              ? null
              : _foodLicenceCtrl.text.trim(),
          gstNo: _gstCtrl.text.trim().isEmpty ? null : _gstCtrl.text.trim(),
          aadharNumber:
              _aadharCtrl.text.trim().isEmpty ? null : _aadharCtrl.text.trim(),
        ),
      );
      if (mounted) Navigator.of(context).pop();
      AppSnackbar.success('Shop Updated', 'Shop profile and KYC saved.');
    } on ApiException catch (e) {
      AppSnackbar.error('Update Failed', e.message);
    } catch (_) {
      AppSnackbar.error('Update Failed', 'Could not update shop profile.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  void dispose() {
    for (final c in [
      _nameCtrl,
      _addressCtrl,
      _contactCtrl,
      _taxCtrl,
      _foodLicenceCtrl,
      _gstCtrl,
      _aadharCtrl,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          left: AppSizes.md,
          right: AppSizes.md,
          top: AppSizes.sm,
          bottom: MediaQuery.of(context).viewInsets.bottom + AppSizes.md,
        ),
        child: _loading
            ? const SizedBox(height: 220, child: AppLoader())
            : _error != null
                ? Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(_error!),
                      const SizedBox(height: AppSizes.md),
                      AppButton(label: 'Retry', onPressed: _load),
                    ],
                  )
                : SingleChildScrollView(
                    child: Form(
                      key: _formKey,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'Shop Profile & KYC',
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleLarge
                                      ?.copyWith(fontWeight: FontWeight.w800),
                                ),
                              ),
                              IconButton(
                                tooltip: 'Close',
                                onPressed: () => Navigator.of(context).pop(),
                                icon: const Icon(Icons.close_rounded),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSizes.md),
                          TextFormField(
                            controller: _nameCtrl,
                            decoration:
                                const InputDecoration(labelText: 'Shop Name'),
                            validator: (v) =>
                                (v == null || v.trim().isEmpty)
                                    ? 'Required'
                                    : null,
                          ),
                          const SizedBox(height: AppSizes.sm),
                          TextFormField(
                            controller: _contactCtrl,
                            decoration:
                                const InputDecoration(labelText: 'Contact'),
                            validator: (v) =>
                                (v == null || v.trim().isEmpty)
                                    ? 'Required'
                                    : null,
                          ),
                          const SizedBox(height: AppSizes.sm),
                          TextFormField(
                            controller: _addressCtrl,
                            decoration:
                                const InputDecoration(labelText: 'Address'),
                            validator: (v) =>
                                (v == null || v.trim().isEmpty)
                                    ? 'Required'
                                    : null,
                          ),
                          const SizedBox(height: AppSizes.sm),
                          TextFormField(
                            controller: _taxCtrl,
                            keyboardType: TextInputType.number,
                            decoration:
                                const InputDecoration(labelText: 'Tax (%)'),
                          ),
                          const SizedBox(height: AppSizes.sm),
                          TextFormField(
                            controller: _foodLicenceCtrl,
                            decoration: const InputDecoration(
                              labelText: 'Food Licence No',
                            ),
                          ),
                          const SizedBox(height: AppSizes.sm),
                          TextFormField(
                            controller: _gstCtrl,
                            decoration:
                                const InputDecoration(labelText: 'GST No'),
                          ),
                          const SizedBox(height: AppSizes.sm),
                          TextFormField(
                            controller: _aadharCtrl,
                            decoration: const InputDecoration(
                                labelText: 'Aadhar Number'),
                          ),
                          const SizedBox(height: AppSizes.md),
                          AppButton(
                            label: 'Save Shop Profile',
                            isLoading: _saving,
                            onPressed: _save,
                          ),
                        ],
                      ),
                    ),
                  ),
      ),
    );
  }
}
