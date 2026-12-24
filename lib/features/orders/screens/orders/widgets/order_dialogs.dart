import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/core/widgets/app_button.dart';
import 'package:burrfy_kitchen/core/widgets/app_text_field.dart';
import '../../../controllers/orders_controller.dart';
import 'package:burrfy_kitchen/features/orders/models/order_model.dart';

class OrderDialogs {
  OrderDialogs._();

  static const prepTimes = [15, 20, 30, 45];
  static const rejectReasons = [
    'Item unavailable',
    'Kitchen busy',
    'Restaurant closed',
    'Other',
  ];

  static Future<void> accept(OrderModel order) async {
    final minutes = await Get.dialog<int>(_AcceptDialog(order: order));
    if (minutes != null) {
      await Get.find<OrdersController>().acceptOrder(order.id, minutes);
    }
  }

  static Future<void> reject(OrderModel order) async {
    final reason = await Get.dialog<String>(_RejectDialog(order: order));
    if (reason != null) {
      await Get.find<OrdersController>().rejectOrder(order.id, reason);
    }
  }
}

class _AcceptDialog extends StatefulWidget {
  const _AcceptDialog({required this.order});
  final OrderModel order;

  @override
  State<_AcceptDialog> createState() => _AcceptDialogState();
}

class _AcceptDialogState extends State<_AcceptDialog> {
  int _selected = 20;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Dialog(
      child: ConstrainedBox(
        constraints:
            const BoxConstraints(maxWidth: AppSizes.imgXXl * 2 + AppSizes.lg),
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Accept order #${widget.order.id}',
                  style: theme.textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: AppSizes.cardRadiusXs),
              Text('How long will it take to prepare?',
                  style: theme.textTheme.bodyMedium
                      ?.copyWith(color: AppColors.textSecondary)),
              const SizedBox(height: AppSizes.fontSizeLg),
              Wrap(
                spacing: AppSizes.cardRadiusSm,
                runSpacing: AppSizes.cardRadiusSm,
                children: [
                  for (final m in OrderDialogs.prepTimes)
                    ChoiceChip(
                      label: Text('$m min'),
                      selected: _selected == m,
                      showCheckmark: false,
                      selectedColor: AppColors.primary,
                      labelStyle: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: _selected == m ? Colors.white : null),
                      onSelected: (_) => setState(() => _selected = m),
                    ),
                ],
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
                      label: 'Accept Order',
                      type: AppButtonType.success,
                      expand: true,
                      onPressed: () => Navigator.of(context).pop(_selected),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RejectDialog extends StatefulWidget {
  const _RejectDialog({required this.order});
  final OrderModel order;

  @override
  State<_RejectDialog> createState() => _RejectDialogState();
}

class _RejectDialogState extends State<_RejectDialog> {
  final _formKey = GlobalKey<FormState>();
  final _noteCtrl = TextEditingController();
  String _reason = OrderDialogs.rejectReasons.first;

  @override
  void dispose() {
    _noteCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final note = _noteCtrl.text.trim();
    Navigator.of(context)
        .pop(_reason == 'Other' ? 'Other: $note' : _reason);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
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
                Text('Reject order #${widget.order.id}?',
                    style: theme.textTheme.titleLarge
                        ?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: AppSizes.cardRadiusXs),
                Text('Select a reason. The customer will be informed.',
                    style: theme.textTheme.bodyMedium
                        ?.copyWith(color: AppColors.textSecondary)),
                const SizedBox(height: AppSizes.sm + AppSizes.xs),
                for (final r in OrderDialogs.rejectReasons)
                  InkWell(
                    borderRadius: BorderRadius.circular(AppSizes.cardRadiusSm),
                    onTap: () => setState(() => _reason = r),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          vertical: AppSizes.cardRadiusSm),
                      child: Row(
                        children: [
                          Icon(
                            _reason == r
                                ? Icons.radio_button_checked_rounded
                                : Icons.radio_button_off_rounded,
                            color: _reason == r
                                ? AppColors.error
                                : AppColors.textSecondary,
                          ),
                          const SizedBox(width: AppSizes.sm + AppSizes.xs),
                          Text(r, style: theme.textTheme.bodyLarge),
                        ],
                      ),
                    ),
                  ),
                if (_reason == 'Other') ...[
                  const SizedBox(height: AppSizes.sm),
                  AppTextField(
                    controller: _noteCtrl,
                    hint: 'Tell us the reason',
                    maxLines: 2,
                    validator: (v) => (v == null || v.trim().length < 3)
                        ? 'Please enter a reason'
                        : null,
                  ),
                ],
                const SizedBox(height: AppSizes.md + AppSizes.xs),
                Row(
                  children: [
                    Expanded(
                      child: AppButton(
                        label: 'Keep Order',
                        type: AppButtonType.neutral,
                        expand: true,
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ),
                    const SizedBox(width: AppSizes.sm + AppSizes.xs),
                    Expanded(
                      child: AppButton(
                        label: 'Reject Order',
                        type: AppButtonType.danger,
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
