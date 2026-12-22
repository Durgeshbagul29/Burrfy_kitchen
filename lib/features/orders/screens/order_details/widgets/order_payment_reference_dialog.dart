import 'package:flutter/material.dart';

import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/widgets/app_button.dart';
import 'package:burrfy_kitchen/core/widgets/app_text_field.dart';
import '../../../models/order_model.dart';

class OrderPaymentReferenceDialog {
  OrderPaymentReferenceDialog._();

  static Future<String?> show(BuildContext context, OrderModel order) async {
    final textCtrl =
        TextEditingController(text: order.transactionReference ?? '');
    final formKey = GlobalKey<FormState>();

    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => Dialog(
        child: ConstrainedBox(
          constraints:
              const BoxConstraints(maxWidth: AppSizes.imgXXl * 2 + AppSizes.lg),
          child: Padding(
            padding: const EdgeInsets.all(AppSizes.lg),
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Payment Reference',
                    style: Theme.of(ctx)
                        .textTheme
                        .titleLarge
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: AppSizes.xs),
                  Text(
                    'Update transaction reference for order #${order.id}.',
                    style: Theme.of(ctx)
                        .textTheme
                        .bodyMedium
                        ?.copyWith(color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: AppSizes.md),
                  AppTextField(
                    controller: textCtrl,
                    hint: 'e.g. TXN-REF-1001',
                    prefixIcon: Icons.tag_rounded,
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Enter a transaction reference'
                        : null,
                  ),
                  const SizedBox(height: AppSizes.lg),
                  Row(
                    children: [
                      Expanded(
                        child: AppButton(
                          label: 'Cancel',
                          type: AppButtonType.neutral,
                          expand: true,
                          onPressed: () => Navigator.of(ctx).pop(),
                        ),
                      ),
                      const SizedBox(width: AppSizes.sm + AppSizes.xs),
                      Expanded(
                        child: AppButton(
                          label: 'Save',
                          expand: true,
                          onPressed: () {
                            if (formKey.currentState!.validate()) {
                              Navigator.of(ctx).pop(textCtrl.text.trim());
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    textCtrl.dispose();
    return result;
  }
}
