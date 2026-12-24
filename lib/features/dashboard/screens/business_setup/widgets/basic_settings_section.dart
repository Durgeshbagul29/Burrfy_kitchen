import 'package:flutter/material.dart';

import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/widgets/app_button.dart';
import 'package:burrfy_kitchen/core/widgets/app_card.dart';

class BasicSettingsSection extends StatelessWidget {
  const BasicSettingsSection({
    super.key,
    required this.minOrderCtrl,
    required this.deliveryChargeCtrl,
    required this.gstCtrl,
    required this.selfDeliverySystem,
    required this.gstStatus,
    required this.isSaving,
    required this.onGstStatusChanged,
    required this.onSave,
  });

  final TextEditingController minOrderCtrl;
  final TextEditingController deliveryChargeCtrl;
  final TextEditingController gstCtrl;
  final bool selfDeliverySystem;
  final bool gstStatus;
  final bool isSaving;
  final ValueChanged<bool> onGstStatusChanged;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    return AppSection(
      title: 'Basic Settings',
      icon: Icons.tune_rounded,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: minOrderCtrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'Minimum Order Amount',
              prefixIcon: Icon(Icons.currency_rupee_rounded, size: 18),
            ),
          ),
          if (selfDeliverySystem) ...[
            const SizedBox(height: AppSizes.sm),
            TextField(
              controller: deliveryChargeCtrl,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Delivery Charge (Self-Delivery)',
                prefixIcon: Icon(Icons.local_shipping_outlined, size: 18),
              ),
            ),
          ],
          const SizedBox(height: AppSizes.sm),
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            title: const Text(
              'GST Enabled',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: const Text('Charge GST on regular orders'),
            value: gstStatus,
            onChanged: isSaving ? null : onGstStatusChanged,
          ),
          if (gstStatus) ...[
            const SizedBox(height: AppSizes.xs),
            TextField(
              controller: gstCtrl,
              maxLength: 50,
              textCapitalization: TextCapitalization.characters,
              decoration: const InputDecoration(
                labelText: 'GST Number / Code',
                prefixIcon: Icon(Icons.receipt_long_rounded, size: 18),
              ),
            ),
          ],
          const SizedBox(height: AppSizes.md),
          AppButton(
            label: 'Save Basic Settings',
            icon: Icons.save_rounded,
            expand: true,
            isLoading: isSaving,
            onPressed: onSave,
          ),
        ],
      ),
    );
  }
}
