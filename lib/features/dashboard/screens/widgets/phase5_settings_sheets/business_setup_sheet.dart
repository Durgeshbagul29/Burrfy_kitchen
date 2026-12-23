import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:burrfy_kitchen/core/network/api_exceptions.dart';
import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/widgets/app_button.dart';
import 'package:burrfy_kitchen/core/widgets/app_snackbar.dart';
import 'package:burrfy_kitchen/features/profile/models/profile_api_models.dart';
import 'package:burrfy_kitchen/features/profile/repositories/profile_repository.dart';

class BusinessSetupSheet extends StatefulWidget {
  const BusinessSetupSheet({super.key});

  @override
  State<BusinessSetupSheet> createState() => _BusinessSetupSheetState();
}

class _BusinessSetupSheetState extends State<BusinessSetupSheet> {
  final _repo = Get.find<ProfileRepository>();
  bool _delivery = true;
  bool _takeAway = true;
  bool _scheduleOrder = true;
  bool _tiffinService = true;
  bool _veg = true;
  bool _nonVeg = true;
  bool _gstStatus = false;
  bool _saving = false;

  final _minOrderCtrl = TextEditingController(text: '0');
  final _deliveryChargeCtrl = TextEditingController(text: '0');
  final _cancelDaysCtrl = TextEditingController(text: '1');
  final _openTimeCtrl = TextEditingController(text: '09:00');
  final _closeTimeCtrl = TextEditingController(text: '22:00');
  final _gstCtrl = TextEditingController();

  @override
  void dispose() {
    for (final c in [
      _minOrderCtrl,
      _deliveryChargeCtrl,
      _cancelDaysCtrl,
      _openTimeCtrl,
      _closeTimeCtrl,
      _gstCtrl,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      await _repo.updateBusinessSetup(
        BusinessSetupRequest(
          delivery: _delivery,
          takeAway: _takeAway,
          scheduleOrder: _scheduleOrder,
          tiffinService: _tiffinService,
          veg: _veg,
          nonVeg: _nonVeg,
          minimumOrder: double.tryParse(_minOrderCtrl.text.trim()) ?? 0,
          deliveryCharge: double.tryParse(_deliveryChargeCtrl.text.trim()) ?? 0,
          tiffinCancelDaysInAdvance:
              int.tryParse(_cancelDaysCtrl.text.trim()) ?? 1,
          openingTime: _openTimeCtrl.text.trim(),
          closingTime: _closeTimeCtrl.text.trim(),
          gstStatus: _gstStatus,
          gst: _gstCtrl.text.trim(),
        ),
      );
      if (mounted) Navigator.of(context).pop();
      AppSnackbar.success('Saved', 'Business setup updated.');
    } on ApiException catch (e) {
      AppSnackbar.error('Update Failed', e.message);
    } catch (_) {
      AppSnackbar.error('Update Failed', 'Could not update business setup.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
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
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Business Setup',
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
              const SizedBox(height: AppSizes.sm),
              SwitchListTile(
                title: const Text('Delivery'),
                value: _delivery,
                onChanged: (v) => setState(() => _delivery = v),
              ),
              SwitchListTile(
                title: const Text('Take Away'),
                value: _takeAway,
                onChanged: (v) => setState(() => _takeAway = v),
              ),
              SwitchListTile(
                title: const Text('Schedule Order'),
                value: _scheduleOrder,
                onChanged: (v) => setState(() => _scheduleOrder = v),
              ),
              SwitchListTile(
                title: const Text('Tiffin Service'),
                value: _tiffinService,
                onChanged: (v) => setState(() => _tiffinService = v),
              ),
              SwitchListTile(
                title: const Text('Veg'),
                value: _veg,
                onChanged: (v) => setState(() => _veg = v),
              ),
              SwitchListTile(
                title: const Text('Non-Veg'),
                value: _nonVeg,
                onChanged: (v) => setState(() => _nonVeg = v),
              ),
              const SizedBox(height: AppSizes.sm),
              TextField(
                controller: _minOrderCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Minimum Order'),
              ),
              const SizedBox(height: AppSizes.sm),
              TextField(
                controller: _deliveryChargeCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Delivery Charge'),
              ),
              const SizedBox(height: AppSizes.sm),
              TextField(
                controller: _cancelDaysCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Tiffin Cancel Days in Advance',
                ),
              ),
              const SizedBox(height: AppSizes.sm),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _openTimeCtrl,
                      decoration:
                          const InputDecoration(labelText: 'Opening (HH:mm)'),
                    ),
                  ),
                  const SizedBox(width: AppSizes.sm),
                  Expanded(
                    child: TextField(
                      controller: _closeTimeCtrl,
                      decoration:
                          const InputDecoration(labelText: 'Closing (HH:mm)'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSizes.sm),
              SwitchListTile(
                title: const Text('GST Enabled'),
                value: _gstStatus,
                onChanged: (v) => setState(() => _gstStatus = v),
              ),
              if (_gstStatus) ...[
                TextField(
                  controller: _gstCtrl,
                  decoration: const InputDecoration(labelText: 'GST Number'),
                ),
                const SizedBox(height: AppSizes.sm),
              ],
              const SizedBox(height: AppSizes.md),
              AppButton(
                label: 'Save Business Setup',
                isLoading: _saving,
                onPressed: _save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
