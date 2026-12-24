import 'dashboard_json_utils.dart';

class WithdrawItemModel {
  const WithdrawItemModel({
    required this.id,
    required this.amount,
    required this.status,
    this.requestedAt,
    this.transactionNote,
  });

  final int id;
  final double amount;
  final String status;
  final DateTime? requestedAt;
  final String? transactionNote;

  factory WithdrawItemModel.fromJson(Map<String, dynamic> json) =>
      WithdrawItemModel(
        id: dashboardAsInt(json['id']) ?? 0,
        amount: dashboardAsDouble(json['amount']) ?? 0,
        status: (json['status'] ?? 'pending').toString(),
        requestedAt: json['created_at'] != null
            ? DateTime.tryParse(json['created_at'].toString())
            : null,
        transactionNote: json['transaction_note']?.toString(),
      );
}
