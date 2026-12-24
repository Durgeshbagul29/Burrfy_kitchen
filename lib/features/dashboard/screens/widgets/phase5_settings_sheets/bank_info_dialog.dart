import 'package:flutter/material.dart';

import 'package:burrfy_kitchen/core/utils/constants/sizes.dart';
import 'package:burrfy_kitchen/features/dashboard/models/bank_info_request.dart';

class BankInfoDialog extends StatefulWidget {
  const BankInfoDialog({super.key, this.initialBank});

  final BankInfoRequest? initialBank;

  @override
  State<BankInfoDialog> createState() => _BankInfoDialogState();
}

class _BankInfoDialogState extends State<BankInfoDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _bankCtrl =
      TextEditingController(text: widget.initialBank?.bankName ?? '');
  late final _branchCtrl =
      TextEditingController(text: widget.initialBank?.branch ?? '');
  late final _holderCtrl =
      TextEditingController(text: widget.initialBank?.holderName ?? '');
  late final _accountCtrl =
      TextEditingController(text: widget.initialBank?.accountNo ?? '');
  late final _ifscCtrl =
      TextEditingController(text: widget.initialBank?.ifscCode ?? '');

  @override
  void dispose() {
    for (final c in [
      _bankCtrl,
      _branchCtrl,
      _holderCtrl,
      _accountCtrl,
      _ifscCtrl,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Update Bank Info'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _holderCtrl,
                decoration:
                    const InputDecoration(labelText: 'Account Holder Name'),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: AppSizes.sm),
              TextFormField(
                controller: _bankCtrl,
                decoration: const InputDecoration(labelText: 'Bank Name'),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: AppSizes.sm),
              TextFormField(
                controller: _branchCtrl,
                decoration: const InputDecoration(labelText: 'Branch'),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: AppSizes.sm),
              TextFormField(
                controller: _accountCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Account Number'),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: AppSizes.sm),
              TextFormField(
                controller: _ifscCtrl,
                textCapitalization: TextCapitalization.characters,
                decoration: const InputDecoration(labelText: 'IFSC Code'),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            if (_formKey.currentState?.validate() ?? false) {
              Navigator.of(context).pop(
                BankInfoRequest(
                  bankName: _bankCtrl.text.trim(),
                  branch: _branchCtrl.text.trim(),
                  holderName: _holderCtrl.text.trim(),
                  accountNo: _accountCtrl.text.trim(),
                  ifscCode: _ifscCtrl.text.trim(),
                ),
              );
            }
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}
