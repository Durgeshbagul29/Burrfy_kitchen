class OrderStatsModel {
  const OrderStatsModel({
    this.pending = 0,
    this.confirmed = 0,
    this.cooking = 0,
    this.readyForDelivery = 0,
    this.foodOnTheWay = 0,
    this.delivered = 0,
    this.refunded = 0,
    this.scheduled = 0,
    this.all = 0,
  });

  final int pending;
  final int confirmed;
  final int cooking;
  final int readyForDelivery;
  final int foodOnTheWay;
  final int delivered;
  final int refunded;
  final int scheduled;
  final int all;

  factory OrderStatsModel.fromJson(dynamic json) {
    final map = _unwrapMap(json);
    return OrderStatsModel(
      pending: _asInt(map['pending']) ?? 0,
      confirmed: _asInt(map['confirmed']) ?? 0,
      cooking: _asInt(map['cooking'] ?? map['processing']) ?? 0,
      readyForDelivery: _asInt(map['ready_for_delivery'] ?? map['handover']) ?? 0,
      foodOnTheWay: _asInt(map['food_on_the_way']) ?? 0,
      delivered: _asInt(map['delivered'] ?? map['completed']) ?? 0,
      refunded: _asInt(map['refunded']) ?? 0,
      scheduled: _asInt(map['scheduled']) ?? 0,
      all: _asInt(map['all'] ?? map['total']) ?? 0,
    );
  }
}

class PeriodSummaryModel {
  const PeriodSummaryModel({
    this.monthlyEarning = 0,
    this.weeklyEarning = 0,
    this.dailyEarning = 0,
  });

  final double monthlyEarning;
  final double weeklyEarning;
  final double dailyEarning;

  factory PeriodSummaryModel.fromJson(dynamic json) {
    final map = _unwrapMap(json);
    return PeriodSummaryModel(
      monthlyEarning: _asDouble(
            map['monthely_earning'] ??
                map['monthly_earning'] ??
                map['monthly'],
          ) ??
          0,
      weeklyEarning:
          _asDouble(map['weekly_earning'] ?? map['weekly']) ?? 0,
      dailyEarning: _asDouble(map['daily_earning'] ?? map['daily']) ?? 0,
    );
  }
}

class DashboardEarningsModel {
  const DashboardEarningsModel({
    required this.year,
    this.monthlyEarnings = const <double>[],
    this.monthlyCommissions = const <double>[],
    this.totalEarning = 0,
    this.totalCommission = 0,
    this.periodSummary = const PeriodSummaryModel(),
    this.raw = const <String, dynamic>{},
  });

  final int year;
  final List<double> monthlyEarnings;
  final List<double> monthlyCommissions;
  final double totalEarning;
  final double totalCommission;
  final PeriodSummaryModel periodSummary;
  final Map<String, dynamic> raw;

  static List<double> _parseMonthlySeries(dynamic source) {
    if (source is List) {
      final list = source.map((e) => _asDouble(e) ?? 0).toList();
      if (list.length >= 12) return list.take(12).toList();
      return [...list, ...List<double>.filled(12 - list.length, 0)];
    }
    if (source is Map) {
      return List<double>.generate(12, (index) {
        final key = '${index + 1}';
        return _asDouble(source[key] ?? source[index + 1]) ?? 0;
      });
    }
    return List<double>.filled(12, 0);
  }

  factory DashboardEarningsModel.fromJson(dynamic json, {int year = 2026}) {
    final map = _unwrapMap(json);
    final rawEarning =
        map['earning'] ?? map['monthly_earnings'] ?? map['earnings'] ?? map['months'];
    final rawCommission = map['commission'] ?? map['monthly_commissions'];

    return DashboardEarningsModel(
      year: _asInt(map['year']) ?? year,
      monthlyEarnings: _parseMonthlySeries(rawEarning),
      monthlyCommissions: _parseMonthlySeries(rawCommission),
      totalEarning: _asDouble(map['total_earning'] ?? map['total']) ?? 0,
      totalCommission: _asDouble(map['total_commission']) ?? 0,
      periodSummary: PeriodSummaryModel.fromJson(map['period_summary']),
      raw: map,
    );
  }
}

class TopFoodModel {
  const TopFoodModel({
    required this.id,
    required this.name,
    this.orderCount = 0,
    this.image,
    this.price = 0,
  });

  final int id;
  final String name;
  final int orderCount;
  final String? image;
  final double price;

  factory TopFoodModel.fromJson(Map<String, dynamic> json) => TopFoodModel(
        id: _asInt(json['id']) ?? 0,
        name: (json['name'] ?? '').toString(),
        orderCount: _asInt(json['order_count'] ?? json['orders_count']) ?? 0,
        image: json['image']?.toString(),
        price: _asDouble(json['price']) ?? 0,
      );
}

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
    final map = _unwrapMap(json);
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
      balance: _asDouble(map['balance'] ?? map['withdrawable_balance']) ?? 0,
      totalWithdrawn: _asDouble(map['total_withdrawn']) ?? 0,
      pendingWithdraw: _asDouble(map['pending_withdraw']) ?? 0,
      collectedCash: _asDouble(map['collected_cash']) ?? 0,
      totalEarning: _asDouble(map['total_earning']) ?? 0,
      hasBankInfo: map['has_bank_info'] == true,
      bankInfo: parsedBank,
      raw: map,
    );
  }
}

class EarningInfoModel {
  const EarningInfoModel({
    this.todayEarning = 0,
    this.weeklyEarning = 0,
    this.monthlyEarning = 0,
    this.totalEarning = 0,
    this.raw = const <String, dynamic>{},
  });

  final double todayEarning;
  final double weeklyEarning;
  final double monthlyEarning;
  final double totalEarning;
  final Map<String, dynamic> raw;

  factory EarningInfoModel.fromJson(dynamic json) {
    final map = _unwrapMap(json);
    return EarningInfoModel(
      todayEarning:
          _asDouble(map['daily_earning'] ?? map['today_earning'] ?? map['today']) ??
              0,
      weeklyEarning: _asDouble(
            map['weekly_earning'] ?? map['this_week_earning'] ?? map['weekly'],
          ) ??
          0,
      monthlyEarning: _asDouble(
            map['monthely_earning'] ??
                map['monthly_earning'] ??
                map['this_month_earning'] ??
                map['monthly'],
          ) ??
          0,
      totalEarning: _asDouble(map['total_earning'] ?? map['total']) ?? 0,
      raw: map,
    );
  }
}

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
        id: _asInt(json['id']) ?? 0,
        amount: _asDouble(json['amount']) ?? 0,
        status: (json['status'] ?? 'pending').toString(),
        requestedAt: json['created_at'] != null
            ? DateTime.tryParse(json['created_at'].toString())
            : null,
        transactionNote: json['transaction_note']?.toString(),
      );
}

Map<String, dynamic> _unwrapMap(dynamic json) {
  if (json is Map) {
    final map = Map<String, dynamic>.from(json);
    if (map['data'] is Map) {
      return Map<String, dynamic>.from(map['data'] as Map);
    }
    return map;
  }
  return const <String, dynamic>{};
}

int? _asInt(dynamic v) {
  if (v is int) return v;
  if (v is num) return v.toInt();
  if (v is String) return int.tryParse(v);
  return null;
}

double? _asDouble(dynamic v) {
  if (v is num) return v.toDouble();
  if (v is String) return double.tryParse(v);
  return null;
}
