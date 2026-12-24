class BankInfoRequest {
  const BankInfoRequest({
    required this.bankName,
    required this.branch,
    required this.holderName,
    required this.accountNo,
    required this.ifscCode,
  });

  final String bankName;
  final String branch;
  final String holderName;
  final String accountNo;
  final String ifscCode;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'bank_name': bankName,
        'branch': branch,
        'holder_name': holderName,
        'account_no': accountNo,
        'ifsc_code': ifscCode,
      };
}
