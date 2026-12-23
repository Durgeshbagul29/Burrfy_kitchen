import 'package:flutter/material.dart';

import '../../../controllers/dashboard_controller.dart';
import '../../../models/dashboard_models.dart';
import 'bank_info_dialog.dart';
import 'business_setup_sheet.dart';
import 'schedule_slots_sheet.dart';
import 'shop_profile_sheet.dart';

class Phase5SettingsSheets {
  Phase5SettingsSheets._();

  static Future<void> showBankInfoDialog(
    BuildContext context,
    DashboardController controller,
  ) async {
    final request = await showDialog<BankInfoRequest>(
      context: context,
      builder: (_) => BankInfoDialog(
        initialBank: controller.wallet.value.bankInfo,
      ),
    );

    if (request != null) {
      await controller.updateBankInfo(request);
    }
  }

  static Future<void> showShopProfileSheet(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => const ShopProfileSheet(),
    );
  }

  static Future<void> showBusinessSetupSheet(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => const BusinessSetupSheet(),
    );
  }

  static Future<void> showScheduleSlotsSheet(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => const ScheduleSlotsSheet(),
    );
  }
}
