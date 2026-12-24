import 'package:flutter/material.dart';

import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/widgets/app_button.dart';
import 'package:burrfy_kitchen/core/widgets/app_text_field.dart';
import 'package:burrfy_kitchen/features/orders/models/order_model.dart';

class OrderPaymentReferenceDialog {
  OrderPaymentReferenceDialog._();

  static Future<String?> show(BuildContext context, OrderModel order) {
    return showDialog<String>(
      context: context,
      builder: (_) => _OrderPaymentReferenceDialogContent(order: order),
    );
  }
}

class _OrderPaymentReferenceDialogContent extends StatefulWidget {
  const _OrderPaymentReferenceDialogContent({required this.order});

  final OrderModel order;

  @override
  State<_OrderPaymentReferenceDialogContent> createState() =>
      _OrderPaymentReferenceDialogContentState();
}

class _OrderPaymentReferenceDialogContentState
    extends State<_OrderPaymentReferenceDialogContent> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _textCtrl =
      TextEditingController(text: widget.order.transactionReference ?? '');

  @override
  void dispose() {
    _textCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      Navigator.of(context).pop(_textCtrl.text.trim());
    }
  }

  @override
  Widget build(BuildContext context) {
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
                Text(
                  'Payment Reference',
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: AppSizes.xs),
                Text(
                  'Update transaction reference for order #${widget.order.id}.',
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.copyWith(color: AppColors.textSecondary),
                ),
                const SizedBox(height: AppSizes.md),
                AppTextField(
                  controller: _textCtrl,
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
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ),
                    const SizedBox(width: AppSizes.sm + AppSizes.xs),
                    Expanded(
                      child: AppButton(
                        label: 'Save',
                        expand: true,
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
