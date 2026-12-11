import 'package:flutter/material.dart';

import 'package:burrfy_kitchen/core/utils/constants/colors.dart';

enum SubscriptionStatus { newRequest, active, paused, expired, cancelled }

extension SubscriptionStatusX on SubscriptionStatus {
  String get label => switch (this) {
        SubscriptionStatus.newRequest => 'New Request',
        SubscriptionStatus.active => 'Active',
        SubscriptionStatus.paused => 'Paused',
        SubscriptionStatus.expired => 'Expired',
        SubscriptionStatus.cancelled => 'Cancelled',
      };

  Color get color => switch (this) {
        SubscriptionStatus.newRequest => AppColors.primary,
        SubscriptionStatus.active => AppColors.success,
        SubscriptionStatus.paused => AppColors.warning,
        SubscriptionStatus.expired => AppColors.textSecondary,
        SubscriptionStatus.cancelled => AppColors.error,
      };
}

enum MealType { breakfast, lunch, dinner }

extension MealTypeX on MealType {
  String get label => switch (this) {
        MealType.breakfast => 'Breakfast',
        MealType.lunch => 'Lunch',
        MealType.dinner => 'Dinner',
      };

  IconData get icon => switch (this) {
        MealType.breakfast => Icons.free_breakfast_rounded,
        MealType.lunch => Icons.lunch_dining_rounded,
        MealType.dinner => Icons.dinner_dining_rounded,
      };
}

enum DietType { veg, nonVeg }

extension DietTypeX on DietType {
  String get label => this == DietType.veg ? 'Veg' : 'Non-Veg';
  Color get color => this == DietType.veg ? AppColors.success : AppColors.error;
}

enum FulfilmentType { delivery, pickup }

extension FulfilmentTypeX on FulfilmentType {
  String get label => this == FulfilmentType.delivery ? 'Delivery' : 'Pickup';
  IconData get icon => this == FulfilmentType.delivery
      ? Icons.delivery_dining_rounded
      : Icons.storefront_rounded;
}

enum SubscriptionAction { approve, reject, pause, resume, renew, cancel }

extension SubscriptionActionX on SubscriptionAction {
  String get label => switch (this) {
        SubscriptionAction.approve => 'Approve',
        SubscriptionAction.reject => 'Reject',
        SubscriptionAction.pause => 'Pause',
        SubscriptionAction.resume => 'Resume',
        SubscriptionAction.renew => 'Renew',
        SubscriptionAction.cancel => 'Cancel Subscription',
      };

  IconData get icon => switch (this) {
        SubscriptionAction.approve => Icons.check_rounded,
        SubscriptionAction.reject => Icons.close_rounded,
        SubscriptionAction.pause => Icons.pause_rounded,
        SubscriptionAction.resume => Icons.play_arrow_rounded,
        SubscriptionAction.renew => Icons.autorenew_rounded,
        SubscriptionAction.cancel => Icons.block_rounded,
      };

  bool get destructive =>
      this == SubscriptionAction.reject || this == SubscriptionAction.cancel;

  bool isAllowedFor(SubscriptionModel s) => switch (this) {
        SubscriptionAction.approve ||
        SubscriptionAction.reject =>
          s.status == SubscriptionStatus.newRequest,
        SubscriptionAction.pause => s.status == SubscriptionStatus.active,
        SubscriptionAction.resume => s.status == SubscriptionStatus.paused,
        SubscriptionAction.renew => s.status == SubscriptionStatus.active ||
            s.status == SubscriptionStatus.expired,
        SubscriptionAction.cancel => s.status == SubscriptionStatus.active ||
            s.status == SubscriptionStatus.paused,
      };

  String confirmMessage(SubscriptionModel s) => switch (this) {
        SubscriptionAction.approve =>
          'Approve ${s.customerName}\'s ${s.planName} subscription?',
        SubscriptionAction.reject =>
          'Reject the request from ${s.customerName}? This cannot be undone.',
        SubscriptionAction.pause =>
          'Pause meals for ${s.customerName}? Daily preparation will exclude this subscription.',
        SubscriptionAction.resume =>
          'Resume meals for ${s.customerName}?',
        SubscriptionAction.renew =>
          'Extend ${s.customerName}\'s plan by ${s.durationDays} days?',
        SubscriptionAction.cancel =>
          'Cancel ${s.customerName}\'s subscription? This cannot be undone.',
      };

  String get successMessage => switch (this) {
        SubscriptionAction.approve => 'Subscription approved and activated.',
        SubscriptionAction.reject => 'Subscription request rejected.',
        SubscriptionAction.pause => 'Subscription paused.',
        SubscriptionAction.resume => 'Subscription resumed.',
        SubscriptionAction.renew => 'Subscription renewed.',
        SubscriptionAction.cancel => 'Subscription cancelled.',
      };
}

class SubscriptionHistoryEntry {
  const SubscriptionHistoryEntry(this.title, this.date);
  final String title;
  final DateTime date;
}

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
  final String paymentMethod;
  final List<SubscriptionHistoryEntry> history;
  final int quantity;

  String get durationLabel =>
      durationDays % 30 == 0 ? '${durationDays ~/ 30} month${durationDays ~/ 30 > 1 ? 's' : ''}' : '$durationDays days';

  int get daysLeft => endDate.difference(DateTime.now()).inDays.clamp(0, 9999);

  SubscriptionModel copyWith({
    SubscriptionStatus? status,
    DateTime? endDate,
    String? paymentStatus,
    List<SubscriptionHistoryEntry>? history,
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
        paymentMethod: paymentMethod,
        history: history ?? this.history,
        quantity: quantity,
      );
}
