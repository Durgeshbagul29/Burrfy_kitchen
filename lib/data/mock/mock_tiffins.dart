import '../../features/tiffin/models/subscription_model.dart';

List<SubscriptionModel> buildMockSubscriptions() {
  DateTime day(int offset) {
    final n = DateTime.now();
    return DateTime(n.year, n.month, n.day).add(Duration(days: offset));
  }

  SubscriptionModel make({
    required String id,
    required String name,
    required String phone,
    required String plan,
    required int days,
    required int startOffset,
    required List<MealType> meals,
    required String details,
    required String prefs,
    required DietType diet,
    required FulfilmentType type,
    required double amount,
    required SubscriptionStatus status,
    required String address,
    String payStatus = 'Paid',
    String payMethod = 'UPI',
    int qty = 1,
    List<SubscriptionHistoryEntry> extra = const [],
  }) {
    final start = day(startOffset);
    return SubscriptionModel(
      id: id,
      customerName: name,
      phone: phone,
      planName: plan,
      durationDays: days,
      startDate: start,
      endDate: start.add(Duration(days: days)),
      meals: meals,
      mealDetails: details,
      preferences: prefs,
      diet: diet,
      fulfilment: type,
      amount: amount,
      status: status,
      address: address,
      paymentStatus: payStatus,
      paymentMethod: payMethod,
      quantity: qty,
      history: [
        SubscriptionHistoryEntry(
            'Subscription requested', start.subtract(const Duration(days: 2))),
        ...extra,
      ],
    );
  }

  return [
    make(
      id: 'SUB-1042', name: 'Ananya Iyer', phone: '+91 98450 11122',
      plan: 'Veg Thali Tiffin – Monthly', days: 30, startOffset: 2,
      meals: [MealType.lunch], details: '4 Chapati, Dal Tadka, Seasonal Sabzi, Jeera Rice, Salad',
      prefs: 'No onion/garlic on Tuesdays', diet: DietType.veg,
      type: FulfilmentType.delivery, amount: 3200, status: SubscriptionStatus.newRequest,
      address: '5th Floor, Prestige Tech Park, Outer Ring Road, Bengaluru - 560103',
      payStatus: 'Pending', payMethod: 'UPI',
    ),
    make(
      id: 'SUB-1049', name: 'Imran Khan', phone: '+91 99000 78901',
      plan: 'Non-Veg Lunch Tiffin – Weekly', days: 7, startOffset: 1,
      meals: [MealType.lunch], details: '3 Roti, Chicken Curry, Rice, Salad',
      prefs: 'Extra spicy', diet: DietType.nonVeg,
      type: FulfilmentType.pickup, amount: 980, status: SubscriptionStatus.newRequest,
      address: 'Self pickup from kitchen', payStatus: 'Paid', payMethod: 'Card',
    ),
    make(
      id: 'SUB-1043', name: 'Vikram Singh', phone: '+91 98765 22110',
      plan: 'Non-Veg Lunch & Dinner – Monthly', days: 30, startOffset: -8,
      meals: [MealType.lunch, MealType.dinner], details: 'Chicken/Egg curry, 4 Chapati, Rice, Dal',
      prefs: 'No pork. Less oil.', diet: DietType.nonVeg,
      type: FulfilmentType.delivery, amount: 5400, status: SubscriptionStatus.active,
      address: 'C-204, Skyline Apartments, Whitefield, Bengaluru - 560066',
      extra: [
        SubscriptionHistoryEntry('Subscription approved', day(-8)),
        SubscriptionHistoryEntry('Payment received ₹5,400', day(-8)),
      ],
    ),
    make(
      id: 'SUB-1044', name: 'Meera Nair', phone: '+91 97411 33445',
      plan: 'Breakfast & Lunch Veg Plan', days: 30, startOffset: -12,
      meals: [MealType.breakfast, MealType.lunch], details: 'Poha/Idli/Upma (rotating), Veg Thali',
      prefs: 'Jain food on Thursdays', diet: DietType.veg,
      type: FulfilmentType.delivery, amount: 3250, status: SubscriptionStatus.active,
      address: 'Villa 9, Palm Meadows, Sarjapur Road, Bengaluru - 560035',
      extra: [SubscriptionHistoryEntry('Subscription approved', day(-12))],
    ),
    make(
      id: 'SUB-1045', name: 'Arjun Reddy', phone: '+91 98860 55667',
      plan: 'Special Tiffin – Monthly', days: 30, startOffset: -3,
      meals: [MealType.lunch], details: 'Special Tiffin: 3 Roti, Paneer Sabzi, Dal, Rice, Sweet',
      prefs: 'No sweet on weekends', diet: DietType.veg,
      type: FulfilmentType.pickup, amount: 3600, status: SubscriptionStatus.active,
      address: 'Self pickup from kitchen', payMethod: 'Card',
      extra: [SubscriptionHistoryEntry('Subscription approved', day(-3))],
    ),
    make(
      id: 'SUB-1050', name: 'Neha Kapoor', phone: '+91 90080 99887',
      plan: 'Family Veg Tiffin (2 persons)', days: 30, startOffset: -15,
      meals: [MealType.lunch, MealType.dinner], details: 'Veg Thali x2 with extra Chapati',
      prefs: 'Little spice, no capsicum', diet: DietType.veg,
      type: FulfilmentType.delivery, amount: 8400, status: SubscriptionStatus.active, qty: 2,
      address: '14, Lotus Layout, Koramangala 6th Block, Bengaluru - 560095',
      extra: [SubscriptionHistoryEntry('Subscription approved', day(-15))],
    ),
    make(
      id: 'SUB-1051', name: 'Harish Patel', phone: '+91 96320 44556',
      plan: 'Non-Veg Lunch Tiffin – Weekly', days: 7, startOffset: -2,
      meals: [MealType.lunch], details: 'Chicken Biryani with Raita',
      prefs: 'Boneless only', diet: DietType.nonVeg,
      type: FulfilmentType.pickup, amount: 1190, status: SubscriptionStatus.active,
      address: 'Self pickup from kitchen',
      extra: [SubscriptionHistoryEntry('Subscription approved', day(-2))],
    ),
    make(
      id: 'SUB-1046', name: 'Kavita Joshi', phone: '+91 98100 66778',
      plan: 'Executive Dinner Tiffin', days: 30, startOffset: -20,
      meals: [MealType.dinner], details: '3 Chapati, Paneer/Dal, Rice, Curd',
      prefs: 'Pause during travel', diet: DietType.veg,
      type: FulfilmentType.delivery, amount: 3000, status: SubscriptionStatus.paused,
      address: 'A-1102, Silver Oak Towers, Hebbal, Bengaluru - 560024',
      extra: [
        SubscriptionHistoryEntry('Subscription approved', day(-20)),
        SubscriptionHistoryEntry('Paused by customer', day(-4)),
      ],
    ),
    make(
      id: 'SUB-1047', name: 'Sandeep Gupta', phone: '+91 99720 12345',
      plan: 'Veg Thali Tiffin – Monthly', days: 30, startOffset: -34,
      meals: [MealType.lunch], details: '4 Chapati, Dal, Sabzi, Rice',
      prefs: 'None', diet: DietType.veg,
      type: FulfilmentType.delivery, amount: 3200, status: SubscriptionStatus.expired,
      address: '88, 1st Main, BTM Layout, Bengaluru - 560029',
      extra: [
        SubscriptionHistoryEntry('Subscription approved', day(-34)),
        SubscriptionHistoryEntry('Subscription expired', day(-4)),
      ],
    ),
    make(
      id: 'SUB-1048', name: 'Pooja Mehta', phone: '+91 98200 87654',
      plan: 'Breakfast Tiffin – Weekly', days: 7, startOffset: -10,
      meals: [MealType.breakfast], details: 'Rotating South Indian breakfast',
      prefs: 'None', diet: DietType.veg,
      type: FulfilmentType.pickup, amount: 560, status: SubscriptionStatus.cancelled,
      address: 'Self pickup from kitchen',
      extra: [
        SubscriptionHistoryEntry('Subscription approved', day(-10)),
        SubscriptionHistoryEntry('Cancelled by customer', day(-7)),
      ],
    ),
  ];
}
