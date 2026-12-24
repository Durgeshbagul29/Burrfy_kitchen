import 'bank_info_request.dart';
import 'dashboard_json_utils.dart';

class WalletSummaryModel {
  const WalletSummaryModel({
    this.balance = 0,
    this.totalWithdrawn = 0,
    this.pendingWithdraw = 0,
    this.collectedCash = 0,
    this.totalEarning = 0,
    this.hasBankInfo = false,
    this.bankInfo,
    this.raw = const <String, dynamic>{},
  });

  final double balance;
  final double totalWithdrawn;
  final double pendingWithdraw;
  final double collectedCash;
  final double totalEarning;
  final bool hasBankInfo;
  final BankInfoRequest? bankInfo;
  final Map<String, dynamic> raw;

  factory WalletSummaryModel.fromJson(dynamic json) {
    final map = unwrapDashboardMap(json);
    final bankMap = map['bank_info'];
    BankInfoRequest? parsedBank;
    if (bankMap is Map) {
      final b = Map<String, dynamic>.from(bankMap);
      parsedBank = BankInfoRequest(
        bankName: (b['bank_name'] ?? '').toString(),
        branch: (b['branch'] ?? '').toString(),
        holderName: (b['holder_name'] ?? '').toString(),
        accountNo: (b['account_no'] ?? '').toString(),
        ifscCode: (b['ifsc_code'] ?? '').toString(),
      );
    }
    return WalletSummaryModel(
      balance:
          dashboardAsDouble(map['balance'] ?? map['withdrawable_balance']) ?? 0,
      totalWithdrawn: dashboardAsDouble(map['total_withdrawn']) ?? 0,
      pendingWithdraw: dashboardAsDouble(map['pending_withdraw']) ?? 0,
      collectedCash: dashboardAsDouble(map['collected_cash']) ?? 0,
      totalEarning: dashboardAsDouble(map['total_earning']) ?? 0,
      hasBankInfo: map['has_bank_info'] == true,
      bankInfo: parsedBank,
      raw: map,
    );
  }
}
