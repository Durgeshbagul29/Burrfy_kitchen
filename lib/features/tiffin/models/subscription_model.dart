import 'cancelled_meal_entry.dart';
import 'pause_history_entry.dart';
import 'subscription_enums.dart';
import 'subscription_history_entry.dart';

class SubscriptionModel {
  const SubscriptionModel({
    required this.id,
    required this.customerName,
    required this.phone,
    required this.planName,
    required this.durationDays,
    required this.startDate,
    required this.endDate,
    required this.meals,
    required this.mealDetails,
    required this.preferences,
    required this.diet,
    required this.fulfilment,
    required this.amount,
    required this.status,
    required this.address,
    required this.paymentStatus,
    required this.paymentMethod,
    required this.history,
    this.quantity = 1,
    this.userId,
    this.tiffinPlanId,
    this.tiffinDurationId,
    this.durationName,
    this.mealTypeRaw,
    this.isPaused = false,
    this.createdAt,
    this.pauseHistory = const <PauseHistoryEntry>[],
    this.cancelledMeals = const <CancelledMealEntry>[],
  });

  final String id;
  final String customerName;
  final String phone;
  final String planName;
  final int durationDays;
  final DateTime startDate;
  final DateTime endDate;
  final List<MealType> meals;
  final String mealDetails;
  final String preferences;
  final DietType diet;
  final FulfilmentType fulfilment;
  final double amount;
  final SubscriptionStatus status;
  final String address;
  final String paymentStatus;
  final String? paymentMethod;
  final List<SubscriptionHistoryEntry> history;
  final int quantity;
  final int? userId;
  final int? tiffinPlanId;
  final int? tiffinDurationId;
  final String? durationName;
  final String? mealTypeRaw;
  final bool isPaused;
  final DateTime? createdAt;
  final List<PauseHistoryEntry> pauseHistory;
  final List<CancelledMealEntry> cancelledMeals;

  String get durationLabel {
    if (durationName != null && durationName!.trim().isNotEmpty) {
      return durationName!.trim();
    }
    return durationDays % 30 == 0
        ? '${durationDays ~/ 30} month${durationDays ~/ 30 > 1 ? 's' : ''}'
        : '$durationDays day${durationDays == 1 ? '' : 's'}';
  }

  bool get isPaid => paymentStatus.toLowerCase() == 'paid';

  String get formattedPaymentStatus {
    final s = paymentStatus.trim();
    if (s.isEmpty) return 'Unknown';
    return s[0].toUpperCase() + s.substring(1).toLowerCase();
  }

  String get formattedPaymentMethod {
    final m = paymentMethod?.trim();
    if (m == null || m.isEmpty || m.toLowerCase() == 'null') {
      return 'Not specified';
    }
    return m
        .split(RegExp(r'[_ ]+'))
        .where((w) => w.isNotEmpty)
        .map((w) => w[0].toUpperCase() + w.substring(1).toLowerCase())
        .join(' ');
  }

  int get daysLeft {
    final diff = endDate.difference(DateTime.now()).inDays;
    return diff < 0 ? 0 : diff;
  }

  SubscriptionModel copyWith({
    SubscriptionStatus? status,
    DateTime? endDate,
    String? paymentStatus,
    String? paymentMethod,
    bool? isPaused,
    List<SubscriptionHistoryEntry>? history,
    List<PauseHistoryEntry>? pauseHistory,
    List<CancelledMealEntry>? cancelledMeals,
  }) =>
      SubscriptionModel(
        id: id,
        customerName: customerName,
        phone: phone,
        planName: planName,
        durationDays: durationDays,
        startDate: startDate,
        endDate: endDate ?? this.endDate,
        meals: meals,
        mealDetails: mealDetails,
        preferences: preferences,
        diet: diet,
        fulfilment: fulfilment,
        amount: amount,
        status: status ?? this.status,
        address: address,
        paymentStatus: paymentStatus ?? this.paymentStatus,
        paymentMethod: paymentMethod ?? this.paymentMethod,
        history: history ?? this.history,
        quantity: quantity,
        userId: userId,
        tiffinPlanId: tiffinPlanId,
        tiffinDurationId: tiffinDurationId,
        durationName: durationName,
        mealTypeRaw: mealTypeRaw,
        isPaused: isPaused ?? this.isPaused,
        createdAt: createdAt,
        pauseHistory: pauseHistory ?? this.pauseHistory,
        cancelledMeals: cancelledMeals ?? this.cancelledMeals,
      );

  factory SubscriptionModel.fromJson(Map<String, dynamic> json) {
    final customer = json['customer'] is Map
        ? Map<String, dynamic>.from(json['customer'] as Map)
        : null;
    final plan = json['plan'] is Map
        ? Map<String, dynamic>.from(json['plan'] as Map)
        : null;
    final duration = json['duration'] is Map
        ? Map<String, dynamic>.from(json['duration'] as Map)
        : null;

    final createdAt = _parseDateTime(json['created_at']);
    final startDate =
        _parseDateTime(json['start_date']) ?? createdAt ?? DateTime.now();
    final endDate = _parseDateTime(json['end_date']) ?? startDate;

    final durationDays = _asInt(
            json['duration_days'] ?? duration?['days'] ?? plan?['duration_days']) ??
        (endDate.difference(startDate).inDays + 1).clamp(1, 365);

    final durationName =
        (json['duration_name'] ?? duration?['name'] ?? '').toString().trim();

    final customerName = customer != null
        ? '${customer['f_name'] ?? ''} ${customer['l_name'] ?? ''}'.trim()
        : (json['customer_name'] ?? 'Customer').toString().trim();

    final phone = (json['customer_phone'] ??
            customer?['phone'] ??
            json['phone'] ??
            '')
        .toString()
        .trim();

    final isPaused = json['is_paused'] == true ||
        json['is_paused'] == 1 ||
        json['is_paused']?.toString().toLowerCase() == 'true';

    final rawStatus = (json['status'] ?? 'active').toString();
    final status = isPaused && rawStatus.toLowerCase() == 'active'
        ? SubscriptionStatus.paused
        : _parseStatus(rawStatus);

    final mealTypeRaw = json['meal_type']?.toString().trim();
    final rawMeals = json['meals'] ?? json['meal_types'];
    final meals = <MealType>[];
    if (rawMeals is List) {
      for (final m in rawMeals) {
        meals.add(_parseMeal(m.toString()));
      }
    } else if (mealTypeRaw != null && mealTypeRaw.isNotEmpty) {
      final lower = mealTypeRaw.toLowerCase();
      if (lower == 'both' || lower == 'all') {
        meals.addAll(const [MealType.lunch, MealType.dinner]);
      } else {
        for (final part in lower.split(RegExp(r'[,+/& ]+'))) {
          if (part.isNotEmpty) meals.add(_parseMeal(part));
        }
      }
    }
    if (meals.isEmpty) meals.add(MealType.lunch);

    final rawDiet =
        (json['diet'] ?? plan?['diet'] ?? 'veg').toString().toLowerCase();
    final diet = rawDiet.contains('non') ? DietType.nonVeg : DietType.veg;

    final rawFulfilment =
        (json['fulfilment'] ?? json['delivery_type'] ?? 'delivery')
            .toString()
            .toLowerCase();
    final fulfilment =
        rawFulfilment.contains('pick') || rawFulfilment.contains('take')
            ? FulfilmentType.pickup
            : FulfilmentType.delivery;

    final rawPaymentMethod = json['payment_method']?.toString().trim();
    final paymentMethod = (rawPaymentMethod == null ||
            rawPaymentMethod.isEmpty ||
            rawPaymentMethod.toLowerCase() == 'null')
        ? null
        : rawPaymentMethod;

    final rawPauseHistory =
        json['pause_history'] ?? json['pauses'] ?? json['paused_ranges'];
    final pauseHistory = <PauseHistoryEntry>[
      if (rawPauseHistory is List)
        for (final p in rawPauseHistory.whereType<Map>())
          PauseHistoryEntry.fromJson(Map<String, dynamic>.from(p)),
    ];

    final rawCancelled = json['cancelled_meals'] ??
        json['cancelled_dates'] ??
        json['cancellations'];
    final cancelledMeals = <CancelledMealEntry>[
      if (rawCancelled is List)
        for (final c in rawCancelled)
          if (c is Map)
            CancelledMealEntry.fromJson(Map<String, dynamic>.from(c))
          else if (c is String)
            CancelledMealEntry(
              date: _parseDateTime(c),
              mealType: mealTypeRaw ?? 'meal',
            ),
    ];

    final history = <SubscriptionHistoryEntry>[
      SubscriptionHistoryEntry('Subscription created', createdAt ?? startDate),
      for (final p in pauseHistory)
        if (p.startDate != null)
          SubscriptionHistoryEntry(
            p.endDate != null
                ? 'Paused (${_dateRange(p.startDate!, p.endDate!)})'
                : 'Paused',
            p.startDate!,
          ),
      for (final c in cancelledMeals)
        if (c.date != null)
          SubscriptionHistoryEntry(
            'Cancelled ${c.mealType} meal',
            c.date!,
          ),
    ];

    final address = _parseAddress(json['delivery_address'] ?? json['address']);

    return SubscriptionModel(
      id: (json['id'] ?? '').toString(),
      customerName: customerName.isEmpty ? 'Customer' : customerName,
      phone: phone,
      planName: (plan?['name'] ?? json['plan_name'] ?? 'Tiffin Plan').toString(),
      durationDays: durationDays,
      startDate: startDate,
      endDate: endDate,
      meals: meals,
      mealDetails:
          (plan?['description'] ?? json['meal_details'] ?? '').toString(),
      preferences: (json['preferences'] ?? json['notes'] ?? '').toString(),
      diet: diet,
      fulfilment: fulfilment,
      amount: _asDouble(
            json['total_amount'] ??
                json['amount'] ??
                json['price'] ??
                plan?['price'],
          ) ??
          0,
      status: status,
      address: address,
      paymentStatus: (json['payment_status'] ?? 'unpaid').toString(),
      paymentMethod: paymentMethod,
      history: history,
      quantity: _asInt(json['quantity']) ?? 1,
      userId: _asInt(json['user_id'] ?? customer?['id']),
      tiffinPlanId: _asInt(json['tiffin_plan_id'] ?? plan?['id']),
      tiffinDurationId: _asInt(json['tiffin_duration_id'] ?? duration?['id']),
      durationName: durationName.isEmpty ? null : durationName,
      mealTypeRaw: mealTypeRaw,
      isPaused: isPaused,
      createdAt: createdAt,
      pauseHistory: pauseHistory,
      cancelledMeals: cancelledMeals,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'user_id': userId,
        'customer_name': customerName,
        'customer_phone': phone,
        'tiffin_plan_id': tiffinPlanId,
        'plan_name': planName,
        'tiffin_duration_id': tiffinDurationId,
        'duration_name': durationName,
        'duration_days': durationDays,
        'meal_type': mealTypeRaw ?? meals.first.name,
        'start_date': startDate.toIso8601String(),
        'end_date': endDate.toIso8601String(),
        'meals': meals.map((m) => m.name).toList(),
        'meal_details': mealDetails,
        'preferences': preferences,
        'diet': diet.name,
        'fulfilment': fulfilment.name,
        'total_amount': amount,
        'status': status.apiValue,
        'is_paused': isPaused,
        'address': address,
        'payment_status': paymentStatus,
        'payment_method': paymentMethod,
        'quantity': quantity,
      };

  static String _dateRange(DateTime start, DateTime end) {
    final s =
        '${start.year}-${start.month.toString().padLeft(2, '0')}-${start.day.toString().padLeft(2, '0')}';
    final e =
        '${end.year}-${end.month.toString().padLeft(2, '0')}-${end.day.toString().padLeft(2, '0')}';
    return s == e ? s : '$s to $e';
  }

  static String _parseAddress(dynamic raw) {
    if (raw == null) return '';
    if (raw is String) return raw.trim();
    if (raw is Map) {
      final addr = raw['address']?.toString();
      if (addr != null && addr.trim().isNotEmpty) return addr.trim();
      final parts = [
        raw['house'],
        raw['floor'],
        raw['road'],
        raw['street'],
        raw['city'],
      ].where((e) => e != null && e.toString().trim().isNotEmpty).toList();
      return parts.join(', ');
    }
    return raw.toString();
  }

  static DateTime? _parseDateTime(dynamic raw) {
    if (raw == null) return null;
    final s = raw.toString().trim();
    if (s.isEmpty) return null;
    return DateTime.tryParse(s) ?? DateTime.tryParse(s.replaceFirst(' ', 'T'));
  }

  static SubscriptionStatus _parseStatus(String raw) {
    switch (raw.toLowerCase().trim()) {
      case 'pending':
      case 'new':
      case 'new_request':
        return SubscriptionStatus.newRequest;
      case 'paused':
        return SubscriptionStatus.paused;
      case 'expired':
        return SubscriptionStatus.expired;
      case 'cancelled':
      case 'canceled':
        return SubscriptionStatus.cancelled;
      case 'failed':
        return SubscriptionStatus.failed;
      default:
        return SubscriptionStatus.active;
    }
  }

  static MealType _parseMeal(String raw) {
    switch (raw.toLowerCase().trim()) {
      case 'breakfast':
        return MealType.breakfast;
      case 'dinner':
        return MealType.dinner;
      default:
        return MealType.lunch;
    }
  }

  static int? _asInt(dynamic v) {
    if (v is int) return v;
    if (v is num) return v.toInt();
    if (v is String) return int.tryParse(v);
    return null;
  }

  static double? _asDouble(dynamic v) {
    if (v is num) return v.toDouble();
    if (v is String) return double.tryParse(v);
    return null;
  }
}
